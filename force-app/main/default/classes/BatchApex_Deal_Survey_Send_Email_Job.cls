global with sharing class BatchApex_Deal_Survey_Send_Email_Job extends CT_PE.BatchApex_Base_Job {
    global override Database.QueryLocator start(Database.BatchableContext BC) {
        String sQuery = 'SELECT Id, Name from CT_PE__Project__c where Survey_Status__c=\'Pending\' AND Actual_Cumulative_Hours__c >= 20';
        return Database.getQueryLocator(sQuery);
    }

    global override void execute(Database.BatchableContext info, List<SObject> scope) {
        List<CT_PE__Project__c> lstProjects = (List<CT_PE__Project__c>)scope;
        String targetEmail;
        List<String> lstToEmails = new List<String>();
        for (String emailRecipient : CT_UI.Common_Type.convertDelimitedStringToTrimmedList(System.Label.Survey_Status_Email_Recipients, ';')) {
            if (String.isBlank(targetEmail)) {
                targetEmail = emailRecipient;
            } else {
                lstToEmails.add(emailRecipient);
            }
        }
        String targetId = [select Id from Contact where Email = :targetEmail limit 1].Id;
        List<CT_PE__Notification_Email__c> notificationEmailsToInsert = new List<CT_PE__Notification_Email__c>();
        List<CT_PE__Project__c> lstDealsToUpdate = new List<CT_PE__Project__c>();
        for (CT_PE__Project__c p : lstProjects) {
            CT_PE__Notification_Email__c notificationEmail = new CT_PE__Notification_Email__c();
            notificationEmail.CT_PE__Target_Id__c = targetId;
            notificationEmail.CT_PE__What_Id__c = p.Id;
            //notificationEmail.CT_PE__Subject__c = p.Name;
            notificationEmail.CT_PE__To_Addresses__c = String.join(lstToEmails, ';');
            notificationEmail.CT_PE__Template_Unique_Name__c = 'Deal_Survey_Approval_Request';
            notificationEmail.CT_PE__Delivery_Status__c = 'Pending';
            notificationEmailsToInsert.add(notificationEmail);
            lstDealsToUpdate.add(new CT_PE__Project__c(Id=p.Id, Survey_Status__c='Sent'));
        }
        insert notificationEmailsToInsert;
        update lstDealsToUpdate;
    }

    global override void finish(Database.BatchableContext BC) {
    }
}