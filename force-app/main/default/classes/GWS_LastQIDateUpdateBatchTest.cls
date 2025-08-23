/**
 * Created by Ness Team on 08-05-2025.
 * GWS_LastQIDateUpdateBatch
 */
@isTest(seeAllData = false)
public class GWS_LastQIDateUpdateBatchTest {
      
    @testSetup
    static void setupTestData() {
        // Insert test data that the batch class will process
        Account objAcc = new Account(name='Test Account123');
        objAcc.HQ_Country__c = 'United States';
        insert objAcc;
        Wealth_Team__c welthObject = new Wealth_Team__c(name='Test welthObject123');
        
        insert welthObject;
        
         Map<String, Schema.RecordTypeInfo> mapInteractionRecordTypeInfo = new Map<String, RecordTypeInfo>(Schema.SObjectType.CT_PE__Activity__c.getRecordTypeInfosByDeveloperName());

                CT_PE__Activity__c interaction = new CT_PE__Activity__c(
                OwnerId = UserInfo.getUserId(),
                Name = 'MeepMeep',
                CT_PE__Start_Date_Time__c = System.now(),
              
                CT_PE__End_Date_Time__c = System.now(),
                Interaction_Sub_Type__c = 'Meeting (Video Conference)',
                Interaction_Type_CPG__c = 'Event / Meeting',
                RecordTypeId = mapInteractionRecordTypeInfo.get('Meeting').getRecordTypeId()
        );
        insert interaction;
        /*
        CT_PE__Activity_Link__c link = new CT_PE__Activity_Link__c(
                CT_PE__Contact__c = contact1.Id,
                CT_PE__Activity__c = interaction.Id
        );
        link.addError('Error Test');
        insert link;
		*/ 
        List<Contact> testRecords = new List<Contact>();
        for (Integer i = 0; i < 20; i++) {
            //Contact rec=TestDataFactory.createContact(objAcc,false);
            Contact con = new Contact();
            con.AccountId = objAcc.Id;
            con.Last_Quality_Interaction__c=interaction.Id;
            con.Wealth_Team__c=welthObject.Id;
            con.Email = 'Random'+Math.random()+'@test.com';
            con.LastName = 'Contact';
            con.FirstName = 'Test';
            testRecords.add(con);
        }
        insert testRecords;
    }
    
    @isTest
    static void testBatchExecution() {
        
        // Instantiate the batch class
        GWS_LastQIDateUpdateBatch batch = new GWS_LastQIDateUpdateBatch();
        
        // Execute the batch class
        Test.startTest();
        Database.executeBatch(batch, 100); // Specify the batch size
        Test.stopTest();
        Wealth_Team__c welthObject =[SELECT name,GWS_Last_Team_quality_Interaction_Date__c FROM Wealth_Team__c where name='Test welthObject123'];
        Contact contact = [select id,Last_Team_QI_Interaction_Date__c from Contact where LastName = 'Contact' LIMIT 1];
       
       System.assertEquals(welthObject.GWS_Last_Team_quality_Interaction_Date__c,System.today(), 'All records should be processed.');
       System.assertEquals(contact.Last_Team_QI_Interaction_Date__c,welthObject.GWS_Last_Team_quality_Interaction_Date__c, 'Expected same date value');
    }

}