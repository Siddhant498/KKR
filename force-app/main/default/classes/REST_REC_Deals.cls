@RestResource(urlMapping='/REC_Deals/*')
global with sharing class REST_REC_Deals {
    @HttpGet
    global static List<CT_PE__Project__c> getDeals(){
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        String statusNames = req.params.get('statusNames');
        String RECType = req.params.get('RECType');
        //map record type parameter to record type name
        List<String> recordTypes = RECType.split(',');
        for (integer r = 0;r<recordTypes.size();r++){
            if(recordTypes[r] == 'Loan'){
                recordTypes[r] = 'Real Estate Credit - Direct Lending';
            }
            else if(recordTypes[r] == 'Shadow'){
                recordTypes[r] = 'Real Estate Credit - Shadow';
            }
            else if(recordTypes[r] == 'Security'){
                recordTypes[r] = 'Real Estate Credit - Securities';
            }
        }
        //map status parameter to picklist value
        List<String> statuses = statusNames.split(',');
        for (integer i = 0; i<statuses.size();i++){
            if(statuses[i] == 'Circled'){
                statuses[i] = '1. Circled / Due Diligence';
            }
            else if(statuses[i] == 'Quoted+TermSheet'){
                statuses[i] = '2. Quoted / Term Sheet';
            }
            else if(statuses[i] == 'Active'){
                statuses[i] = '3. Active / Underwriting';
            }
            else if(statuses[i] == 'Preview'){
                statuses[i] = '4. Preview';
            }
            else if(statuses[i] == 'Shadow'){
                statuses[i] = '5. Shadow';
            }
            else if(statuses[i] == 'Dead'){
                statuses[i] = '6. Dead / Passed / Not Active';
            }
            else if(statuses[i] == 'Portfolio'){
                statuses[i] = '7. Portfolio';
            }
            else if(statuses[i] == 'Ex-Portfolio'){
                statuses[i] = '8. Ex-Portfolio';
            }
        }
        List<CT_PE__Project__c> result = new list<CT_PE__Project__c>();
        result = [SELECT Name, RecordType.Name, REC_Status__c, IT_REC__c, BP_REC__c, CD_REC__c, Allocation_Account_1__c,Allocation_Account_2__c,Allocation_Account_3__c,Allocation_Percentage_1__c,Allocation_Percentage_2__c,Allocation_Percentage_3__c,Fully_Funded_Allocation_1__c,Fully_Funded_Allocation_2__c,Fully_Funded_Allocation_3__c,Initial_Allocation_1__c,Initial_Allocation_2__c,Initial_Allocation_3__c FROM CT_PE__Project__c WHERE REC_Status__c IN :statuses AND RecordType.Name IN :recordTypes];
        return result;
    }
}