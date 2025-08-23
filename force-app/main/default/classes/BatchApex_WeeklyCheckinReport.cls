/**
 * Created by duytran on 1/31/19.
 */

public without sharing class BatchApex_WeeklyCheckinReport implements Database.Batchable<SObjectHolder>, Database.Stateful {
    private String testEmailAddress {get; set;}
    private String officeRegion {get; set;}
    private String orgURL {get; set;}
    private Boolean onlyOneEmail {get; set;}
    private OrgWideEmailAddress owea {get; set;}
    private EventLogWrapper logWrapper {get; set;}

    public BatchApex_WeeklyCheckinReport() {
        orgURL = URL.getSalesforceBaseUrl().toExternalForm() + '/';
        onlyOneEmail = false;
        officeRegion = 'Americas';

        logWrapper = new EventLogWrapper();
    }

    public void setOfficeRegion(String region) {
        officeRegion = region;
    }

    public void setOrgEmailAddress(String address) {
        owea = [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress WHERE Address = :address LIMIT 1];
    }

    public void setOrgId(String oweaId) {
        owea = [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress WHERE Id = :oweaId LIMIT 1];
    }

    public void setTestUserEmail(String testEmail) {
        testEmailAddress = testEmail;
    }

    public void setOnlyOneEmailSend(Boolean onlyOne) {
        onlyOneEmail = onlyOne;
    }

    private class SObjectHolder {
        private Account checkinAccount;
        private Contact checkinContact;

        private SObjectHolder(Account a, Contact c) {
            checkinAccount = a;
            checkinContact = c;
        }
    }

    public List<SObjectHolder> start(Database.BatchableContext BC) {
        logWrapper.addParam('User office region', officeRegion);
        logWrapper.addParam('OrgWideEmailAddress', owea.Id);
        logWrapper.addParam('Test email address', testEmailAddress);
        logWrapper.addParam('Only send ONE email', onlyOneEmail + '');

        logWrapper.addDescriptionLine('=== start ===');
        logWrapper.addDescriptionLine('Start Time: ' + Datetime.now());

        List<SObjectHolder> lstRecords = new List<SObjectHolder>();

        for (Account a : [SELECT Id, Name, Check_In_Owner__c, Check_In_Owner__r.Name, Check_In_Owner__r.Office_Region__c, Check_In_Owner__r.Email, Check_In_Owner__r.TimezoneSidKey, Check_In_Date__c, Check_In_Note__c
        from Account
        where Check_In_Date__c != null AND Check_In_Owner__c != null AND Check_In_Date__c = THIS_WEEK AND Check_In_Owner__r.Office_Region__c = :officeRegion
        ORDER BY Check_In_Owner__c ASC, Check_In_Date__c ASC, Name ASC]) {
            lstRecords.add(new SObjectHolder(a, null));
        }

        for (Contact c : [SELECT Id, Name, Account.Name, Check_In_Owner__c, Check_In_Owner__r.Name, Check_In_Owner__r.Office_Region__c, Check_In_Owner__r.Email, Check_In_Owner__r.TimezoneSidKey, Check_In_Date__c, Check_In_Note__c
        from Contact
        where Check_In_Date__c != null AND Check_In_Owner__c != null AND Check_In_Date__c = THIS_WEEK AND Check_In_Owner__r.Office_Region__c = :officeRegion
        ORDER BY Check_In_Owner__c ASC, Check_In_Date__c ASC, Name ASC]) {
            lstRecords.add(new SObjectHolder(null, c));
        }

        String accQuery = 'SELECT Id, Name, Check_In_Owner__c, Check_In_Owner__r.Name, Check_In_Owner__r.Office_Region__c,'
                + ' Check_In_Owner__r.Email, Check_In_Owner__r.TimeZoneSidKey, Check_In_Date__c, Check_In_Note__c'
                + ' FROM Account';
        accQuery += ' WHERE Check_In_Date__c <> NULL AND Check_In_Owner__c <> NULL'
                + ' AND Check_In_Date__c = THIS_WEEK';
        accQuery += ' AND Check_In_Owner__r.Office_Region__c = \'' + officeRegion + '\'';
        accQuery += ' ORDER BY Check_In_Owner__c ASC, Check_In_Date__c ASC, Name ASC';

        System.debug(accQuery);
        logWrapper.addDescriptionLine('Scope query: ' + accQuery);

        //return Database.getQueryLocator(accQuery);
        return lstRecords;
    }

    public void execute(Database.BatchableContext BC, List<SObjectHolder> scope) {
        logWrapper.addDescriptionLine('=== execute ===');
        logWrapper.addDescriptionLine('scope size: ' + scope.size());
        try {
            Map<String,Messaging.SingleEmailMessage> emailMap = new Map<String,Messaging.SingleEmailMessage>();
            Map<String,Integer> counterMap = new Map<String,Integer>();
            logWrapper.addDescription('Processing users: ');
            List<Account> lstAccounts = new List<Account>();
            List<Contact> lstContacts = new List<Contact>();

            for (SObjectHolder sObj : scope) {
                if (sObj.checkinAccount != null) {
                    lstAccounts.add(sObj.checkinAccount);
                }
                if (sObj.checkinContact != null) {
                    lstContacts.add(sObj.checkinContact);
                }
            }

            String emailBodyHeader = '';
            if (lstAccounts.size() > 0) {
                emailBodyHeader = '<h4 style="width:97%; background-color:#d8edff; border-radius:4px; padding: 5px 10px 5px 10px;">Companies</h4>'
                        + '<span>Please see below list of ' + owea.DisplayName
                        + ' companies that have Check-</span><span>in Dates for the upcoming week.</span></br></br>';
            }

            for (Account acc : lstAccounts) {
                Messaging.SingleEmailMessage email;
                if (emailMap.get(acc.Check_In_Owner__c) == null) {
                    logWrapper.addDescription(acc.Check_In_Owner__r.Name + ', ');
                    email = new Messaging.SingleEmailMessage();
                    if (String.isNotEmpty(testEmailAddress)) {
                        email.setToAddresses(new List<String> {testEmailAddress});
                    } else {
                        email.setToAddresses(new List<String> {acc.Check_In_Owner__r.Email});
                    }
                    email.setSubject(owea.DisplayName + ' - Check-in Dates for the Upcoming Week');
                    email.setReplyTo(owea.Address);
                    email.setOrgWideEmailAddressId(owea.Id);
                    email.setHtmlBody(emailBodyHeader);
                } else {
                    email = emailMap.get(acc.Check_In_Owner__c);
                }

                if (counterMap.get(acc.Check_In_Owner__c) == null) {
                    counterMap.put(acc.Check_In_Owner__c, 1);
                } else {
                    counterMap.put(acc.Check_In_Owner__c, counterMap.get(acc.Check_In_Owner__c) + 1);
                }

                String emailBody = String.valueOf(email.getHtmlBody());
                emailBody += '<span style="margin-left:20px;">' + counterMap.get(acc.Check_In_Owner__c) + '. </span>';
                emailBody += '<a href="'+ orgURL + acc.Id +'" target="_blank">' + acc.Name + '</a>';
                emailBody += ' - ' + acc.Check_In_Owner__r.Name + ' - ';
                emailBody += '<span>Check-in-Date: <b>'
                        + formatDate(acc.Check_In_Date__c) + '</b></span>';
                //Check In Message
                emailBody += '<p style="margin:0 20px 0 40px; font-size:16px;"><i>';
                if (String.isNotEmpty(acc.Check_In_Note__c)) {
                    emailBody += acc.Check_In_Note__c;
                }
                emailBody += '</i></p></br>';

                email.setHtmlBody(emailBody);
                emailMap.put(acc.Check_In_Owner__c, email);
            }

            Set<Id> setCheckInOwners = new Set<Id>();
            if (lstContacts.size() > 0) {
                for (Contact con : lstContacts) {
                    if (emailMap.get(con.Check_In_Owner__c) == null) {
                        logWrapper.addDescription(con.Check_In_Owner__r.Name + ', ');
                        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                        if (String.isNotEmpty(testEmailAddress)) {
                            email.setToAddresses(new List<String> {testEmailAddress});
                        } else {
                            email.setToAddresses(new List<String> {con.Check_In_Owner__r.Email});
                        }
                        email.setSubject(owea.DisplayName + ' - Check-in Dates for the Upcoming Week');
                        email.setReplyTo(owea.Address);
                        email.setOrgWideEmailAddressId(owea.Id);
                        emailMap.put(con.Check_In_Owner__c, email);
                    }
                    setCheckInOwners.add(con.Check_In_Owner__c);
                }

                String emailBodyContactHeader = '<h4 style="width:97%; background-color:#d8edff; border-radius:4px; padding: 5px 10px 5px 10px;">Contacts</h4>'
                        + '<span>Please see below list of ' + owea.DisplayName
                        + ' contacts that have Check-</span><span>in Dates for the upcoming week.</span></br></br>';

                for (String checkInOwner : setCheckInOwners) {
                    Messaging.SingleEmailMessage email = emailMap.get(checkInOwner);
                    String emailBody = String.valueOf(email.getHtmlBody());
                    emailBody = emailBody == null ? '' : emailBody + '\n';
                    emailBody += emailBodyContactHeader;
                    email.setHtmlBody(emailBody);

                    emailMap.put(checkInOwner, email);
                }

                counterMap = new Map<String,Integer>();

                for (Contact con : lstContacts) {
                    Messaging.SingleEmailMessage email;
                    if (emailMap.get(con.Check_In_Owner__c) == null) {
                        logWrapper.addDescription(con.Check_In_Owner__r.Name + ', ');
                        email = new Messaging.SingleEmailMessage();
                        if (String.isNotEmpty(testEmailAddress)) {
                            email.setToAddresses(new List<String> {testEmailAddress});
                        } else {
                            email.setToAddresses(new List<String> {con.Check_In_Owner__r.Email});
                        }
                        email.setSubject(owea.DisplayName + ' - Check-in Dates for the Upcoming Week');
                        email.setReplyTo(owea.Address);
                        email.setOrgWideEmailAddressId(owea.Id);
                        email.setHtmlBody(emailBodyHeader);
                    } else {
                        email = emailMap.get(con.Check_In_Owner__c);
                    }

                    if (counterMap.get(con.Check_In_Owner__c) == null) {
                        counterMap.put(con.Check_In_Owner__c, 1);
                    } else {
                        counterMap.put(con.Check_In_Owner__c, counterMap.get(con.Check_In_Owner__c) + 1);
                    }

                    String emailBody = String.valueOf(email.getHtmlBody());
                    emailBody += '<span style="margin-left:20px;">' + counterMap.get(con.Check_In_Owner__c) + '. </span>';
                    emailBody += '<a href="'+ orgURL + con.Id +'" target="_blank">' + con.Name + ' (' + con.Account.Name + ')</a>';
                    emailBody += ' - ' + con.Check_In_Owner__r.Name + ' - ';
                    emailBody += '<span>Check-in-Date: <b>'
                            + formatDate(con.Check_In_Date__c) + '</b></span>';
                    //Check In Message
                    emailBody += '<p style="margin:0 20px 0 40px; font-size:16px;"><i>';
                    if (String.isNotEmpty(con.Check_In_Note__c)) {
                        emailBody += con.Check_In_Note__c;
                    }
                    emailBody += '</i></p></br>';

                    email.setHtmlBody(emailBody);
                    emailMap.put(con.Check_In_Owner__c, email);
                }
            }
            logWrapper.addDescriptionLine('');
            logWrapper.addDescriptionLine('Account count map: ' + counterMap);

            if (onlyOneEmail) {
                String topId = '';
                Integer highest = 0;
                for (String userId : counterMap.keySet()) {
                    if (highest < counterMap.get(userId)) {
                        topId = userId;
                        highest = counterMap.get(userId);
                    }
                }

                Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{emailMap.get(topId)});
            } else {
                logWrapper.addDescriptionLine('Emails to be sent: ' + emailMap.size());
                Integer successCounter = 0;
                for (Messaging.SendEmailResult result : Messaging.sendEmail(emailMap.values())) {
                    if (result.isSuccess()) {
                        successCounter++;
                    } else {
                        logWrapper.addDescriptionLine('   SendEmailError:');
                        for (Messaging.SendEmailError error : result.getErrors()) {
                            logWrapper.addDescriptionLine(error.getFields() + ' - ' + error.getMessage());
                        }
                    }
                }
                logWrapper.addDescriptionLine('Emails sent: ' + successCounter);
            }
        } catch (Exception e) {
            logWrapper.addDescriptionLine('*** Exception Occurred ***');
            logWrapper.addException(e);
        }
    }

    public void finish(Database.BatchableContext BC) {
        logWrapper.addDescriptionLine('=== finish ===');
        logWrapper.addDescriptionLine('End Time: ' + Datetime.now());
        logWrapper.writeLog();
    }

    private String formatDate(Date rawDate) {
        Integer month = rawDate.month();
        Integer day = rawDate.day();
        Integer year = rawDate.year();
        String dateString = ((month < 10) ? '0'+month : ''+month) + '/' + ((day < 10) ? '0'+day : ''+day) + '/' + year;
        return dateString;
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
                    CT_PE__Source_Name__c = 'BatchApex_WeeklyCheckinReport',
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