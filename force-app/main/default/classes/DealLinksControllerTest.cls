@isTest
public class DealLinksControllerTest {
    static testMethod void validateDealLinksController(){
        Account testAccount = new Account(Name = 'test Account');
        Contact testContact = new Contact(
            RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Internal Contact').getRecordTypeId(),
            Current_Employee__c = true,
            AccountId = testAccount.Id,
            FirstName='TestFN',
            LastName='TestLN'
        );
        List<KKR_Office__c> officeList = new List<KKR_Office__c>();
        officeList.add(new KKR_Office__c(Name = 'Austin', Office_Region__c = 'Americas', Office_Code__c = '10'));
        officeList.add(new KKR_Office__c(Name = 'Tokyo', Office_Region__c = 'Asia', Office_Code__c = '20'));
        officeList.add(new KKR_Office__c(Name = 'London', Office_Region__c = 'EMEA', Office_Code__c = '30'));
        insert officeList;
        Id rtId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByName().get('Private Equity').getRecordTypeId();
        CT_PE__Project__c dealNew = new CT_PE__Project__c(
            Name = 'Test Deal 1', CT_PE__Status__c = 'Portfolio', BU__c = 'AMPE', HQ_Country__c = 'Malaysia', Re__c = 'Asia',
            CS__c = 'Include', CT_PE__Description__c = 'Test Description', LTM_Cash_Flow_Low__c = 100,
            TLo__c = 100, EqLo__c = 100, Klo__c = 100, CT_PE__TEV__c = 100,
            CT_PE__EBITDA__c = 100, CT_PE__Revenue__c = 100, Regenerate_Entitlements__c = true,
            RecordTypeId = rtId, CT_PE__Account__c = testAccount.Id, DC__c = testContact.Id,
            Industry_Team__c = 'Healthcare', Primary_Office__c = officeList[0].Id,
            CT_PE__Sector__c = 'Other'
        );
        insert dealNew;
        Deal_Aux__c dealauxnew = new Deal_Aux__c(Deal__c = dealNew.Id, 
                                              DealId__c = String.valueOf(dealNew.Id),
                                              Delta_Link_Flag__c = 4);
        insert dealauxnew;
        dealNew.CT_PE__Status__c = 'Portfolio';
        Test.startTest();
        //CT_PE__Project__c dealNew = [SELECT Id,DocumentsURL__c FROM CT_PE__Project__c WHERE Id = 'a0q290000014U9BAAU'];
    	
        //insert dealNew;
        //PageReference pageRef = new PageReference('https://kkr--full.lightning.force.com/lightning/r/CT_PE__Project__c/' + dealNew.Id + '/view') ;
        PageReference pageRef = new PageReference('/'+dealNew.Id);
        Test.setCurrentPage(pageRef);
        System.debug('Test Class 1 >>>>>>>>' + dealNew.Id);
        ApexPages.currentPage().getParameters().put('id', dealNew.Id);
        System.debug('Test Class 2 >>>>>>>>' + ApexPages.currentPage().getParameters().get('id'));
        DealLinksController dlc = new DealLinksController();
        DealLinksController dlc2 = dlc.getDealLinksController();
        String url = dlc2.docsURL;
        String ownershipUrl = dlc2.ownershipURL;
        String finsAndValsUrl = dlc2.finsAndValsURL;
        boolean renderLink = dlc2.isRenderOwnershipLink;
        //Delta Test
        System.assertEquals(true, dlc2.isRenderdeltaLink);
		//attempt 2
		dealauxnew.Delta_Link_Flag__c = 1;
        update dealauxnew;
        DealLinksController dlc3 = new DealLinksController();
        DealLinksController dlc4 = dlc3.getDealLinksController();
        System.assertEquals(false, dlc4.isRenderdeltaDealSize);
        //attempt 3
        dealauxnew.Delta_Link_Flag__c = 2;
        update dealauxnew;
        DealLinksController dlc5 = new DealLinksController();
        DealLinksController dlc6 = dlc5.getDealLinksController();
        System.assertEquals(false, dlc6.isRenderdeltaSources);
        //attempt 4 - delete deal aux
        delete dealauxnew;
        DealLinksController dlc7 = new DealLinksController();
        DealLinksController dlc8 = dlc7.getDealLinksController();
        System.assertEquals(false, dlc8.isRenderdeltaLink);
        //end delta test
        Test.stopTest();
        System.debug('Actual URL is: ' + url);
        System.debug('Expected URL is: ' + 'https://polarisext-dev.kkr.com:7443/companies/' + dealNew.Id + '/polaris?target=documents');
        System.assert(url.containsIgnoreCase('companies/' + dealNew.Id + '/polaris?target=documents'));
        
        System.debug('Actual Ownership URL is: ' + ownershipUrl);
        System.debug('Expected Ownership URL is: ' + 'https://polarisext-dev.kkr.com:7443/companies/' + dealNew.Id + '/polaris?target=ownership');
        System.assert(ownershipUrl.containsIgnoreCase('companies/' + dealNew.Id + '/polaris?target=ownership'));
        
        System.debug('Actual finsAndVals URL is: ' + finsAndValsUrl);
        System.debug('Expected finsAndVals URL is: ' + 'https://polarisext-dev.kkr.com:7443/companies/' + dealNew.Id + '/polaris?target=financial-filings');
        System.assert(finsAndValsUrl.containsIgnoreCase('companies/' + dealNew.Id + '/polaris?target=financial-filings'));

        System.debug('render link is: ' + renderLink);
        System.debug('Expected render link is: ' + 'true');
        System.assertEquals(BOOLEAN.valueOf('true'), renderLink);
    }
}