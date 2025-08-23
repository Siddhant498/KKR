/**
 * Created by duytran on 2019-06-04.
 */

public without sharing class BatchApex_DealSharing_Scanner implements Database.Batchable<sObject>, Database.Stateful {
    private static final String FEATURE_ENABLE_DML = 'SharingReport.Deal.DTM.EnableDML';
    private static final String FEATURE_ENABLE_EMAIL = 'SharingReport.Deal.DTM.EnableEmail';

    private EventLogWrapper logWrapper {get; set;}
    private EntitlementMapping_Helper emHelper {get; set;}
    private Integer insertedSize {get; set;}
    private Integer deletedSize {get; set;}
    private Integer invalidDealCount {get; set;}
    private String emailBody {get; set;}
    private String orgURL {get; set;}

    public BatchApex_DealSharing_Scanner() {
        logWrapper = new EventLogWrapper();
        logWrapper.addParam('enableDML', CT_UI.Common_Feature.isEnabled(FEATURE_ENABLE_DML) + '');
        logWrapper.addParam('enableEmail', CT_UI.Common_Feature.isEnabled(FEATURE_ENABLE_EMAIL) + '');
        emHelper = new EntitlementMapping_Helper();
        insertedSize = 0;
        deletedSize = 0;
        invalidDealCount = 0;
        System.debug('Enable DML: ' + CT_UI.Common_Feature.isEnabled(FEATURE_ENABLE_DML));
        System.debug('Enable EMAIL: ' + CT_UI.Common_Feature.isEnabled(FEATURE_ENABLE_EMAIL));
        orgURL = URL.getSalesforceBaseUrl().toExternalForm() + '/';
        emailBody = '';
    }

    public Database.QueryLocator start(Database.BatchableContext BC) {
        logWrapper.addDescriptionLine('=== start ===');
        logWrapper.addDescriptionLine('Start Time: ' + Datetime.now());

        String query = 'SELECT Id, Name, High_Security__c, Confi_Locked__c, Ultrasecure__c, Confidential_Deal__c FROM CT_PE__Project__c ORDER BY Name';
        System.debug(query);
        logWrapper.addDescriptionLine('Scope query: ' + query);

        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext BC, List<SObject> scope) {
        logWrapper.addDescriptionLine('=== execute ===');
        logWrapper.addDescriptionLine('scope size: ' + scope.size());
        try {
            Map<Id,Map<Id,DTMReportWrapper>> reportMap = new Map<Id,Map<Id,DTMReportWrapper>>();
            Map<Id, Set<Id>> dealAccessTrue = new Map<Id, Set<Id>>();
            Map<Id,String> dealNameMap = new Map<Id,String>();
            for (CT_PE__Project__c deal : (List<CT_PE__Project__c>)scope) {
                if (emHelper.hasAccess_SecurityFlag(EntitlementMapping_Helper.DEAL_TEAM_MEMBER, deal)) {
                    dealAccessTrue.put(deal.Id, new Set<Id>());
                }
                dealNameMap.put(deal.Id, deal.Name);
                reportMap.put(deal.Id, new Map<Id,DTMReportWrapper>());
            }

            //Collect Deal Team Member information
            for (CT_PE__Project_Team_Member__c dtm : [
                SELECT Id, CT_PE__Team_Member__r.Name, CT_PE__Team_Member__r.CT_PE__Employee_User__c,
                    CT_PE__Team_Member__r.CT_PE__Employee_User__r.IsActive,
                    CT_PE__Project__c, CT_PE__Project__r.Name
                FROM CT_PE__Project_Team_Member__c
                WHERE CT_PE__Project__c IN :scope
            ]) {
                if (reportMap.get(dtm.CT_PE__Project__c) == null) {
                    reportMap.put(dtm.CT_PE__Project__c, new Map<Id,DTMReportWrapper>());
                }
                reportMap.get(dtm.CT_PE__Project__c).put(dtm.CT_PE__Team_Member__r.CT_PE__Employee_User__c, new DTMReportWrapper(dtm));

                if (dtm.CT_PE__Team_Member__r.CT_PE__Employee_User__r.IsActive) {
                    if (dealAccessTrue.get(dtm.CT_PE__Project__c) != null) {
                        dealAccessTrue.get(dtm.CT_PE__Project__c).add(dtm.CT_PE__Team_Member__r.CT_PE__Employee_User__c);
                    }
                }
            }

            //Collect Deal Sharings information
            Set<Id> missingUserIds = new Set<Id>();
            List<CT_PE__Project__Share> deleteSharings = new List<CT_PE__Project__Share>();
            for (CT_PE__Project__Share sharing : [
                SELECT Id, UserOrGroupId, ParentId FROM CT_PE__Project__Share
                WHERE ParentId IN :scope AND RowCause = :Schema.CT_PE__Project__Share.RowCause.Deal_Team_Member__c
            ]) {
                if (dealAccessTrue.get(sharing.ParentId) == null || !dealAccessTrue.get(sharing.ParentId).remove(sharing.UserOrGroupId)) {
                    deleteSharings.add(sharing);
                    if (reportMap.get(sharing.ParentId) == null) {
                        reportMap.put(sharing.ParentId, new Map<Id,DTMReportWrapper>());
                    }

                    if (reportMap.get(sharing.ParentId).get(sharing.UserOrGroupId) != null) {
                        reportMap.get(sharing.ParentId).get(sharing.UserOrGroupId).setShouldBeDeleted();
                    } else {
                        reportMap.get(sharing.ParentId).put(
                            sharing.UserOrGroupId,
                            new DTMReportWrapper(sharing.UserOrGroupId, true, false)
                        );
                        missingUserIds.add(sharing.UserOrGroupId);
                    }
                }
            }
            Map<Id,User> missingUserMap = new Map<Id,User>([SELECT Id, Name, isActive FROM User WHERE Id IN :missingUserIds]);
            missingUserIds = null;

            List<CT_PE__Project__Share> insertSharings = new List<CT_PE__Project__Share>();
            for (Id parentId : dealAccessTrue.keySet()) {
                if (!dealAccessTrue.get(parentId).isEmpty()) {
                    for (Id memberId : dealAccessTrue.get(parentId)) {
                        insertSharings.add(new CT_PE__Project__Share(
                            ParentId = parentId,
                            UserOrGroupId = memberId,
                            AccessLevel = 'Edit',
                            RowCause = Schema.CT_PE__Project__Share.RowCause.Deal_Team_Member__c
                        ));
                        reportMap.get(parentId).get(memberId).setShouldBeInserted();
                    }
                }
            }

            if (CT_UI.Common_Feature.isEnabled(FEATURE_ENABLE_DML)) {
                insertedSize += insertSharings.size();
                insert insertSharings;

                deletedSize += deleteSharings.size();
                delete deleteSharings;
            }

            //Generating report and email
            for (CT_PE__Project__c deal : (List<CT_PE__Project__c>)scope) {
                Boolean invalidSharingFound = false;
                if (reportMap.get(deal.Id) == null) continue;

                for (DTMReportWrapper report : reportMap.get(deal.Id).values()) {
                    if (!report.skip) {
                        //logWrapper.addDescriptionLine('----- ' + dealNameMap.get(deal.Id) + ' ' + deal.Id);
                        appendToEmailBody('<br/><a href="'+ orgURL + deal.Id +'" target="_blank">' + dealNameMap.get(deal.Id) + '</a>');
                        invalidDealCount += 1;
                        invalidSharingFound = true;
                        break;
                    }
                }
                if (invalidSharingFound) {
                    appendToEmailBody('<ul>');
                    for (DTMReportWrapper report : reportMap.get(deal.Id).values()) {
                        if (!report.skip) {
                            if (String.isBlank(report.dtmName) && missingUserMap.get(report.userId) != null) {
                                report.setMissingInformation(missingUserMap.get(report.userId));
                            }

                            //logWrapper.addDescriptionLine(report.getReportStatus());

                            appendToEmailBody('<li>' + report.dtmName);
                            if (!report.isActiveUser) {
                                appendToEmailBody('<span style="color:#c23934;margin-left:20px;"> not Active,</span>');
                            } else {
                                appendToEmailBody('<span style="color:#04844b;margin-left:20px;"> is Active,</span>');
                            }
                            if (!report.isDTM) {
                                appendToEmailBody('<span style="color:#c23934;margin-left:20px;"> not a DTM,</span>');
                            } else {
                                appendToEmailBody('<span style="color:#04844b;margin-left:20px;"> is a DTM,</span>');
                            }
                            if (report.shouldBeDeleted) {
                                appendToEmailBody('<span style="color:#c23934;margin-left:20px;"> should be DELETED</span>');
                            } else if (report.shouldBeInserted) {
                                appendToEmailBody('<span style="color:#04844b;margin-left:20px;"> should be INSERTED</span>');
                            }
                            appendToEmailBody('</li>');
                        }
                    }
                    appendToEmailBody('</ul>');
                }
            }
        } catch (Exception e) {
            logWrapper.addDescriptionLine('*** Exception Occurred ***');
            logWrapper.addException(e);
        }
    }

    public void finish(Database.BatchableContext BC) {
        /*if (CT_UI.Common_Feature.isEnabled(FEATURE_ENABLE_EMAIL) && String.isNotBlank(emailBody)) {
            List<String> toAddresses = String.valueOf(Label.DealSharingScanner_EmailToAddresses).split('\\s*;\\s*');

            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setSubject('Deal Sharings - INVALID sharings report');
            email.setToAddresses(toAddresses);
            email.setHtmlBody(emailBody);

            if (!Test.isRunningTest()) {
                for (Messaging.SendEmailResult result : Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{email})) {
                    if (!result.isSuccess()) {
                        logWrapper.addDescriptionLine('   SendEmailError:');
                        for (Messaging.SendEmailError error : result.getErrors()) {
                            logWrapper.addDescriptionLine(error.getFields() + ' - ' + error.getMessage());
                        }
                    }
                }
            }
        }*/

        logWrapper.addDescriptionLine('Number of Deals with invalid sharings: ' + invalidDealCount);
        logWrapper.addDescriptionLine('Insert sharings size: ' + insertedSize);
        logWrapper.addDescriptionLine('Delete sharings size: ' + deletedSize);

        logWrapper.addDescriptionLine('=== finish ===');
        logWrapper.addDescriptionLine('End Time: ' + Datetime.now());
        logWrapper.writeLog();
    }

    private void appendToEmailBody(String content) {
        if (CT_UI.Common_Feature.isEnabled(FEATURE_ENABLE_EMAIL)) {
            emailBody += content;
        }
    }

    private class DTMReportWrapper {
        public Id userId {get; set;}
        public String projectName {get; set;}
        public String dtmName {get; set;}
        public Boolean shouldBeDeleted {get; set;}
        public Boolean shouldBeInserted {get; set;}
        public Boolean isActiveUser {get; set;}
        public Boolean isDTM {get; set;}
        public Boolean skip {get; set;}

        public DTMReportWrapper(Id userId, Boolean d, Boolean i) {
            this.userId = userId;
            this.shouldBeDeleted = d;
            this.shouldBeInserted = i;
            this.isActiveUser = false;
            this.isDTM = false;
            this.skip = false;
        }

        public DTMReportWrapper(CT_PE__Project_Team_Member__c dtm) {
            dtmName = dtm.CT_PE__Team_Member__r.Name;
            shouldBeDeleted = false;
            shouldBeInserted = false;
            isActiveUser = dtm.CT_PE__Team_Member__r.CT_PE__Employee_User__r.IsActive;
            isDTM = true;
            skip = true;
        }

        public void setMissingInformation(User u) {
            dtmName = u.Name;
            isActiveUser = u.isActive;
        }

        public void setShouldBeDeleted() {
            shouldBeDeleted = true;
            skip = false;
        }

        public void setShouldBeInserted() {
            shouldBeInserted = true;
            skip = false;
        }

        public String getReportStatus() {
            String reportString = dtmName + ':';
            if (isActiveUser) {
                reportString += ' isActive';
            } else {
                reportString += ' notActive';
            }
            if (isDTM) {
                reportString += ' isDTM';
            } else {
                reportString += ' notDTM';
            }
            if (shouldBeDeleted) {
                reportString += ' needDELETE';
            } else if (shouldBeInserted) {
                reportString += ' needINSERT';
            } else {
                reportString += ' no ACTION';
            }
            return reportString;
        }
    }

    private class EventLogWrapper {
        private Map<String,String> params {get; set;}
        private String description {get; set;}
        private String exceptionDescription {get; set;}

        public EventLogWrapper() {
            params = new Map<String,String>();
            description = '';
            exceptionDescription = '';
        }

        public void addParam(String key, String value) {
            params.put(key, value);
        }

        public void addDescription(String value) {
            description += value;
        }

        public void addDescriptionLine(String value) {
            description += value + '\n';
        }

        public void addException(Exception e) {
            exceptionDescription += '[line ' + e.getLineNumber() + '] : ' + e.getMessage() + '\n';
            exceptionDescription += e.getStackTraceString() + '\n';
            exceptionDescription += e.getTypeName() + '\n';
            exceptionDescription += e.getCause() + '\n';
        }

        public void writeLog() {
            if (description.length() >= 32768) description = description.substring(0, 32767);

            CT_PE__System_Event_Log__c eventLog = new CT_PE__System_Event_Log__c(
                CT_PE__Source_Type__c = 'Batch Apex',
                CT_PE__Source_Name__c = 'BatchApex_DealSharing_Scanner',
                CT_PE__Event_Description__c = description,
                CT_PE__Source_Parameters__c = params + ''
            );
            if (String.isNotEmpty(exceptionDescription)) {
                eventLog.CT_PE__Exception_Occured__c = true;
                eventLog.CT_PE__Exception_Description__c = exceptionDescription;
            }
            CT_UI.Common_Database.secureInsert2(eventLog);
        }
    }
}