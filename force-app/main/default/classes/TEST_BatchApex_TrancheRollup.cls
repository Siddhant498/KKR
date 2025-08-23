@IsTest(SeeAllData=false)
public class TEST_BatchApex_TrancheRollup {
    private static CT_PE__Project__c objDeal;
    private static List<Tranche__c> trancheList;



  	@TestSetup
    static void setupData() {
        RecordType RECRecordType = [SELECT Id FROM RecordType WHERE SobjectType = 'CT_PE__Project__c'  and Name = 'Real Estate Credit - Securities'][0];
        Account objAccount = new Account(Name = 'Test Account');
        insert objAccount;
        objDeal = new CT_PE__Project__c(
            CT_PE__Account__c = objAccount.Id,
            REC_Status__c = '1. Circled / Due Diligence',
            RecordTypeId = RECRecordType.Id,
            Re__c = 'Global',
            IT_REC__c = 'Stabilized Senior Loan - Core Plus',
            CD_REC__c = Date.newInstance(2024, 12, 9),
            Name = 'Test Project'
        );
        insert objDeal;
        trancheList = new List<Tranche__c>();
        for (Integer i = 1; i <= 3; i++) {
            Tranche__c tranche = new Tranche__c(
                Deal__c = objDeal.Id,
                Investment_Type_Tranche__c = 'Conduit',
                Tranche_Class__c = 'A',  
                Tranche_Status__c = '1. Circled / Due Diligence',
                Total_Deal_Size_MM__c = 20.0 * i,  
                Allocation_Account_1__c = 'RECOP',
                Fixed_Floating__c = 'Floating',
                Allocation_Percentage_1__c = 15 * i,  
                Rating_Agency_1__c = 'DBRS',
                Rating_Scale_1__c = 'AAA'  
            );
            trancheList.add(tranche);
        }
        insert trancheList;
        CT_PE__System_Batch_Job__c systemBatchJob = new CT_PE__System_Batch_Job__c(
            CT_PE__Active__c = true,
            Name = 'Aggregate - Deal - Tranche FF Amt',
            CT_PE__Apex_Class__c = 'BatchApex_TrancheRollup'
        );
        System.debug('Batch is ' + systemBatchJob);
        insert systemBatchJob;
    }
    @IsTest
    static void testBatchApexTrancheRollup() {
		
        
        objDeal = [SELECT Id FROM CT_PE__Project__c LIMIT 1];
		System.debug('Deal Id is ' + objDeal.Id);
        
        Test.startTest();
        Database.executeBatch(new BatchApex_TrancheRollup());
        Test.stopTest();
		
        
        CT_PE__Project__c updatedDeal = [SELECT Id, KKR_Total_Deal_Size__c FROM CT_PE__Project__c LIMIT 1];
        System.debug('Deal Size is ' + updatedDeal.KKR_Total_Deal_Size__c);
        System.assertEquals(120.0, updatedDeal.KKR_Total_Deal_Size__c, 'KKR_Total_Deal_Size__c should be the sum of Total_Deal_Size_MM__c in related Tranche__c records');
    }


}