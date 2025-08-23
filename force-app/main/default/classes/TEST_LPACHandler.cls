@isTest(SeeAllData=false)
private class TEST_LPACHandler {

    private static final String LPAC_PERMISSION_TYPE_MIGRATION_ID = '20051';

    private static Account objAccount;
    private static Contact objContact;
    private static LPAC_Membership__c objLPACMembership;
    private static CT_PE__Account_Vehicle__c objInvestor;
    private static CT_PE__Fund_Vehicle__c objFund;
    private static LPAC_Investment__c objLPACInvestment;
    private static Interested_Parties__c objInterestedParties;

    @TestSetup
    static void setupData() {
        Id idRecType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('CKA').getRecordTypeId();
        objAccount = new Account(Name='Test Account', RecordTypeId=idRecType, CKA_ID__c='1');
        insert objAccount;
        CT_PE__Fund__c objFundProduct = new CT_PE__Fund__c(Name='Test Fund Product');
        insert objFundProduct;
        objInvestor = new CT_PE__Account_Vehicle__c(CT_PE__Account__c=objAccount.Id, IRIS_ID__c='1');
        insert objInvestor;
        objContact = new Contact(FirstName='Test', LastName='Contact 1', AccountId=objAccount.Id, Investor__c=objInvestor.Id, Contact_Id__c='1');
        insert objContact;
        objFund = new CT_PE__Fund_Vehicle__c(Name='Test Fund', PCMS_ID__c='1');
        insert objFund;
        CT_PE__Finaccount__c objInvestment = new CT_PE__Finaccount__c(CT_PE__Account__c=objAccount.Id, CT_PE__Account_Vehicle__c=objInvestor.Id, CT_PE__Fund_Vehicle__c=objFund.Id);
        insert objInvestment;
        CT_PE__Permission_Type__c objPermissionType = new CT_PE__Permission_Type__c(Name='LPAC', Migration_Id__c=LPAC_PERMISSION_TYPE_MIGRATION_ID);
        insert objPermissionType;
        objLPACMembership = new LPAC_Membership__c(Fund_Product__c=objFundProduct.Id, Contact__c=objContact.Id, Migration_Id__c='1');
        insert objLPACMembership;
        objLPACInvestment = new LPAC_Investment__c(Investment__c=objInvestment.Id, LPAC_Membership__c=objLPACMembership.Id);
        insert objLPACInvestment;
        objInterestedParties = new Interested_Parties__c(Contact__c=objContact.Id, LPAC_Membership__c=objLPACMembership.Id);
        insert objInterestedParties;
    }

    private static void getData() {
        objAccount = [SELECT Id, Name, CKA_ID__c FROM Account LIMIT 1];
        objContact = [SELECT Id, FirstName, LastName, AccountId, Investor__c FROM Contact LIMIT 1];
        objLPACMembership = [SELECT Id FROM LPAC_Membership__c LIMIT 1];
        objInvestor = [SELECT Id, Name, IRIS_Id__c, CT_PE__Account__c FROM CT_PE__Account_Vehicle__c LIMIT 1];
        objFund = [SELECT Id, Name, PCMS_ID__c FROM CT_PE__Fund_Vehicle__c LIMIT 1];
        objLPACInvestment = [SELECT Id, LPAC_Membership__c, Investment__c FROM LPAC_Investment__c LIMIT 1];
        objInterestedParties = [SELECT Id, Contact__c, LPAC_Membership__c FROM Interested_Parties__c LIMIT 1];
    }

    @IsTest
    static void testLPACMembershipChange() {
        getData();
        Contact objContact2 = objContact.clone();
        objContact2.LastName = 'Contact 2';
        insert objContact2;
        Test.startTest();
        objLPACMembership.Contact__c = objContact2.Id;
        update objLPACMembership;
        List<CT_PE__Permission__c> lstPermission = [
                SELECT Id
                FROM CT_PE__Permission__c
                WHERE CT_PE__Contact__c=:objContact2.Id
                AND CT_PE__Permission_Type__r.Migration_Id__c=:LPAC_PERMISSION_TYPE_MIGRATION_ID
        ];
        System.assert(!lstPermission.isEmpty());
        delete objLPACMembership;
        lstPermission = [
                SELECT Id
                FROM CT_PE__Permission__c
                WHERE CT_PE__Contact__c=:objContact2.Id
                AND CT_PE__Permission_Type__r.Migration_Id__c=:LPAC_PERMISSION_TYPE_MIGRATION_ID
        ];
        System.assert(lstPermission.isEmpty());
        Test.stopTest();
    }

