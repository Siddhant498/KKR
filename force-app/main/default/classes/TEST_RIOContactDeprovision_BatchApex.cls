@isTest
public class TEST_RIOContactDeprovision_BatchApex {
    
    @isTest static void testLastLogin3YearsAgo(){
        String con_InterRecTypId2 = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByDeveloperName().get('Internal_Contact').getRecordTypeId();
        Contact con  = new Contact();
        con.lastName = 'test';
        con.RecordTypeId = con_InterRecTypId2;
        con.Last_Logged_In__c = System.now().addMonths(-37);
        con.Web_Access__c = true;
        con.LPAC_Member_Flag__c= false;
        con.Welcome_Email_Sent_Time__c = System.now().addMonths(-37);   
        insert con;
        
        Test.startTest();
        RIOContactDeprovision_BatchApex sch = new RIOContactDeprovision_BatchApex();
        sch.execute(null);
        //Database.executeBatch(new RIOContactDeprovision_BatchApex());
        Test.stopTest();
    }
    
    @isTest static void testLastLoginNull(){
        String con_InterRecTypId2 = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByDeveloperName().get('Internal_Contact').getRecordTypeId();
        Contact con  = new Contact();
        con.lastName = 'test';
        con.RecordTypeId = con_InterRecTypId2;
        con.Last_Logged_In__c = null;
        con.Web_Access__c = true;
        con.LPAC_Member_Flag__c= false;
        con.Welcome_Email_Sent_Time__c = System.now().addMonths(-37);   
        insert con;
        
        Test.startTest();
        Database.executeBatch(new RIOContactDeprovision_BatchApex());
        Test.stopTest();
    }

}