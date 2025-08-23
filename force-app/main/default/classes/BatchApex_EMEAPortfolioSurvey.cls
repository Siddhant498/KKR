public class BatchApex_EMEAPortfolioSurvey implements Database.Batchable<sObject>{
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(
            'SELECT id, Name, Deal_Team_Short__c FROM CT_PE__Project__c WHERE (RecordType.Name = \'Europe\' ' +
            'AND Deal_Stage__c = \'Portfolio\') OR (RecordType.Name = \'Global Impact\' AND Primary_Office_Region__c = \'EMEA\' AND Deal_Stage__c = \'Portfolio\')'
        );
    }
    public void execute(Database.BatchableContext bc, List<CT_PE__Project__c> scope){
        System.debug('Scope Size === '+ scope.size());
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
            //if (p.RecordType.Name == 'Europe' || (p.RecordType.Name=='Global Impact' && p.Primary_Office_Region__c.contains('Europe'))) {
                CT_PE__Notification_Email__c notificationEmail = new CT_PE__Notification_Email__c();
                notificationEmail.CT_PE__Target_Id__c = targetId;
                notificationEmail.CT_PE__What_Id__c = p.Id;
                //notificationEmail.CT_PE__Subject__c = p.Name;
                notificationEmail.CT_PE__To_Addresses__c = String.join(lstToEmails, ';');
                notificationEmail.CT_PE__Template_Unique_Name__c = 'Deal_Survey_Approval_Request';
                notificationEmail.CT_PE__Delivery_Status__c = 'Pending';
                notificationEmailsToInsert.add(notificationEmail);
                lstDealsToUpdate.add(new CT_PE__Project__c(Id = p.Id, Survey_Status__c = 'Sent'));
            //}
        }
        if (notificationEmailsToInsert.size() > 0) {
            insert notificationEmailsToInsert;
            Database.update(lstDealsToUpdate, false);
        }
    }
    public void finish(Database.BatchableContext bc){
    }
}