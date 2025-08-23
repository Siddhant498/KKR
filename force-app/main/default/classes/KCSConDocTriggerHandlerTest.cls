/**
 * @UserStory    KS1-4283 - Update Last RM Note on Interaction
 * @CreatedDate  24 July 2025 
 * @Author       Deepanshu Jain
 * @description  Apex Test Class for KCSConDocTriggerHandler
*/
@IsTest
public class KCSConDocTriggerHandlerTest {
    @testSetup
    public static void setup(){
        // Create a test Account
        List<Account> accList = TestDataFactory.createAccount(1, true);
        
        // Create a test KCS Product
        KCS_Fund_Product__c prod = TestDataFactory.createKCSProduct();
        
        // Create a test Opportunity linked to the test Account and KCS Product
        Opportunity opp = TestDataFactory.createOpportunity(accList[0].Id, prod.Id);
    }
    
    @IsTest
    public static void handleRMNoteTest(){
        // Retrieve the test Opportunity
        Opportunity opp = [SELECT Id, KCS_Last_RM_Note__c FROM Opportunity LIMIT 1];
        
        // Create a test ContentVersion (Note)
        ContentVersion cv = new ContentVersion(
            Title = 'Test',
            PathOnClient = 'Test Note.snote',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true
        );
        
        insert cv;    
        
        // Retrieve the test ContentDocument (Note)
        ContentDocument cd = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument LIMIT 1];
        
        // Link the ContentDocument to the Opportunity
        ContentDocumentLink cdl = New ContentDocumentLink(
            LinkedEntityId = opp.id,
            ContentDocumentId = cd.Id,
            ShareType = 'V'
        );
        
        insert cdl;
        
        // Retrieve the Opportunity after the trigger execution
        Opportunity fetchOpp = [SELECT Id, KCS_Last_RM_Note__c FROM Opportunity WHERE Id =:opp.Id];
        
        // Assert that the KCS_Last_RM_Note__c field on Opportunity has been updated correctly
        system.assertEquals(fetchOpp.KCS_Last_RM_Note__c, 'Test Content');
        
        delete cd;
        
        // Retrieve the Opportunity after the trigger execution
        Opportunity fetchOppAfterDel = [SELECT Id, KCS_Last_RM_Note__c FROM Opportunity WHERE Id =:opp.Id];
        
        // Assert that the KCS_Last_RM_Note__c field on Opportunity has been updated correctly
        system.assertEquals(fetchOppAfterDel.KCS_Last_RM_Note__c, null);
    }
}