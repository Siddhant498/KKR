@isTest
public class Test_UpdateContactsBatch {

    static testmethod void testMethod11(){
        List<Contact> testContacts = new List<Contact>();
        for(Integer i=0;i<5;i++){
            Contact con = new Contact();
            con.LastName = 'TestContact'+i;
            testContacts.add(con);
        }
        
        insert testContacts;
            
        test.startTest();
        UpdateContactsBatch batch = new UpdateContactsBatch();
        Database.executeBatch(batch);
        test.stopTest();
    }
}