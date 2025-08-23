@IsTest
private class DynamicListViewControllerTest {
    
    @TestSetup
    private static void DataSetUp(){
        
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs (thisUser) {
            Profile pf= [Select Id from profile where Name='System Administrator']; 
            User us=new User(firstname = 'KKR', 
                             lastName = 'LLP', 
                             email = 'TestTeam@kkr.com',
                             Username ='KKRLLP@kkr.com', 
                             EmailEncodingKey = 'ISO-8859-1',
                             Alias ='kkrAcc', 
                             TimeZoneSidKey = 'America/Los_Angeles', 
                             LocaleSidKey = 'en_US', 
                             LanguageLocaleKey = 'en_US', 
                             ProfileId = pf.Id
                            ); 
            insert us;
            
            Account acc = new Account(Name='KKR', CKA_ID__c='1');
            insert acc;
            
            List<Contact> lstOfContacts = new List<Contact>();
            Id contRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId();
            Contact objContact = new Contact(FirstName='Test', LastName='Contact 1', AccountId=acc.Id, Deleted__c=false, Archived__c=false,recordTypeId = contRecordTypeId);
            lstOfContacts.add(objContact);
            Contact objContactOne = new Contact(FirstName='Test', LastName='Contact 2', AccountId=acc.Id, Deleted__c=false, Archived__c=false,recordTypeId = contRecordTypeId);
            lstOfContacts.add(objContactOne);
            insert lstOfContacts;
            
            Case caseObj1 = new Case(AccountId=acc.Id);
            caseObj1.Email__c = 'test@email1.com';
            insert caseobj1;
        }
    }
    
    @IsTest
    private static void getFieldTypeTest(){
        DynamicListViewController.getFieldType('Case','AccountId');
    }
    
    @IsTest
    private static void getRecordsWithColumnsTest(){
        Map<string,string> filterValues = new Map<String,String>();
        filterValues.put('Request_Type__c','Mailing Only');
        List<Map<String, String>> colFilterInfo = new List<Map<String, String>>();
        Map<String, String> filterWidgets = new Map<String, String>();
        filterWidgets.put('fieldName', 'OwnerId');
        filterWidgets.put('label', 'Owner');
        colFilterInfo.add(filterWidgets);
        
        Id userID=[ select id from user where firstname ='KKR' Limit 1].id;
        case cse=[select id from case where Email__c = 'test@email1.com' limit 1];

        DynamicListViewController.getRecordsWithColumns('Draft_Requests',userID,true,filterValues,true,colFilterInfo,true);
        DynamicListViewController.getRecordsWithColumns('Draft_Requests',userID,false,filterValues,false,colFilterInfo,false);
        DynamicListViewController.getNextBatchRecords('Draft_Requests',userID,true,filterValues,true,colFilterInfo,cse.id);
        DynamicListViewController.getNextBatchRecords('Draft_Requests',userID,false,filterValues,false,colFilterInfo,cse.id);

        DynamicListViewController.getOwnerEnabledValue('Draft_Requests');
    }
    
    @IsTest
    private static void updateDraftValuesTest(){
        
        List<Account> lstAccount = new List<Account>();
        lstAccount = [Select id from account];
        DynamicListViewController.updateDraftValues(lstAccount);
        DynamicListViewController.getURLlinks('Create_New_Intake_Request');
        DynamicListViewController.getRecordURL('Create_New_Intake_Request');
        DynamicListViewController.getButtonUrl('New_TimeTrade_Invitation_Lightning');
    }
    
    @IsTest
    Public static void getCustomButtonLabelsTest(){
        list<String> buttonList = new list<String>{'Create_New_Intake_Request','New_TimeTrade_Invitation_Lightning'};
            DynamicListViewController.getCustomButtonLabels(buttonList,'Case');
    }
    
    @IsTest
    Public static void getWidgetInformationTest(){
        DynamicListViewController.getWidgetInformation('Draft_Requests');
    }
    
    @IsTest
    Public static void getRecordDataTest(){
        case cse=[select id from case where Email__c = 'test@email1.com' limit 1];
        sObject result= DynamicListViewController.getRecordData(cse.id,'Email__c','Case');
        System.assertNotEquals(null, result);
        System.assertEquals(cse.Id, result.id);
    }
    
    @IsTest
    Public static void getRecordDataExceptionTest(){
        sObject resultException= DynamicListViewController.getRecordData('','Email__c','Case');
        System.assertEquals(null, resultException);
    }

}