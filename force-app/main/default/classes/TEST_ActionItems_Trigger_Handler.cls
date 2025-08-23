@isTest(SeeAllData=false)
public with sharing class TEST_ActionItems_Trigger_Handler {

    private static Account testAccount;
    private static CT_PE__Project__c testProject;
    @testSetup static void setupData(){
        testAccount = new Account(Name='Test Account');
        insert testAccount;

        testProject = new CT_PE__Project__c(
                Name = 'Test Project',
                CT_PE__Account__c = testAccount.Id
        );
        insert testProject;
    }

    private static void reloadData(){
        testProject = [select id, Current_Action_Items_For_Report__c, Previous_Action_Items_For_Report__c from CT_PE__Project__c where Name = 'Test Project' limit 1];
    }

    public static testMethod void test_ActionItem_Rollup(){
        reloadData();

        Test.startTest();
            System.assertEquals(null, testProject.Current_Action_Items_For_Report__c);
            System.assertEquals(null, testProject.Previous_Action_Items_For_Report__c);

            Action_Item__c actionItem = new Action_Item__c(
                    ShowonReport__c = true,
                    Deal__c = testProject.Id,
                    Deal_Current_Action_Item__c = testProject.Id,
                    Action_Item__c = 'Test Action',
                    Responsibility__c = 'John Test User'
            );
            insert actionItem;

            reloadData();
            System.assertEquals('1)Test Action-John Test User', testProject.Current_Action_Items_For_Report__c);
            System.assertEquals(null, testProject.Previous_Action_Items_For_Report__c);

            Action_Item__c actionItem2 = new Action_Item__c(
                    ShowonReport__c = true,
                    Deal__c = testProject.Id,
                    Deal_Current_Action_Item__c = testProject.Id,
                    Action_Item__c = 'Repeat Action',
                    Responsibility__c = 'Sarah Test User'
            );
            insert actionItem2;

            reloadData();
            System.assertEquals('1)Test Action-John Test User\n2)Repeat Action-Sarah Test User', testProject.Current_Action_Items_For_Report__c);
            System.assertEquals(null, testProject.Previous_Action_Items_For_Report__c);

            actionItem.Deal_Current_Action_Item__c = null;
            actionItem.Deal_Previous_Action_Item__c = testProject.Id;
            update actionItem;

            reloadData();
            System.assertEquals('1)Repeat Action-Sarah Test User', testProject.Current_Action_Items_For_Report__c);
            System.assertEquals('1)Test Action', testProject.Previous_Action_Items_For_Report__c);

            delete actionItem;

            reloadData();
            System.assertEquals('1)Repeat Action-Sarah Test User', testProject.Current_Action_Items_For_Report__c);
            System.assertEquals(null, testProject.Previous_Action_Items_For_Report__c);


        Test.stopTest();
    }
}