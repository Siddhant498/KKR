@isTest
public class TEST_LawFirmTriggerHandler {
    private static CT_PE__Project__c objDeal;
    private static Law_Firm_Approval_Request__c objLawFirm;

    @TestSetup
    static void setupData(){
        Account objAccount = new Account(Name='Test Account');
        insert objAccount;
        Contact objGALawRecipientContact = new Contact(FirstName='Test', LastName='Contact', Disable_Sandbox_Email_Override__c=true, Email=Label.GA_LawFirm_Recipients.split(';')[0]);
        insert objGALawRecipientContact;
        CT_PE__Project__c objDeal = new CT_PE__Project__c(CT_PE__Account__c=objAccount.Id, Name='Test Project');
        insert objDeal;
        objLawFirm = new Law_Firm_Approval_Request__c(Deal__c=objDeal.Id);
        insert objLawFirm;
    }
	@IsTest
    static void test_sendApprovalEmail() {
        initData();
        Law_Firm_Approval_Request__c objLawFirm = new Law_Firm_Approval_Request__c(Deal__c=objDeal.Id);
        objLawFirm.Send_Actor_Approve_Reject_Email__c = true;
        insert objLawFirm;
        Test.startTest();
        update objLawFirm;
        Test.stopTest();
        // Assert emails have been sent
        //System.assertEquals(1, Limits.getEmailInvocations(),  ' An email should be sent');
    }
    
    @IsTest
    static void test_mostRecentApproverDealTeamEmail() {
        initData();
        objLawFirm.Approval_Status__c = 'Rejected';
        objLawFirm.Send_Actor_Approve_Reject_Email__c = true;
        Test.startTest();
        system.debug('objLawFirm.Approval_Status__c: ' + objLawFirm.Approval_Status__c);
        update objLawFirm;
        Test.stopTest();
        // Assert emails have been sent
        //System.assertEquals(1, Limits.getEmailInvocations(),  ' An email should be sent');
    }
    
    static void initData() {
        objDeal = [SELECT Id FROM CT_PE__Project__c WHERE Name='Test Project' LIMIT 1];
        objLawFirm = [SELECT Id, Deal__c FROM Law_Firm_Approval_Request__c WHERE Deal__r.Name='Test Project' LIMIT 1];
    }
}