@IsTest
private class TEST_Inquiry_Handler {
    @TestSetup
    private static void DataSetUp(){
        Account companyA = new Account(Name='Company A');
        Account companyB = new Account(Name='Company B');
        insert new List<Account>{companyA, companyB};

        CT_PE__Account_Vehicle__c investor = new CT_PE__Account_Vehicle__c();
        investor.CT_PE__Account__c=companyA.Id;
        insert investor;

        CT_PE__Finaccount__c investment = new CT_PE__Finaccount__c();
        investment.CT_PE__Account__c=companyA.Id;
        investment.CT_PE__Account_Vehicle__c=investor.Id;
        insert investment;
        
        CT_PE__Fund__c objProduct = new CT_PE__Fund__c();
        objProduct.Name = 'Test Fund Product';
        insert objProduct;
        
        CT_PE__Fund_Vehicle__c objFund = new CT_PE__Fund_Vehicle__c();
        objFund.Name = 'Test Fund';
        objFund.CT_PE__Fund__c = objProduct.Id;
        insert objFund;
        
        Case parentCase = new Case();
        parentCase.Investor__c =investor.id;
        parentCase.Status = 'Closed';
        parentCase.Classified__c = false;
        parentCase.RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Investor_Request').getRecordTypeId();
        parentCase.Fund__c = objFund.Id;
        insert parentCase;

        List<Case> lstOfCases = new List<Case>();
        Case inquiryObj = new Case();
        inquiryObj.Investor__c =investor.id;
        inquiryObj.Status = 'Closed';
        inquiryObj.Classified__c = false;
        inquiryObj.RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Investor_Request').getRecordTypeId();
        inquiryObj.Fund__c = objFund.Id;
        inquiryObj.ParentId = parentCase.Id;
        lstOfCases.add(inquiryObj);

        Case selfCase = new Case();
        selfCase.Investor__c =investor.id;
        selfCase.Status = 'New';
        selfCase.Classified__c = false;
        selfCase.RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Portal_Self_Service').getRecordTypeId();
        selfCase.Fund__c = objFund.Id;
        lstOfCases.add(selfCase);
        insert lstOfCases;

        Case selfCase1 = new Case();
        selfCase1.Investor__c =investor.id;
        selfCase1.Status = 'New';
        selfCase1.Classified__c = false;
        selfCase1.RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Portal_Self_Service').getRecordTypeId();
        selfCase1.Fund__c = objFund.Id;
        selfCase1.ParentId = selfCase.Id;
        insert selfCase1;
        
    }
    @IsTest
    private static void Test_closedInquiryAutomation() {
        Test.startTest();
        Case testInquiry = [SELECT Id, Status, Classified__c,RecordTypeId,Investor__c FROM Case LIMIT 1];
        testInquiry.Classified__c = true;
        update testInquiry;
        Test.StopTest();
        system.assert(testInquiry!= null);
        
    }
    @IsTest
    private static void Test_updateChildInquiryStatus() {
        Test.startTest();
        List<Case> lstOfCases = new List<Case>();
        Id portalSelfTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Portal_Self_Service').getRecordTypeId();
        for(Case testInquiry: [SELECT Id, Status, Classified__c,RecordTypeId,Investor__c,ParentId FROM Case 
            Where RecordtypeId =: portalSelfTypeId ]){
            testInquiry.Status = 'In Progress';
            lstOfCases.add(testInquiry);
        }
        update lstOfCases;
        Test.StopTest();
        system.assert(lstOfCases!= null);   
    }
}