@isTest
public class TEST_CompletedMAToastController {
    static testmethod void validateMAToastController(){
        //create account, office, deal
        Id crtId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Company').getRecordTypeId();
        Account testAccount = new Account(Name = 'test Account', RecordTypeId = crtId);
        insert testAccount;
        KKR_Office__c office = new KKR_Office__c(Name = 'Austin', Office_Region__c = 'Americas', Office_Code__c = '10');
        insert office;
        Id rtId = Schema.SObjectType.CT_PE__Project__c.getRecordTypeInfosByDeveloperName().get('Infrastructure').getRecordTypeId();
        Date dateSigned = Date.valueOf(System.Label.MA_Fee_ReminderEmail_Initiation_Date);
        CT_PE__Project__c dealNew = new CT_PE__Project__c(
            Name = 'Test Deal 1', CT_PE__Status__c = 'Completed', BU__c = 'AMPE', HQ_Country__c = 'Malaysia', Re__c = 'Asia',
            CT_PE__Description__c = 'Test Description', LTM_Cash_Flow_Low__c = 100,
            TLo__c = 100, EqLo__c = 100, Klo__c = 100, CT_PE__TEV__c = 100,
            CT_PE__EBITDA__c = 100, CT_PE__Revenue__c = 100, Regenerate_Entitlements__c = true,
            RecordTypeId = rtId, CT_PE__Account__c = testAccount.Id,
            Industry_Team__c = 'Healthcare', Primary_Office__c = office.Id,
            CT_PE__Sector__c = 'Other', Date_Signed__c = dateSigned.addDays(-7)
        );
        insert dealNew;

        Test.startTest();
        //test completed with pre inititation date
        CompletedMAToastController.findMAFees(dealNew.Id);
        System.assertEquals(1, CompletedMAToastController.findMAFees(dealNew.Id));
        dealNew.Date_Signed__c = dateSigned.addDays(14);
        update dealNew;
        System.assertEquals(0, CompletedMAToastController.findMAFees(dealNew.Id));
        //test completed with ma fee
        M_A_Fee__c maFee = new M_A_Fee__c(Deal__c = dealNew.id);
        insert maFee;
        CompletedMAToastController.findMAFees(dealNew.Id);
        System.assertEquals(1, CompletedMAToastController.findMAFees(dealNew.Id));
        //test portfolio with ma fee
        dealNew.CT_PE__Status__c = 'Portfolio';
        dealNew.Date_Closed__c = dateSigned.addDays(-7);
        update dealNew;
        System.assertEquals(1, CompletedMAToastController.findMAFees(dealNew.Id));
        //test ex-portfolio with pre initiation date
        dealNew.CT_PE__Status__c = 'Ex-Portfolio';
        dealNew.Date_of_Divestiture__c = dateSigned.addDays(-7);
        update dealNew;
        System.assertEquals(1, CompletedMAToastController.findMAFees(dealNew.Id));
        dealNew.Date_of_Divestiture__c = dateSigned.addDays(14);
        update dealNew;
        System.assertEquals(0, CompletedMAToastController.findMAFees(dealNew.Id));
        M_A_Fee__c exmaFee = new M_A_Fee__c(Deal__c = dealNew.id);
        insert exmaFee;
        System.assertEquals(1, CompletedMAToastController.findMAFees(dealNew.Id));
        delete exmaFee;
        delete maFee;
        System.assertEquals(0, CompletedMAToastController.findMAFees(dealNew.Id));
        CompletedMAToastController.noMAFeesPaid(dealNew.Id);
        System.assertEquals(true, CompletedMAToastController.noMAFeesPaid(dealNew.Id));
        Test.stopTest();
    }
}