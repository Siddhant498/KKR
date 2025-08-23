@isTest(seeAllData = false)
private class TEST_PermissionLoading {

    @testSetup static void TEST_Setup() {
        List<CT_PE__Permission_Type__c> lstPermissionTypes = new List<CT_PE__Permission_Type__c>{
                new CT_PE__Permission_Type__c(Name='Capital Calls/Distributions', Permission_Upload_Column_Header__c='Capital Calls/Distributions', Permission_Upload_Field__c='Cap_Calls__c', Type__c='Document'),
                new CT_PE__Permission_Type__c(Name='Authorized Signatory', Permission_Upload_Column_Header__c='Authorized Signatory', Permission_Upload_Field__c='Authorized_Signatory__c', Type__c='Role')
        };
        insert lstPermissionTypes;

        Id idRecType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('CKA').getRecordTypeId();
        Account testAccount = new Account(Name='Test Account', RecordTypeId=idRecType);
        insert testAccount;

        Contact testContact = new Contact(LastName='Test Contact', Contact_Id__c='12345');
        insert testContact;

        CT_PE__Fund_Vehicle__c testFundVehicle = new CT_PE__Fund_Vehicle__c(PCMS_ID__c='22222');
        insert testFundVehicle;

        CT_PE__Account_Vehicle__c testAccountVehicle = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=testAccount.Id, IRIS_ID__c='33333');
        insert testAccountVehicle;

        CT_PE__Finaccount__c testInvestment = new CT_PE__Finaccount__c(CT_PE__Account__c=testAccount.Id, CT_PE__Account_Vehicle__c=testAccountVehicle.Id);
        insert testInvestment;
    }

    private static testMethod void TEST_LoadPermissions() {
        ContentVersion cv = new ContentVersion(
                Title = 'Test',
                PathOnClient = 'Test.csv',
                VersionData = blob.valueof('CT_PE__Contact__c,-,CT_PE_Fund_Vehicle__c,-,CT_PE__Account_Vehicle__c,-,CT_PE__Status__c / CT_PE__Alert_Status__c,Type__c - Document / CT_PE__Permission_Type__c ,,,,,,,,,,,,,\nMandatory,Optional,Mandatory,Optional,Mandatory,Optional,Mandatory,Optional,Optional,Optional,Optional,Optional,Optional,Optional,Optional,Optional,Optional,Optional,Optional,Optional,Optional\n,,,,,,Document Permissions,,,,,,,,,,Roles,,,,\nContact ID,Contact Name,Fund ID,Fund Name,IRIS ID,Investor Name,Permissions to Apply,Capital Calls/Distributions,Other,Portfolio Company Documents,General Information,Read Only Document Types,Regulatory & Legal,Reporting,Tax Documents,KKR Internal,Authorized Signatory,Decision Maker,FATCA,Wire Instructions,IFS Statements\n12345,Test Contact,22222,Asia Infrastructure SCSp,33333,California teachers,Portal + Mailing,X,X,X,X,,X,X,,,X,X,,X,'),
                IsMajorVersion = true
        );
        insert cv;
        Id contentDocumentId = [select Id, ContentDocumentId from ContentVersion where Id = :cv.Id].ContentDocumentId;

        List<Id> lstFileIds = new List<Id>{contentDocumentId};
        PermissionLoadingAction_Controller.saveBulkActionPermission(lstFileIds);

        List<Bulk_Action__c> lstBulkActions = [select ID from Bulk_Action__c];
        for (Bulk_Action__c ba : lstBulkActions) {
            ba.Status__c='Submitted';
        }

        update lstBulkActions;
        system.debug([select Id, Issues__c from Bulk_Action_Permission_Upload_Item__c where Bulk_Action__r.Status__c='Submitted']);

        Test.startTest();
        Database.executeBatch(new BatchApex_BulkPermissions_Job());
        Test.stopTest();

        CT_PE__Finaccount__c testInvestment = [select Id from CT_PE__Finaccount__c limit 1];
        insert new CT_PE__System_Deferred_Batch_Job__c(Id_List__c=testInvestment.Id,CT_PE__Status__c = 'Pending');
        Database.executeBatch(new BatchApex_DeferredUpdate_Job());
    }
}