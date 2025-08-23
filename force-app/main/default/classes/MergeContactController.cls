/**
 * @description       : 
 * @author            : william.hawkins@cloudtheoryinc.com
 * @group             : 
 * @last modified on  : 2022-12-27
 * @last modified by  : Anand Vijayakumar (IF)
 * Modifications Log 
 * Ver   Date         Author                               Modification
 * 1.0   2020-11-10   william.hawkins@cloudtheoryinc.com   Initial Version
 * 1.1   2022-12-27   anand.vijayakumar@investorflow.com   Return current user's appName, emails blocked requests, 
 *                                                         returns winner Id to Aura cmp (cpgc+, story 222).
**/
public with sharing class MergeContactController {

    private static String testAppName;
    
    /**
     * @description insertion method for MergeContact. Checks for permissions and entry app
     * @param List<Contact_Merge_Request__c> current merge requests
     * @return String
     **/
    @AuraEnabled
    public static String mergeContacts(List<Contact_Merge_Request__c> thisContactMergeList) {
        
        //permissions and app entry
        String appname;
        if(!test.isRunningTest()) {
            appname = getAppName();
        } else {
            if (String.isBlank(testAppName)) {
                appname = 'CPGC+';
            } else {
                appname = testAppName;
            }
        }

        // PO FECS-11383 2/28/2025 - Adding logic for KCS based on Contact's being merged
        Set<Id> setRIOContacts = new Set<Id>();
        if (appname == 'KCS') {
            Set<Id> setContactIds = new Set<Id>();
            for (Contact_Merge_Request__c request : thisContactMergeList) {
                setContactIds.add(request.Subsumed_Contact__c);
                setContactIds.add(request.Survivor_Contact__c);
            }

            for (Contact thisContact : [SELECT Id, RIO_Contact__c FROM Contact WHERE Id IN :setContactIds AND RIO_Contact__c = TRUE]) {
                setRIOContacts.add(thisContact.Id);
            }
        }


        Boolean isEnabled = FeatureManagement.checkPermission('Contact_Merge');
        String winnerId;
        Boolean statusFlag = false;//RIO-113
        
        try {
            for(Contact_Merge_Request__c request : thisContactMergeList) {
              
                if(isEnabled == true && appname == 'CPGC+') {
                    request.Approval_Status__c = 'Approve';
                    insert thisContactMergeList;
                } else if (appname == 'RIO') {
                    request.Approval_Status__c = 'Approve';
                    insert thisContactMergeList;
                } else if (isEnabled && appname == 'KCS') {
                    if (setRIOContacts.contains(request.Subsumed_Contact__c)) {        // if Subsumed is RIO
                        if (setRIOContacts.contains(request.Survivor_Contact__c)) {    // if Survivor is RIO
                            request.Approval_Status__c = 'Pending';
                            statusFlag = true;   // RIO-113                        
                            insert thisContactMergeList;
                        } else {                                                        // if Survivor is not RIO
                            return 'A RIO Contact cannot be merged with a CPG Contact in the KCS app.';
                        }
                    } else {
                        request.Approval_Status__c = 'Approve';
                        insert thisContactMergeList;
                    }
                }
                else {
                    request.addError('Insufficient permissions to complete merge request.');
                }

                if(request.Survivor_Contact__c != null) {
                    winnerId = request.Survivor_Contact__c;
                }
            }
            
            
        } catch (Exception e) {
            // Throw only the clean error message
            throw new AuraHandledException(cleanErrorMessage(e.getDmlMessage(0)));
        }

        if(winnerId != null) {
            if(statusFlag == true){//RIO-113
                return winnerId + '- Pending';//RIO-113
            }else
            return winnerId;
        } else {
            return 'Insufficient permissions to complete merge request.';
        }
        
    }

    @AuraEnabled
    public static Contact getContactDetails(Id ContactID) {

        Contact thisContact = [SELECT ID, Name FROM Contact WHERE ID =: ContactID LIMIT 1];
        return thisContact;

    }

    @AuraEnabled
    public static Contact getUserContact(Id UserID) {

        User thisUser = [SELECT ID, HRDM_Id__c FROM User WHERE ID =: UserID LIMIT 1];
        Contact thisContact = [SELECT ID, Name FROM Contact WHERE HRDM_Id__c =: thisUser.HRDM_Id__c LIMIT 1];
        return thisContact;
    }

    /**
    * @return String
    **/
    @AuraEnabled
    public static String getAppName() {

        UserAppInfo userAppInfo = [SELECT Id, AppDefinitionId FROM UserAppInfo WHERE UserId =: UserInfo.getUserId() LIMIT 1];
        AppDefinition appDefinition = [SELECT DurableId, Label FROM AppDefinition Where DurableId =: userAppInfo.AppDefinitionId LIMIT 1];

        return appDefinition.Label;
    }

    /**
     * @description send email for blocked contact merge requests
     * @param String subsumedId
     * @param String survivorId
     * @return 'True' or error
     **/
    @AuraEnabled
    public static String sendMergeRequestEmail (String subsumedId, String survivorId) {

        //email parameters
        Contact subsumedContact = [SELECT Id, Name, Email FROM Contact WHERE Id =: subsumedId LIMIT 1];
        Contact survivorContact = [SELECT Id, Name, Email FROM Contact WHERE Id =: survivorId LIMIT 1];

        String emailAddresses;
        if(!test.isRunningTest()) {
            emailAddresses = 'client.services@kkr.com; CPGCentralSupport@KKR.com';
        } else {
            emailAddresses = UserInfo.getUserEmail();
        }
        List<String> toAddresses = new List<String>{emailAddresses};
        OrgWideEmailAddress owea = [SELECT Id, Address FROM OrgWideEmailAddress WHERE Address = 'crm@kkr.com' LIMIT 1];

        String emailBody = '<html><p>A request has been submitted via the CPG Central Plus to merge the following contacts. ' +
        'Because this information is centrally maintained by the Client Services team, it has been forwarded for your review.</p>' +
        '<p>Surviving Contact <br>' +
        '---------------------------------------------------- <br>' +
        'Name: ' + survivorContact.Name +  '<br>' +
        'Contact ID: ' + survivorContact.Id + '<br>' +
        ' ---------------------------------------------------- <br>' +
        'Subsumed Contact <br>' +
        ' ---------------------------------------------------- <br>' +
        'Name: ' + subsumedContact.Name +  '<br>' +
        'Contact ID: ' + subsumedContact.ID + '<br>' +
        '---------------------------------------------------- <br>' + 
        'Best regards, <br>' +
        'The CPG Central team</p></html>';

        //message constructors
        List<Messaging.SingleEmailMessage> msgs = new List<Messaging.SingleEmailMessage>();
        Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
        message.setToAddresses(toAddresses);
        message.setOrgWideEmailAddressId(owea.Id);
        message.setHtmlBody(emailBody);
        msgs.add(message);
        
        try {
            messaging.sendEmail(msgs, false); //false disallows the default allornothing send
            return 'true';
        } catch (Exception e) {
            System.debug(e.getMessage());
            return e.getMessage();
        }

    }

    @AuraEnabled
    public static string cleanErrorMessage(String errorMessage) {
        // Extract everything after "first error:"
        if (errorMessage.contains('first error:')) {
            Integer startIndex = errorMessage.indexOf('first error:') + 'first error:'.length();
            errorMessage = errorMessage.substring(startIndex).trim();
        }

        // Remove anything after a known pattern (e.g., stack trace starts)
        if (errorMessage.contains('Class.')) {
            errorMessage = errorMessage.substring(0, errorMessage.indexOf('Class.')).trim();
        }

        // Throw only the cleaned-up error message
        throw new AuraHandledException(errorMessage);
    }

    public static void setTestAppName(String appName) {
        testAppName = appName;
    }


}