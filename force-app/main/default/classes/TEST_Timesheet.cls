@isTest(SeeAllData=false)
private with sharing class TEST_Timesheet {

    static testmethod void Test_Timesheet_Controller() {
        Account testAccount = new Account(Name='Test Account');
        insert testAccount;

        Contact internalContact = new Contact(LastName='Internal', AccountId=testAccount.Id, CT_PE__Employee_User__c=UserInfo.getUserId());
        insert internalContact;

        CT_PE__Project__c testProject = new CT_PE__Project__c(Name='Deal Log 1');
        insert testProject;

        CT_PE__Project_Team_Member__c testTeamMember = new CT_PE__Project_Team_Member__c(CT_PE__Team_Member__c=internalContact.Id, CT_PE__Project__c=testProject.Id);
        insert testTeamMember;

        CT_PE__Timesheet_Type__c timesheetType = new CT_PE__Timesheet_Type__c(CT_PE__Required_Fields__c='unit', CT_PE__Show_MDs__c=true);
        insert timesheetType;

        CT_PE__Timesheet_Related_To__c relatedTo = new CT_PE__Timesheet_Related_To__c(Name='Deal Log Project', CT_PE__Object__c='CT_PE__Project__c', CT_PE__Filter__c='Name like \'Deal Log%\'', CT_PE__Order__c=1, CT_PE__Category_Values__c='Deal Log',
                CT_PE__Timesheet_Line_Item_Field__c='CT_PE__Related_Project__c', CT_PE__MD_Prepop_Type__c='Related Child Object', CT_PE__MD_Prepop_Child_Field__c='CT_PE__Team_Member__c', CT_PE__MD_Prepop_Child_Object__c='CT_PE__Project_Team_Member__c',
                CT_PE__MD_Prepop_Child_Parent_Field__c='CT_PE__Project__c', CT_PE__MD_Prepop_Child_Filter__c='Id != null', CT_PE__Child_Object__c='CT_PE__Project_Team_Member__c', CT_PE__Child_Parent_Field__c='CT_PE__Project__c', CT_PE__Child_Filter__c='CT_PE__Team_Member__r.CT_PE__Employee_User__c= \'[userId]\'');
        insert relatedTo;

        CT_PE__Timesheet_Period__c timesheetPeriod1 = new CT_PE__Timesheet_Period__c(CT_PE__Timesheet_Type__c=timesheetType.Id, CT_PE__Start__c=System.today().toStartOfWeek());
        CT_PE__Timesheet_Period__c timesheetPeriod2 = new CT_PE__Timesheet_Period__c(CT_PE__Timesheet_Type__c=timesheetType.Id, CT_PE__Start__c=System.today().toStartOfWeek().addDays(-7));
        CT_PE__Timesheet_Period__c timesheetPeriod3 = new CT_PE__Timesheet_Period__c(CT_PE__Timesheet_Type__c=timesheetType.Id, CT_PE__Start__c=System.today().toStartOfWeek().addDays(-14));
        CT_PE__Timesheet_Period__c timesheetPeriod4 = new CT_PE__Timesheet_Period__c(CT_PE__Timesheet_Type__c=timesheetType.Id, CT_PE__Start__c=System.today().toStartOfWeek().addDays(7));
        CT_PE__Timesheet_Period__c timesheetPeriod5 = new CT_PE__Timesheet_Period__c(CT_PE__Timesheet_Type__c=timesheetType.Id, CT_PE__Start__c=System.today().toStartOfWeek().addDays(14));
        insert new List<CT_PE__Timesheet_Period__c>{timesheetPeriod1, timesheetPeriod2, timesheetPeriod3, timesheetPeriod4, timesheetPeriod5};

        CT_PE__Timesheet__c timesheet = new CT_PE__Timesheet__c(CT_PE__Timesheet_Period__c=timesheetPeriod1.Id, CT_PE__Contact__c=internalContact.Id);
        insert timesheet;

        Map<String, String> response = U_Timesheet_Controller.initialize();
        response = U_Timesheet_Controller.changePeriod(timesheetPeriod1.Id, internalContact.Id, new List<String>());

        U_Timesheet_Controller.TimesheetLineItemHelper tliHelper = new U_Timesheet_Controller.TimesheetLineItemHelper(new CT_PE__Timesheet_Line_Item__c(CT_PE__Timesheet__c=timesheet.Id, CT_PE__Related_Project__c=testProject.Id, CT_PE__Units__c=10));
        response = U_Timesheet_Controller.saveAndQueryLineItems(JSON.serialize(new List<U_Timesheet_Controller.TimesheetLineItemHelper>{tliHelper}), JSON.serialize(timesheetType), 0, timesheet.Id, new List<String>());
        U_Timesheet_Controller.save(JSON.serialize(new List<U_Timesheet_Controller.TimesheetLineItemHelper>{tliHelper}), JSON.serialize(timesheet), JSON.serialize(timesheetType), internalContact.Id, new List<String>(), true);
        U_Timesheet_Controller.unsubmit(timesheet.Id);
        System.assertEquals(false, timesheet.CT_PE__Submitted__c);

        response = U_Timesheet_Controller.copyFromPreviousWeek(timesheetPeriod1.Id, internalContact.Id, new List<String>(), timesheetType.Id);
        response = U_Timesheet_Controller.deleteLineItem(JSON.serialize(new List<U_Timesheet_Controller.TimesheetLineItemHelper>{tliHelper}), 0);
    }
}