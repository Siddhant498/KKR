@IsTest
private class TEST_GlobalInteraction {
    @IsTest
    static void testGlobalInteraction() {
        CT_UI__SmartWidget__c smartWidget = new CT_UI__SmartWidget__c(Name = 'Interaction_AC_Companies');
        smartWidget.CT_UI__Label__c = 'Companies';
        smartWidget.CT_UI__Type__c = 'AutoCompleteText';
        smartWidget.CT_UI__Object__c = 'CT_PE__Activity__c';
        smartWidget.CT_UI__AutoComplete_Search_Object__c = 'Account';
        smartWidget.CT_UI__AutoComplete_Search_Fields__c = 'Name,Website';
        insert smartWidget;
        Account objAccount = new Account(Name = 'Test Account');
        Account objCKAAccount = new Account(
            Name = 'Test CKA Account',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('CKA').getRecordTypeId()
        );
        insert new List<Account>{ objAccount, objCKAAccount };
        Id idRTEmployee = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Internal_Contact').getRecordTypeId();
        Id idRTContact = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('External_Contact').getRecordTypeId();
        Contact objEmployee = new Contact(
            RecordTypeId = idRTEmployee,
            FirstName = 'Test',
            LastName = 'Employee',
            Email = 'emp1@invalid.invalid',
            AccountId = objCKAAccount.Id
        );
        Contact objEmployee2 = new Contact(
            RecordTypeId = idRTEmployee,
            FirstName = 'Test',
            LastName = 'Employee2',
            Email = 'emp2@invalid.invalid',
            AccountId = objCKAAccount.Id
        );
        Contact objContact = new Contact(
            RecordTypeId = idRTContact,
            FirstName = 'Test',
            LastName = 'Contact',
            Email = 'tc1@invalid.invalid',
            AccountId = objAccount.Id
        );
        Contact objContact2 = new Contact(
            RecordTypeId = idRTContact,
            FirstName = 'Test',
            LastName = 'Contact2',
            Email = 'tc2@invalid.invalid',
            AccountId = objAccount.Id
        );
        insert new List<Contact>{ objEmployee, objEmployee2, objContact, objContact2 };
        CT_PE__Fund__c objFund = new CT_PE__Fund__c(Name = 'Test Fund');
        insert objFund;
        Test.startTest();
        Map<String, Object> result = GlobalInteraction.initialize();
        System.assert(!result.isEmpty(), 'Result map is empty.');
        List<LookupSearchResult> searchResults = GlobalInteraction.lookupSearch(smartWidget.Name, 'Test', new List<String>());
        System.assert(!searchResults.isEmpty(), 'No search results.');

        CT_PE__Activity__c interaction = new CT_PE__Activity__c(Name = 'Test Interaction');
        CT_PE__Activity_Link__c objEmployeeLink = new CT_PE__Activity_Link__c(CT_PE__Employee__c = objEmployee.Id);
        CT_PE__Activity_Link__c objContactLink = new CT_PE__Activity_Link__c(CT_PE__Contact__c = objContact.Id);
        GlobalInteraction.insertInteraction(
            interaction,
            new List<CT_PE__Activity_Link__c>{ objEmployeeLink, objContactLink }
        );
        Test.stopTest();

        Assert.isNotNull(interaction.Id, 'Interaction not created.');
    }

    @IsTest
    static void testEnhancedCatching() {
        Test.startTest();
            Boolean catching = GlobalInteraction.useEnhancedCatching();
        Test.stopTest();

        Assert.isNotNull(catching, 'Metadata value returned');
    }

    @IsTest
    static void testErrorWrapper() {
        CT_PE__Activity__c interaction = new CT_PE__Activity__c(Name = 'Test Interaction');
        insert interaction;
        GlobalInteraction.ErrorWrapper ew = new GlobalInteraction.ErrorWrapper();
        ew.errorMessage = 'error message';
        ew.errorCode = '1234';
        ew.allContextRecordsJSON = JSON.serialize([SELECT Id FROM Contact WHERE Name != NULL LIMIT 5]);
        ew.actionType = 'Insert';
        ew.activityId = interaction.Id;
        List<GlobalInteraction.ErrorWrapper> ewList = new List<GlobalInteraction.ErrorWrapper>{ew};

        Test.startTest();
            Boolean errorData = GlobalInteraction.storeErrorData(JSON.serialize(ewList));
        Test.stopTest();

        Assert.isNotNull(errorData, 'Boolean returned');
    }
}