    @IsTest
    static void testLPACInvestmentChange() {
        getData();
        CT_PE__Fund_Vehicle__c objFund2 = objFund.clone();
        objFund2.PCMS_ID__c = '2';
        insert objFund2;
        CT_PE__Finaccount__c objInvestment = new CT_PE__Finaccount__c(CT_PE__Account__c=objAccount.Id, CT_PE__Account_Vehicle__c=objInvestor.Id, CT_PE__Fund_Vehicle__c=objFund2.Id);
        insert objInvestment;
        Test.startTest();
        LPAC_Investment__c objLPACInvestment2 = objLPACInvestment.clone();
        objLPACInvestment2.Investment__c = objInvestment.Id;
        insert objLPACInvestment2;
        // Trigger update code coverage
        update objLPACInvestment2;
        List<CT_PE__Permission__c> lstPermission = [
                SELECT Id
                FROM CT_PE__Permission__c
                WHERE CT_PE_Fund_Vehicle__c=:objFund2.Id
                AND CT_PE__Permission_Type__r.Migration_Id__c=:LPAC_PERMISSION_TYPE_MIGRATION_ID
        ];
        System.assert(!lstPermission.isEmpty());
        delete objLPACInvestment;
        lstPermission = [
                SELECT Id
                FROM CT_PE__Permission__c
                WHERE CT_PE_Fund_Vehicle__c=:objFund.Id
                AND CT_PE__Permission_Type__r.Migration_Id__c=:LPAC_PERMISSION_TYPE_MIGRATION_ID
        ];
        System.assert(lstPermission.isEmpty());
        Test.stopTest();
    }

    @IsTest
    static void testInterestedPartiesChange() {
        getData();
        Contact objContact2 = objContact.clone();
        objContact2.LastName = 'Contact 2';
        objContact2.Contact_Id__c = '2';
        insert objContact2;
        Test.startTest();
        Interested_Parties__c objInterestedParties2 = objInterestedParties.clone();
        objInterestedParties2.Contact__c = objContact2.Id;
        insert objInterestedParties2;
        // Trigger update code coverage
        update objInterestedParties2;
        List<CT_PE__Permission__c> lstPermission = [
                SELECT Id
                FROM CT_PE__Permission__c
                WHERE CT_PE__Contact__c=:objContact2.Id
                AND CT_PE__Permission_Type__r.Migration_Id__c=:LPAC_PERMISSION_TYPE_MIGRATION_ID
        ];
        System.assert(!lstPermission.isEmpty());

        // TEST DELETE
        // Need to update contact on membership before delete to avoid keeping permission based on Membership
        objLPACMembership.Contact__c = objContact2.Id;
        update objLPACMembership;
        lstPermission = [
                SELECT Id
                FROM CT_PE__Permission__c
                WHERE CT_PE__Contact__c=:objContact.Id
                AND CT_PE__Permission_Type__r.Migration_Id__c=:LPAC_PERMISSION_TYPE_MIGRATION_ID
        ];
        System.assert(!lstPermission.isEmpty());
        delete objInterestedParties;
        lstPermission = [
                SELECT Id
                FROM CT_PE__Permission__c
                WHERE CT_PE__Contact__c=:objContact.Id
                AND CT_PE__Permission_Type__r.Migration_Id__c=:LPAC_PERMISSION_TYPE_MIGRATION_ID
        ];
        System.assert(lstPermission.isEmpty());
        Test.stopTest();
    }
    
    
    
    //RIO CHANGES (FECS-8412) : This method populates the Interested_Parties field on Contact when Related Interested_Parties are inserted or deleted.
    @isTest
    static void testPopulateInterestedPartyOnContact() {
        getData();
        Test.startTest();
        List<Interested_Parties__c> intPartiesToInsert = new List<Interested_Parties__c>();
        Interested_Parties__c objInterestedParties = objInterestedParties.clone();
        objInterestedParties.Contact__c = objContact.Id;
        objInterestedParties.LPAC_Membership__c = objLPACMembership.Id;
        intPartiesToInsert.add(objInterestedParties);
        
        Interested_Parties__c objInterestedParties2 = objInterestedParties.clone();
        objInterestedParties2.Contact__c = objContact.Id;
        objInterestedParties2.LPAC_Membership__c = objLPACMembership.Id;
        intPartiesToInsert.add(objInterestedParties2);
        
        Insert intPartiesToInsert;
        
        Delete intPartiesToInsert[0];
        
        Test.stopTest();
    }
}