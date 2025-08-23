@IsTest
private class SalesHandlerTest {
    @IsTest
    private static void testUpsertContactAttr() {
         KCS_Setting__c setting = new KCS_Setting__c();
		setting.Name = 'sales_trigger';
		setting.Enable__c = true;
		insert setting;
        // Create test data
        List<Sales__c> salesList = new List<Sales__c>();
        Account acc = new Account(Name='Test Account');
        insert acc;
        Contact con = new Contact(FirstName='Test', LastName='Contact', AccountId=acc.Id);
        insert con;
        KCS_Fund_Product__c prod = new KCS_Fund_Product__c(Name = 'Test Prod');
        prod.Name = 'Test Prod';

        //prod.KCS_Cross_Sell_Category__c = 'America PE';
        //prod.KCS_RRR__c = 11;

        //prod.KCS_Fees__c = 1;
        //prod.KCS_Carry__c = 1;
        insert prod;
        Sales__c sal = new Sales__c(Company_CKA__c = acc.id, KCS_Product__c = prod.Id, Flow_Type__c = 'Sale');
        salesList.add(sal);
        insert salesList;
        
        Attribute_Group__c attributeGroupParent = new Attribute_Group__c(Name = 'KKR Annual Meeting LP Invitees'); // KS1-4344 : Replace KKR Meeting Correspondence to KKR Annual Meeting LP Invitees
        
        insert attributeGroupParent;

        Attribute_Group__c attributeGroup = new Attribute_Group__c(Name = 'test group',Parent__c=attributeGroupParent.Id);
        insert attributeGroup;
        
        Contact_Attribute_Type__c contactAttrProsp = new Contact_Attribute_Type__c(
                Name = 'Test Prosp',
                Source__c = 'CPG',
                Attribute_Id__c = 12345,
                Attribute_Group__c = attributeGroup.Id
        );
        insert contactAttrProsp;
        
        
        Contact_Attribute_Type__c contactAttributeType = new Contact_Attribute_Type__c(
                Name = 'Test Type',
                Source__c = 'CPG',
                Usage__c = 'Fund - Investor',
                Attribute_Id__c = 1234,
                KCS_Prospect__c = contactAttrProsp.Id,
                Attribute_Group__c = attributeGroup.Id
        );
        insert contactAttributeType;
        
        Fund_Attribute__c fundAttr = new Fund_Attribute__c();
        fundAttr.Active__c = true;
        fundAttr.Contact_Attribute_Type__c = contactAttributeType.Id;
        fundAttr.KCS_Product__c = prod.Id;
        insert fundAttr;
        
        Contact_Attribute__c contactAttribute = new Contact_Attribute__c(
                CompositeKey__c = 'test',
                Contact__c = con.id,
                Active__c = true,
                Contact_Attribute_Type__c = contactAttrProsp.Id
        );
        insert contactAttribute;
        
        
        

        // Call the method to test
        Test.startTest();
        SalesHandler.upsertContactAttr(salesList);
        Test.stopTest();
        Boolean ProsCaActive = [select Active__c from Contact_Attribute__c where Id =: contactAttribute.Id].Active__c;
        List<Contact_Attribute__c> newCA = [select Id from Contact_Attribute__c where Contact__c =: con.id AND Contact_Attribute_Type__c =:contactAttributeType.Id ];
        System.assertEquals(false, ProsCaActive);
        System.assertEquals(newCA.Size(), 1);

    }
    private static testMethod void Test_Sales_Trigger() {
         KCS_Setting__c setting = new KCS_Setting__c();
		setting.Name = 'sales_trigger';
		setting.Enable__c = true;
		insert setting;
        Sales__c sale = new Sales__c();
        insert sale;
        update sale;
        delete sale;
    }
}