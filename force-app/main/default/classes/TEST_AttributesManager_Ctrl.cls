@IsTest(SeeAllData = false)
private class TEST_AttributesManager_Ctrl {
    @IsTest
    private static void TEST_getAttributes_Contact() {

        Account acc = new Account(Name='Test Account');
        insert acc;
        Account acc2 = new Account(Name='ttttttttTest Account 2');
        insert acc2;
        Contact con = new Contact(FirstName='Test', LastName='Contact', AccountId=acc.Id);
        insert con;

        CT_PE__Relationship__c rel = new CT_PE__Relationship__c(
                CT_PE__Account__c = acc.Id,
                CT_PE__Related_Account__c = acc2.Id
        );

        Map<String, String> params = new Map<String, String>();
        params.put('recordId', con.Id);
        System.debug(AttributesManager_Ctrl.getAttributes_Contact(params));
    }

    @IsTest
    private static void TEST_getAttributeGroups() {
        Attribute_Group__c attributeGroupParent = new Attribute_Group__c();
        insert attributeGroupParent;

        Attribute_Group__c attributeGroup = new Attribute_Group__c(Parent__c=attributeGroupParent.Id);
        insert attributeGroup;

        Set<Id> setAttributeGroupIds = new Set<Id>{attributeGroup.Id};

        Map<String, String> params = new Map<String, String>();
        params.put('recordIdsJSON', JSON.serialize(setAttributeGroupIds));
        System.debug(AttributesManager_Ctrl.getAttributeGroups(params));
    }

    @IsTest
    private static void TEST_saveContactAttributes() {
        Attribute_Group__c attributeGroup = new Attribute_Group__c(
                Name = 'Test Group'
        );
        Attribute_Group__c attributeGroup1 = new Attribute_Group__c(
                Name = 'Test Group1'
        );
        insert new List<Attribute_Group__c>{attributeGroup, attributeGroup1};
        Contact_Attribute_Type__c contactAttributeType = new Contact_Attribute_Type__c(
                Name = 'Test Type',
                Source__c = 'CPG',
                Attribute_Group__c = attributeGroup.Id
        );
        Contact_Attribute_Type__c contactAttributeType1 = new Contact_Attribute_Type__c(
                Name = 'Test Type1',
                Source__c = 'CPG',
                Attribute_Group__c = attributeGroup1.Id
        );
        insert new List<Contact_Attribute_Type__c>{contactAttributeType, contactAttributeType1};
        Contact_Attribute__c contactAttribute = new Contact_Attribute__c(
                CompositeKey__c = 'test',
                Contact_Attribute_Type__c = contactAttributeType.Id
        );
        Contact_Attribute__c contactAttribute1 = new Contact_Attribute__c(
                CompositeKey__c = 'test1',
                Contact_Attribute_Type__c = contactAttributeType1.Id
        );
        insert new List<Contact_Attribute__c>{contactAttribute, contactAttribute1};

        List<Contact_Attribute__c> lstContactAttributes = new List<Contact_Attribute__c>{contactAttribute};
        List<Contact_Attribute__c> lstContactAttributes1 = new List<Contact_Attribute__c>{contactAttribute1};


        Map<String, String> params = new Map<String, String>();
        params.put('caList1JSON', JSON.serialize(lstContactAttributes));
        params.put('caList2JSON', JSON.serialize(lstContactAttributes1));

        Test.startTest();
        AttributesManager_Ctrl.saveContactAttributes(params);
        Test.stopTest();
    }
    
