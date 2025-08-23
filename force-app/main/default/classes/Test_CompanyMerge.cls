/**
 * Created by codecaesar on 5/6/20.
 */

@IsTest
private class Test_CompanyMerge {
    @IsTest
    static void testBehavior() {

        CT_PE__Permission_Type__c thisPermissionType = new CT_PE__Permission_Type__c(
                Name = 'Capital Calls/Distributions',
                CurrencyIsoCode = 'USD',
                CT_PE__Default_Active__c = false,
                CT_PE__Default_Alert__c = false,
                CT_PE__Order__c = 10.0,
                CT_PE__Enable_Security_Document__c = false,
                CT_PE__Enable_Security_Notification__c = false,
                Migration_Id__c = '20001',
                Show_In_Permission_Manager__c = false,
                Type__c = 'Document');

        insert thisPermissionType;

        RecordType rioRecordType = [select Id from RecordType where SobjectType='Account' and Name='CKA'];
        List<Account> FromAccounts = new List<Account>();
        for (Integer i = 0; i < 5; i++) {
            Account account = new Account(
                    Name = 'Cool'+i,
                    CKA_ID__c = '12'+i,
                    RecordTypeId=rioRecordType.Id);
            FromAccounts.add(account);
        }
        insert FromAccounts;

        RecordType rioContactRecordType = [select Id from RecordType where SobjectType='Contact' and Name!='CPG Contact'][0];
        Contact testContact = new Contact(LastName='Test Contact',
                RecordTypeId=rioContactRecordType.Id,
                AccountId=FromAccounts[0].Id);
        insert testContact;

        CT_PE__Permission__c thisPermission = new CT_PE__Permission__c(
                CurrencyIsoCode = 'USD',
                CT_PE__Account__c = FromAccounts.get(0).ID,
                CT_PE__Permission_Type__c = thisPermissionType.ID,
                CT_PE__Active__c = true,
                CT_PE__Alert_Status__c = 'Inactive',
                CT_PE__Alerts__c = false,
                CT_PE__Status__c = 'Active',
                Alert_on_Mailing__c = false,
            	Migration_Id__c = '10020|25|798|20007',
                Is_Deleted__c = false,
                CT_PE__Contact__c=testContact.Id);
        insert thisPermission;
        CT_PE__Account_Vehicle__c thisAccountVehicle = new CT_PE__Account_Vehicle__c(
                Name = '1055218 Ontario Limited',
                CurrencyIsoCode = 'USD',
                CT_PE__Account__c = '0011H00001w3HSFQA2',
                CT_PE__ERISA__c = false,
                CT_PE__Entity_Type__c = 'Corporation or Company',
                CT_PE__Migration_Id__c = '3419',
                CT_PE__Migration_Source__c = 'KKR_RIO',
                CT_PE__New_Issue_Ineligible__c = false,
                CT_PE__Registered_City__c = 'Toronto',
                CT_PE__Registered_Country__c = 'Canada',
                CT_PE__Registered_Postal_Code__c = 'M2N 6Y2',
                CT_PE__Registered_Street__c = '90 Sheppard Avenue East, Suite 600, Toronto, Ontario, Canda, M2N 6Y2 Suite 600, Toronto',
                CT_PE__Status__c = 'N/A',
                CT_PE__Total_Finaccount_Amount__c = 7000000.0,
                Accredited_Investor__c = false,
                Discretionary_Investor__c = false,
                Domicile_Tax__c = 'Canada',
                Entity_Id__c = '628',
                Form_PF_Type_ID__c = '(k) State or municipal governmental pension plans',
                IRIS_ID__c = '3419',
                Investor_Name_300__c = '1055218 Ontario Limited',
                Investor_Name_Truncated__c = '1055218 Ontario Limited',
                Investor_Type__c = 'LP',
                Jurisdiction__c = 'Canada',
                KKR_Entity__c = true,
                Legal_Name__c = '1055218 Ontario Limited',
                Officers__c = false,
                Principle_Place_of_Business_Line_1__c = '90 Sheppard Avenue East',
                Principle_Place_of_Business_Line_2__c = 'Suite 600, Toronto',
                Principle_Place_of_Business_Zip_Code__c = 'M2N 6Y2',
                Product_Count__c = 1.0,
                Qualified_Purchaser__c = false,
                Region__c = 'Americas',
                RIO_Load_Data_Check__c = true);
        insert thisAccountVehicle;
        CT_PE__Fund_Vehicle__c thisFundVehicle = new CT_PE__Fund_Vehicle__c(
                OwnerId = '0051H000007WDZMQA4',
                Name = '1976 Fund',
                CurrencyIsoCode = 'USD',
                CT_PE__Fund__c = 'a0c1H00000DnoRoQAJ',
                CT_PE__Migration_Source__c = 'KKR_RIO',
                CT_PE__Short_Name__c = '1976 Fund',
                CT_PE__Total_Finaccount_Amount__c = 0.0,
                AKA_Name_s__c = '1976 Fund',
                Appian_ID__c = '257',
                Balance_Sheet_Investor_Count__c = 0.0,
                Balance_Sheet_Total_Commitment_Amount__c = 0.0,
                Blocker__c = false,
                CPG_ID__c = '5',
                Commitment_Currency__c = 'USD',
                Current_Total_Comm_Amount_no_Internal__c = 0.0,
                DX_Class_Id__c = 'Private Equity',
                DX_Manager__c = 'Private Equity',
                DX_Strategy_ID__c = 'PE - Americas',
                EEA_Regulated__c = false,
                Fund_Groupings__c = 'Private Equity',
                Fund_of_One__c = false,
                GP_Count__c = 0.0,
                GP_Total_Commitment_Amount__c = 0.0,
                Internal_Count__c = 0.0,
                Internal_Total_Commitment_Amount__c = 0.0,
                Investment_Advisor__c = 'Kohlberg Kravis Roberts & Co L.P.',
                Investor_Count__c = 0.0,
                LP_Total_Commitment_Amount__c = 0.0,
                PCMS_ID__c = '8',
                RIO_Load_Data_Check__c = true,
                Vehicle_Type__c = 'Main Vehicle',
                of_Companies__c = 0.0,
                of_LPs__c = 0.0,
                of_Subscriptions__c = 0.0);
        insert thisFundVehicle;

        CT_PE__Finaccount__c finAccount = new CT_PE__Finaccount__c(
                CT_PE__Account_Vehicle__c = thisAccountVehicle.ID,
                CT_PE__Fund_Vehicle__c = thisFundVehicle.ID,
                CT_PE__Account__c = FromAccounts.get(0).ID);
        insert finAccount;
        List<Contact> contactList = new List<Contact>();
        List<CT_PE__Finaccount__c> finAccountList = new List<CT_PE__Finaccount__c>();
        List<Case> caseList = new List<Case>();
        List<Company_Note__c> noteList = new List<Company_Note__c>();
        Integer counter = 0;
        For (Account thisAccount : FromAccounts) {

            Contact contact = new Contact(
                    AccountId = thisAccount.ID,
                    LastName = 'Smith'+counter,
                    FirstName = 'Joe',
                    Email = 'joe@smith'+counter+'.com');
            Company_Note__c thisNote = new Company_Note__c();
            thisNote.Company__c=thisAccount.ID;
            thisNote.Notes__c = thisAccount.ID;
            noteList.add(thisNote);



            Case thisCase = new Case(
                    AccountId = thisAccount.ID,
                    Status = 'Not Started',
                    Origin = 'Email',
                    Priority = 'Normal');
            caseList.add(thisCase);


            contactList.add(contact);
            counter++;
        }
        insert contactList;
        insert noteList;
        insert caseList;


        List<Account> ToAccounts = new List<Account>();
        for (Integer i = 0; i < 10; i++) {
            Account account = new Account(
                    Name = 'Bean'+i,
                    CKA_ID__c = '21'+i);
            ToAccounts.add(account);
        }
        insert ToAccounts;

        test.startTest();

            List<Company_Merge__c> CompanyMergeList = new List<Company_Merge__c>();
            for (Integer i = 0; i < 5; i++) {
                Company_Merge__c thisMerge = new Company_Merge__c();
                thisMerge.MergeFrom_CPG_Company_Id__c = FromAccounts.get(i).CKA_ID__c;
                thisMerge.MergeTo_CPG_Company_Id__c = ToAccounts.get(i).CKA_ID__c;
                CompanyMergeList.add(thisMerge);
            }
            insert CompanyMergeList;


        test.stopTest();
    }
}