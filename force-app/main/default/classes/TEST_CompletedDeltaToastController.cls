@isTest
public class TEST_CompletedDeltaToastController {
    static testMethod void validateDeltaToastController(){
        //create account, office, deal
        Id crtId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Company').getRecordTypeId();
        Account testAccount = new Account(Name = 'test Account', RecordTypeId = crtId);
        insert testAccount;
        KKR_Office__c office = new KKR_Office__c(Name = 'Austin', Office_Region__c = 'Americas', Office_Code__c = '10');
        insert office;
        Id rtId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByDeveloperName().get('Infrastructure').getRecordTypeId();
        CT_PE__Project__c dealNew = new CT_PE__Project__c(
            Name = 'Test Deal 1', CT_PE__Status__c = 'Active Evaluation', BU__c = 'AMPE', HQ_Country__c = 'Malaysia', Re__c = 'Asia',
            CT_PE__Description__c = 'Test Description', LTM_Cash_Flow_Low__c = 100,
            TLo__c = 100, EqLo__c = 100, Klo__c = 100, CT_PE__TEV__c = 100,
            CT_PE__EBITDA__c = 100, CT_PE__Revenue__c = 100, Regenerate_Entitlements__c = true,
            RecordTypeId = rtId, CT_PE__Account__c = testAccount.Id,
            Industry_Team__c = 'Healthcare', Primary_Office__c = office.Id,
            CT_PE__Sector__c = 'Other'
        );
        insert dealNew;
        Deal_Aux__c dealauxnew = new Deal_Aux__c(Deal__c = dealNew.Id, DealId__c = String.valueOf(dealNew.Id),
                                                Delta_Link_Flag__c = 2);
        insert dealauxnew;
        //test
        Test.startTest();
        System.debug('Time is now == > '+ DateTime.now());
        dealNew.CT_PE__Status__c = 'Completed';
        update dealNew;
        System.debug('Date Signed == > '+ dealNew.Delta_Deal_Signed_Date__c);
        System.debug('Current Time == > ' + DateTime.now());
        CompletedDeltaToastController.findDateSigned(dealNew.Id);
        CompletedDeltaToastController.findDeltaFlag(dealNew.Id);
        System.assertEquals(2, CompletedDeltaToastController.findDateSigned(dealNew.Id));
        System.assertEquals(2, CompletedDeltaToastController.findDeltaFlag(dealNew.Id));
        dealauxnew.Delta_Link_Flag__c = 1;
        update dealauxnew;
        System.assertEquals(1, CompletedDeltaToastController.findDateSigned(dealNew.Id));
        System.assertEquals(1, CompletedDeltaToastController.findDeltaFlag(dealNew.Id));
        Test.stopTest();
        //wait 11 seconds
        Long startTime = DateTime.now().getTime();
        Long finalTime = DateTime.now().getTime();
        Long millisecondsToWait = 11000;
        while (finalTime - startTime < millisecondsToWait) {
            finalTime = DateTime.now().getTime();
        }
        dealauxnew.Delta_Link_Flag__c = 4;
        update dealauxnew;
        System.assertEquals(0, CompletedDeltaToastController.findDateSigned(dealNew.Id));
        System.assertEquals(0, CompletedDeltaToastController.findDeltaFlag(dealNew.Id));
        //delete dealauxnew;
        //dealNew.Delta_Deal_Signed_Date__c = null;
        //update dealNew;
        //System.assertEquals(0, CompletedDeltaToastController.findDeltaFlag(dealNew.Id));
		//System.assertEquals(0, CompletedDeltaToastController.findDateSigned(dealNew.Id));
    }
}