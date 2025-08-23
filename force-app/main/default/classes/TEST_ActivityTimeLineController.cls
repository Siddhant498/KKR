@isTest
public with sharing class TEST_ActivityTimeLineController {
    @IsTest
    static void ActivityTimeLineControllerTestMethod(){

        Account acc = new Account(Name='Test Account');
        insert acc;
        Contact con = new Contact(FirstName='Test', LastName='Contact', AccountId=acc.Id);
        insert con;
        List<RecordType> rtypesMeet =  [Select Name, Id, DeveloperName
        From RecordType
        where sObjectType='CT_PE__Activity__c' and DeveloperName='Meeting'];

        et4ae5__SendDefinition__c sendDefinition = new et4ae5__SendDefinition__c();
        sendDefinition.et4ae5__Campaigns__c = 'test';
        insert sendDefinition;

        et4ae5__IndividualEmailResult__c ier1 = new et4ae5__IndividualEmailResult__c(
                et4ae5__SendDefinition__c=sendDefinition.Id,
                et4ae5__Contact__c = con.Id,
                et4ae5__DateSent__c = System.now().addDays(-5)
        );
        insert ier1;

        Test.startTest();


        CT_PE__Activity__c  objActivity =new CT_PE__Activity__c();
        objActivity.Name = 'Test-Activity-1';
        objActivity.CT_PE__End_Date_Time__c = Datetime.now().addDays(-5);
        objActivity.CT_PE__Start_Date_Time__c = Datetime.now().addDays(-5);
        objActivity.CT_PE__Note_Followup_Sent__c = false;
        objActivity.recordtypeid = rtypesMeet[0].Id;

        CT_PE__Activity__c  objActivity2 =new CT_PE__Activity__c();
        objActivity2.Name = 'Test-Activity-2';
        objActivity2.CT_PE__End_Date_Time__c = Datetime.now().addDays(5);
        objActivity2.CT_PE__Start_Date_Time__c = Datetime.now().addDays(5);
        objActivity2.CT_PE__Note_Followup_Sent__c = false;
        objActivity2.Interaction_Type_CPG__c = 'Email';
        objActivity2.recordtypeid = rtypesMeet[0].Id;

        CT_PE__Activity__c  objActivity3 =new CT_PE__Activity__c();
        objActivity3.Name = 'Test-Activity-2';
        objActivity3.CT_PE__End_Date_Time__c = Datetime.now().addDays(-5);
        objActivity3.CT_PE__Start_Date_Time__c = Datetime.now().addDays(-5);
        objActivity3.CT_PE__Note_Followup_Sent__c = false;
        objActivity3.Interaction_Type_CPG__c = 'Email';
        objActivity3.recordtypeid = rtypesMeet[0].Id;

        insert new List<CT_PE__Activity__c>{objActivity, objActivity2, objActivity3};

        CT_PE__Activity_Note__c activityNote1 = new CT_PE__Activity_Note__c(CT_PE__Activity__c=objActivity.Id, CT_PE__Plaintext__c='test1');
        CT_PE__Activity_Note__c activityNote2 = new CT_PE__Activity_Note__c(CT_PE__Activity__c=objActivity2.Id, CT_PE__Plaintext__c='test1');

        insert new List<CT_PE__Activity_Note__c>{activityNote1, activityNote2};

        CT_PE__Activity_Link__c objActLink = new CT_PE__Activity_Link__c();
        objActLink.CT_PE__Activity__c = objActivity.Id;
        objActLink.CT_PE__Contact__c=con.Id;

        CT_PE__Activity_Link__c objActLink2 = new CT_PE__Activity_Link__c();
        objActLink2.CT_PE__Activity__c = objActivity2.Id;
        objActLink.CT_PE__Contact__c=con.Id;
        List<CT_PE__Activity_Link__c> lstOfACtivityLink = new List<CT_PE__Activity_Link__c>();
        lstOfACtivityLink.add(objActLink);
        lstOfACtivityLink.add(objActLink2);

        insert lstOfACtivityLink;
        //CustomSettingsHelper.newMockCustomSettings('Application_Settings__c',new Application_Settings__c(Name = 'System Administrator', Setting_Name__c = 'DSTProfileId', Setting_Value__c = '00e0P000000NRmzXYZ', Setting_Id__c = 58));

        ActivityTimeLineController.ActivityWrapper ret1 = ActivityTimeLineController.getActivities(con.Id, 1, 'ContGeneral', 'ASC', false,0, true, false, false,'');
        ActivityTimeLineController.ActivityWrapper ret2 = ActivityTimeLineController.getActivities(con.Id, 1, 'ContGeneral', 'DESC', true,0, false, false, false,'');
        ActivityTimeLineController.picklistWrapperParent lstOfPickVal = ActivityTimeLineController.getPicklistValues(new List<String>{'CT_PE__Type__c'});
        Test.stopTest();

        //System.assert(ret1.activitiesNumber==1);
        //System.assert(ret2.activitiesNumber==1);
        //System.assert(lstOfPickVal.picklistVar.size()!=0);


    }
}