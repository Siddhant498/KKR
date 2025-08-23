@isTest
public class TEST_EmailService_Survey_Approval {
    public static testMethod void testSurveyApproval() {
        // Create a new email and envelope object.

        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env    = new Messaging.InboundEnvelope();

        // Create Test record.
        CT_PE__Project__c testProject = new CT_PE__Project__c();
        insert testProject;

        // Test with the subject that matches the unsubscribe statement.
        email.plainTextBody = 'y\r\n[' + testProject.Id + ']';
        //email.plainTextBody = 'Test Contact Email';

        env.fromAddress = 'test@test.com';
        EmailService_Survey_Approval obj= new EmailService_Survey_Approval();
        obj.handleInboundEmail(email, env );
    }
}