    @IsTest
    private static void TEST_saveContactAttributesKCS() {
         Account acc = new Account(Name='Test Account');
        insert acc;
        Contact con = new Contact(FirstName='Test', LastName='Contact', AccountId=acc.Id);
        insert con;
        
        Attribute_Group__c attributeGroup = new Attribute_Group__c(
                Name = 'KKR Annual Meeting LP Invitees'
        ); // KS1-4344 : Replace KKR Meeting Correspondence to KKR Annual Meeting LP Invitees
        Insert attributeGroup;
        Attribute_Group__c attributeGroup1 = new Attribute_Group__c(
                Parent__c = attributeGroup.Id,
                Name = 'Test Group1'
        );
        Insert attributeGroup1;
        //insert new List<Attribute_Group__c>{attributeGroup, attributeGroup1};
        Contact_Attribute_Type__c contactAttributeType = new Contact_Attribute_Type__c(
                Name = 'Test Type',
                Source__c = 'CPG',
                Attribute_Group__c = attributeGroup.Id,
            Usage__c = 'Fund - Prospect'
        );
        Contact_Attribute_Type__c contactAttributeType1 = new Contact_Attribute_Type__c(
                Name = 'Test Type1',
                Source__c = 'CPG',
                Attribute_Group__c = attributeGroup1.Id
        );
        
        
        insert new List<Contact_Attribute_Type__c>{contactAttributeType, contactAttributeType1};
            
        Company_Attribute__c comAtt = new Company_Attribute__c();
        comAtt.Contact_Attribute_Type__c = contactAttributeType.Id;
        comAtt.Company__c = acc.Id;
        comAtt.Active__c = true;
        Insert comAtt;
        Contact_Attribute__c contactAttribute = new Contact_Attribute__c(
                CompositeKey__c = 'test',
                Contact_Attribute_Type__c = contactAttributeType.Id,
            	Contact__c = con.Id
        );
        Contact_Attribute__c contactAttribute1 = new Contact_Attribute__c(
                CompositeKey__c = 'test1',
                Contact_Attribute_Type__c = contactAttributeType1.Id,
            	Contact__c = con.Id
        );
        insert new List<Contact_Attribute__c>{contactAttribute, contactAttribute1};

        List<Contact_Attribute__c> lstContactAttributes = new List<Contact_Attribute__c>{contactAttribute};
        List<Contact_Attribute__c> lstContactAttributes1 = new List<Contact_Attribute__c>{contactAttribute1};

		
        Map<String, String> params = new Map<String, String>();
        params.put('recordId', con.Id);
        /*params.put('caList1JSON', JSON.serialize(lstContactAttributes));
        params.put('caList2JSON', JSON.serialize(lstContactAttributes1));*/

        Test.startTest();
        AttributesManager_Ctrl.getAttributes_Contact(params);
        Test.stopTest();
    }

    @IsTest
    private static void TEST_saveNewUserDefinedAttribute() {
        Attribute_Group__c attGroup = new Attribute_Group__c(
                Name = 'Test Group'
        );
        insert attGroup;
        Contact_Attribute_Type__c contactAttributeType = new Contact_Attribute_Type__c(
                Name = 'Test Type',
                Source__c = 'CPG',
                Attribute_Group__c = attGroup.Id
        );
        insert contactAttributeType;
        Contact_Attribute__c contactAttribute = new Contact_Attribute__c(
                CompositeKey__c='test',
                Contact_Attribute_Type__c = contactAttributeType.Id
        );
        insert contactAttribute;

        List<Contact_Attribute__c> lstContactAttributes = new List<Contact_Attribute__c>();
        lstContactAttributes.add(contactAttribute);


        Map<String, String> params = new Map<String, String>();

        params.put('attrName', 'test');
        params.put('attrDescription', 'test');
        params.put('attrGroupId', attGroup.Id);

        Map<String, String> returnMap = AttributesManager_Ctrl.saveNewUserDefinedAttribute(params);
        Contact_Attribute_Type__c newRecord = (Contact_Attribute_Type__c)JSON.deserialize(returnMap.get('recordJSON'),Contact_Attribute_Type__c.class);
        System.debug(AttributesManager_Ctrl.updateUserDefinedAttribute(newRecord.Id, true));
    }

}