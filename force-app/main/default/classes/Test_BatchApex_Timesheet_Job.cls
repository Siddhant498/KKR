/**
 * Created by codecaesar on 5/1/20.
 */

@IsTest
private class Test_BatchApex_Timesheet_Job {
    @IsTest
    static void testBehavior() {
        CT_PE__System_Batch_Job__c thisBatch = new CT_PE__System_Batch_Job__c(
                Name = 'Timesheet Batch',
                CurrencyIsoCode = 'USD',
                CT_PE__Active__c = true,
                CT_PE__Apex_Class__c = 'BatchApex_Timesheet_Job',
                CT_PE__Frequency_Minutes__c = 15.0,
                CT_PE__Job_Parameters__c = 'BatchApex_Timesheet_Job',
                CT_PE__Query_Where_Clause__c = 'RecordType.Name = \'Europe\' AND ((Hours_1__c != NULL AND W_C_Monday_1__c > LAST_N_MONTHS:2) OR (Hours_2__c != NULL AND W_C_Monday_2__c > LAST_N_MONTHS:2) OR (Hours_3__c != NULL AND W_C_Monday_3__c > LAST_N_MONTHS:2) OR (Hours_4__c != NULL AND W_C_Monday_4__c > LAST_N_MONTHS:2))');
        insert thisBatch;
        CT_PE__Timesheet_Type__c thisTime = new CT_PE__Timesheet_Type__c(
                Name = 'KKR Europe',
                CurrencyIsoCode = 'USD',
                CT_PE__Missing_Timesheet_Allocation_Threshhold__c = 60.0,
                CT_PE__Period_Selector_Future_Periods_Shown__c = 2.0,
                CT_PE__Period_Selector_Past_Periods_Shown__c = 2.0,
                CT_PE__Require_Complete_Draft__c = false,
                CT_PE__Show_Availability__c = false,
                CT_PE__Show_Confirmation__c = false,
                CT_PE__Show_MDs__c = false,
                CT_PE__Show_Save_Draft__c = false,
                CT_PE__Show_Submit__c = false,
                CT_PE__Show_Total__c = true,
                CT_PE__Show_Unit_Picklist__c = true,
                CT_PE__Submit_Days_From_End__c = -1.0,
                CT_PE__Time_Allocation_Unit__c = 'Hour',
                CT_PE__Unit_Picklist_Values__c = '1,2,3,4,10',
                CT_PE__Start_of_Week__c = 'Sunday');
        insert thisTime;

        CT_PE__Timesheet_Period__c period1 = new CT_PE__Timesheet_Period__c(
                CT_PE__End__c = Date.newInstance(2020,05,02),
                CT_PE__Start__c = Date.newInstance(2020,04,26),
                CT_PE__Timesheet_Type__c = thisTime.ID);
        insert period1;
        CT_PE__Timesheet_Period__c period2 = new CT_PE__Timesheet_Period__c(
                CT_PE__End__c = Date.newInstance(2020,04,25),
                CT_PE__Start__c = Date.newInstance(2020,04,20),
                CT_PE__Timesheet_Type__c = thisTime.ID);
        insert period2;
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Company').getRecordTypeId();
        Account thisAccount = new Account(
                Name = 'KKR',
                Type = 'Investment Bank',
                RecordTypeId = accountRecordTypeId,
                Website = 'www.7-eleven.com',
                CurrencyIsoCode = 'USD',
                CT_PE__Data_Governance_Status__c = 'New',
                CT_PE__Migration_Source__c = 'KKR_RIO',
                Company_Id__c = '11354',
                Industry_Team__c = 'Industrial',
                HQ_Country__c = 'France',
                Company_StatusEU__c = 'Tracked',
                Deal_Count__c = 1.0,
                EBITDA_Size__c = '100-200',
                Interest_Level__c = 'High Priority - Near Term',
                Public__c = 'No',
                Status_Date_Change__c = Date.newInstance(2020,04,29),
                Created_from_Deal__c = false,
                AUM_Tax_Exempt__c = false,
                CKA_ID__c = '99999999',
                CKA_Status__c = 'Not Applicable',
                CPG_Institution_Type__c = 'Pension Fund (Corporate)',
                Investor_Count__c = 0.0,
                RIO_Load_Data_Check__c = true,
                Registered_Country__c = 'United States',
                Sponsor_Checkbox__c = false);
        insert thisAccount;
        List<Contact> contactList = new List<Contact>();
        Id contactRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId();
        for (Integer counter = 0; counter < 100; counter++) {
            Contact thisContact = new Contact(
                    AccountId = thisAccount.id,
                    LastName = 'Rogan'+counter,
                    FirstName = 'Joey'+counter,
                    RecordTypeId = contactRecordTypeId);
            contactList.add(thisContact);
        }
        insert contactList;

        List<CT_PE__Project__c> projectList = new List<CT_PE__Project__c>();
        Id dealRecordTypeId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Europe').getRecordTypeId();

        for (Integer newcounter = 0; newcounter < 2; newcounter++) {
            CT_PE__Project__c thisProject = new CT_PE__Project__c(
                    Name = 'Test Deal'+newcounter,
                    CurrencyIsoCode = 'USD',
                    RecordTypeId = dealRecordTypeId,
                    CT_PE__Status__c = 'Active Evaluation',
                    Re__c = 'France',
                    BU__c = 'Euro PE',
                    EqLo__c = 1.0,
                    EqHi__c = 2.0,
                    Portfolio_Add_On__c = false,
                    Regenerate_Entitlements__c = false,
                    Equity_Need_Date__c = Date.newInstance(2020,04,29),
                    Is_Public__c = 'Yes',
                    Date_Initiated__c = Date.newInstance(2020,04,29),
                    Date_Initiated_Original__c = Date.newInstance(2020,04,29),
                    Inbounds__c = true,
                    HQ_Country__c = 'France',
                    Deal_Stage__c = 'Early Diligence',
                    Confi_Locked__c = false,
                    High_Security__c = false,
                    Ultrasecure__c = false,
                    Americas_Office_Count__c = 1.0,
                    Asia_Office_Count__c = 0.0,
                    IJPN__c = false,
                    Europe_Office_Count__c = 0.0,
                    Hours_1__c = 15.0,
                    Is_Public_EU__c = 'Yes');
            thisProject.W_C_Monday_1__c = Date.newInstance(2020,04,26);
            thisProject.Hours_1__c = 15.0;
            thisProject.W_C_Monday_2__c = Date.newInstance(2020,04,26);
            thisProject.Hours_2__c = 15.0;
            thisProject.W_C_Monday_3__c = Date.newInstance(2020,04,26);
            thisProject.Hours_3__c = 15.0;
            thisProject.W_C_Monday_4__c = Date.newInstance(2020,04,26);
            thisProject.Hours_4__c = 15.0;
            projectList.add(thisProject);
        }

        System.debug(projectList.size());
        upsert projectList;
        test.startTest();
        BatchApex_Timesheet_Job obj = new BatchApex_Timesheet_Job();
        DataBase.executeBatch(obj);
        test.stopTest();

        System.debug([SELECT ID FROM CT_PE__Timesheet__c].size());



    }
}