@IsTest(SeeAllData=false)
private class TEST_BulkPermissionCloneController {
    @TestSetup
    static void setupData() {
        Id idRecType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Advisor').getRecordTypeId();
        Account objAccount = new Account(Name='Test Account', RecordTypeId=idRecType);
        insert objAccount;
        Contact objContact = new Contact(FirstName='Test', LastName='Contact 01', Contact_ID__c='1', AccountId=objAccount.Id);
        Contact objContact2 = new Contact(FirstName='Test', LastName='Contact 02', Contact_ID__c='2', AccountId=objAccount.Id);
        insert new List<Contact> {objContact, objContact2};
        CT_PE__Fund_Vehicle__c objFundVehicle = new CT_PE__Fund_Vehicle__c(PCMS_ID__c='1');
        insert objFundVehicle;
        CT_PE__Account_Vehicle__c objAccountVehicle = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=objAccount.Id, IRIS_ID__c='1');
        insert objAccountVehicle;
        CT_PE__Permission_Type__c objPermissionType = new CT_PE__Permission_Type__c(Type__c='Document',Permission_Upload_Field__c='Other__c',Permission_Upload_Column_Header__c='Other');
        insert objPermissionType;
        CT_PE__Permission__c objPermission = new CT_PE__Permission__c();
        objPermission.CT_PE__Account__c = objAccount.Id;
        objPermission.CT_PE__Contact__c = objContact.Id;
        objPermission.CT_PE_Fund_Vehicle__c = objFundVehicle.Id;
        objPermission.CT_PE__Account_Vehicle__c = objAccountVehicle.Id;
        objPermission.CT_PE__Permission_Type__c = objPermissionType.Id;
        objPermission.CT_PE__Status__c = 'Active';
        insert objPermission;

        CT_UI__SmartTransfer__c objSTSetting = new CT_UI__SmartTransfer__c();
        objSTSetting.Name = 'Contact Permission Clone';
        objSTSetting.CT_UI__Parent_Field__c = 'CT_PE__Contact__c';
        objSTSetting.CT_UI__Target_Object__c = 'CT_PE__Permission__c';
        objSTSetting.CT_UI__Unique_Key_Values__c = 'CT_PE__Permission_Type__c;CT_PE__Contact__c;CT_PE__Account__c;CT_PE_Fund_Vehicle__c;CT_PE__Account_Vehicle__c';
        objSTSetting.CT_UI__Query_Where_Clause__c = '(CT_PE__Status__c = \'Active\' OR CT_PE__Alert_Status__c = \'Active\') AND Is_Deleted__c = FALSE';
        objSTSetting.CT_UI__Target_Fields__c = 'AutocompleteContacts_PermissionClone';
        objSTSetting.CT_UI__Action__c = 'clone';
        insert objSTSetting;

        CT_UI__SmartWidget__c objWidgetSetting = new CT_UI__SmartWidget__c();
        objWidgetSetting.Name = objSTSetting.CT_UI__Target_Fields__c;
        objWidgetSetting.CT_UI__Label__c = 'Contact';
        objWidgetSetting.CT_UI__AutoComplete_Search_Fields__c = 'Name,Contact_String__c';
        objWidgetSetting.CT_UI__AutoComplete_Target_Object__c = 'CT_PE__Permission__c';
        objWidgetSetting.CT_UI__AutoComplete_Target_Field__c = 'CT_PE__Contact__c';
        objWidgetSetting.CT_UI__AutoComplete_Target_Parent_Field__c = 'CT_PE__Contact__c';
        objWidgetSetting.CT_UI__Object__c = 'Contact';
        objWidgetSetting.CT_UI__Field__c = 'CT_PE__Contact__c';
        objWidgetSetting.CT_UI__Filter__c = '(RecordType.DeveloperName = \'External_Contact\' OR RecordType.DeveloperName = \'Internal_Contact\')';
        objWidgetSetting.CT_UI__Type__c = 'AutoCompleteText';
        insert objWidgetSetting;
    }

    @IsTest
    static void test_getSettings() {
        Contact objContact = [SELECT Id FROM Contact WHERE Contact_ID__c='1'];
        Test.startTest();
        BulkPermissionClone_Controller.AuraResponse objResponse = BulkPermissionClone_Controller.getSettings(objContact.Id);
        Test.stopTest();
        System.assert(objResponse.isSuccess);
    }

    @IsTest
    static void test_Exception() {
        delete CT_UI__SmartTransfer__c.getAll().get('Contact Permission Clone');
        Contact objContact = [SELECT Id FROM Contact WHERE Contact_ID__c='1'];
        Test.startTest();
        BulkPermissionClone_Controller.AuraResponse objResponse = BulkPermissionClone_Controller.getSettings(objContact.Id);
        Test.stopTest();
        System.assert(!objResponse.isSuccess);
    }

    @IsTest
    static void test_cloneContactPermission() {
        Contact objContact = [SELECT Id FROM Contact WHERE Contact_ID__c='1'];
        Contact objContact2 = [SELECT Id FROM Contact WHERE Contact_ID__c='2'];
        Test.startTest();
        BulkPermissionClone_Controller.AuraResponse objResponse = BulkPermissionClone_Controller.clonePermissions(objContact.Id, new List<Id>{objContact2.Id});
        Test.stopTest();
        System.assert(objResponse.isSuccess);
    }
}