public with sharing class CompletedDeltaToastController {
    @AuraEnabled
    public static Integer findDateSigned(Id get_accountid){
        boolean visbilityresult = false;
        boolean comparisonresult = false;
        Integer deltaFlag = 0;
        try {
            Deal_Aux__c dealaux = [SELECT Delta_Link_Flag__c FROM Deal_Aux__c WHERE Deal__c = :get_accountid LIMIT 1];
            deltaFlag = Integer.valueOf(dealaux.Delta_Link_Flag__c);
            System.debug('Delta Link Flag ==='+ dealaux.Delta_Link_Flag__c);
            if (dealaux.Delta_Link_Flag__c < 4 && dealaux.Delta_Link_Flag__c > 0){
                visbilityresult = true;
            }
        } catch(System.QueryException e){
            System.debug('No flag found!');
        }
        System.debug('Visibility is ==='+visbilityresult);
        DateTime currentdate = system.now();
        CT_PE__Project__c deal = [SELECT Delta_Deal_Signed_Date__c FROM CT_PE__Project__c WHERE Id = :get_accountid LIMIT 1];
        DateTime dateSigned = deal.Delta_Deal_Signed_Date__c;
        DateTime withadditionalSigned = dateSigned.addSeconds(10);
        comparisonresult = currentdate <= withadditionalSigned;
        System.debug('Current Date is ===' + currentdate);
        System.debug('Date Signed is ==='+ withadditionalSigned);
        if (dateSigned == null || visbilityresult == false || comparisonresult == false){
            return 0;
        }
        if (deltaFlag == 1 && comparisonresult == true){
            return 1;
        }
        if ((deltaFlag == 2 || deltaFlag == 3) && comparisonresult == true){
            return 2;
        } else {
            return 0;
        }
    }
    @AuraEnabled
    public static Integer findDeltaFlag(Id get_dealid){
        Integer deltaFlag = 0;
        boolean visbilityresult = false;
        try{
            Deal_Aux__c dealaux = [SELECT Delta_Link_Flag__c FROM Deal_Aux__c WHERE Deal__c = :get_dealid LIMIT 1];
            deltaFlag = Integer.valueOf(dealaux.Delta_Link_Flag__c);
            System.debug('Delta Link Flag ==='+ dealaux.Delta_Link_Flag__c);
            if (dealaux.Delta_Link_Flag__c < 4 && dealaux.Delta_Link_Flag__c > 0){
                visbilityresult = true;
            }
            System.debug('Visibility is ==='+visbilityresult);
        } catch(System.QueryException e){
            System.debug('No flag found');
        }
        if (deltaFlag == 1 && visbilityresult == true){
            return 1;
        }
        if ((deltaFlag == 2 || deltaFlag == 3) && visbilityresult == true){
            return 2;
        } else{
            return 0;
        }
    }
}