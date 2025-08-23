public with sharing class FundFeederSetPermissionController {
     
    @AuraEnabled(Cacheable=true)
    public static CT_PE__Fund_Vehicle__c getFundDetails(Id fundId) {
        CT_PE__Fund_Vehicle__c fundDetails = [Select id,Name,PCMS_ID__c from CT_PE__Fund_Vehicle__c where id =:fundId ];
        return fundDetails;
    }
    @AuraEnabled(Cacheable=true)
    public static List<CT_PE__Account_Vehicle__c> getInvestorDetails(Id fundId){
        List<CT_PE__Account_Vehicle__c> investorList = new List<CT_PE__Account_Vehicle__c>();
        List<String> CKAIds = System.Label.StructredProductCKAID.split(';');
       /* Set<Id> productId = new Set<Id>();
        Set<Id> investorId = new Set<Id>();
        List<CT_PE__Fund_Vehicle__c> fundDetails = [Select id,Name,PCMS_ID__c,CT_PE__Fund__c from CT_PE__Fund_Vehicle__c where id =:fundId ];
        for(CT_PE__Fund_Vehicle__c fund: fundDetails){
            productId.add(fund.CT_PE__Fund__c);
        }
        List<CT_PE__Finaccount__c> investmentList = [SELECT Id, IRIS_Id__c, CT_PE__Account_Vehicle__c, CT_PE__Account_Vehicle__r.Name,
                            CT_PE__Account__c, Inv_Type__c, CT_PE__Fund_Vehicle__c, CT_PE__Fund_Vehicle__r.Name
                    FROM CT_PE__Finaccount__c
                    WHERE CT_PE__Fund__c IN :productId
                    AND CT_PE__Account_Vehicle__r.Investor_Vehicle__c = true
                    ORDER BY CT_PE__Account__r.Name];
        
        
        for(CT_PE__Finaccount__c inv: investmentList){
            //CT_PE__Account_Vehicle__c accountVehicle = new CT_PE__Account_Vehicle__c(Id = inv.CT_PE__Account_Vehicle__c);
          //  investorId.add(accountVehicle);
          investorId.add(inv.CT_PE__Account_Vehicle__c);
        }*/
        
        investorList = [Select Id,Name,IRIS_Id__c,Investor_Type__c,CT_PE__Account__r.Name,CT_PE__Account__r.Is_Active__c from CT_PE__Account_Vehicle__c where //id IN :investorId 
                        CT_PE__Account__r.CKA_ID__c IN :CKAIds];
        system.debug('investorList ***** ' + investorList); 
        return investorList;
    }
    @AuraEnabled
    public static ToastMessage buildPermissionData(Id fundId, List<string> investerList){
        ToastMessage msg = new ToastMessage();
        try{
            
            
            
            if(investerList.size() == 0)
            {
                msg.toastMsg = 'Please select at least one investor.';
                msg.toastVariant = 'error';     
            }
            /**else if(investorId.size() == 0)
            {
                msg.toastMsg = 'Your selected investors have already Permissions.';
                msg.toastVariant = 'success';     
            }**/
            else
            {
                Integer batchSize = 200;
                RIOStructredPermissionActionBatch  PermissionBatch = New RIOStructredPermissionActionBatch(fundId,investerList,'insert');
                database.executebatch(PermissionBatch,batchSize); 
                msg.toastMsg = 'Permission records are being saved';
                msg.toastVariant = 'success';   
            }
        } 
        catch (Exception e) {
            system.debug('exception' + e);
            msg.toastMsg = 'Error occurred: ' + e.getMessage();
            msg.toastVariant = 'error';
        }
        
        return msg;
    }
    @AuraEnabled 
    public static Map<Id,String> checkUFIRecExistWithinvestorList(Id fundId,List<Id> investorList){
        System.debug('investorList =>' + investorList);
        Set<Id> investorSet = new Set<Id>(investorList);
        Map<Id,String> investerMap = new Map<Id, String>();
        list<Underlined_Fund_Investor_relation__c> underlineList = getUnderLinedFIRecBasedOnStatus(fundId,investorList,'Completed for Create permissions');
        Set<Id> underlineInvestorSet = new Set<Id>();
        for (Underlined_Fund_Investor_relation__c record : underlineList) {
            underlineInvestorSet.add(record.Investor__c);
        }
        List<CT_PE__Account_Vehicle__c> investorRecords = [
            SELECT Id, Name 
            FROM CT_PE__Account_Vehicle__c 
            WHERE Id IN :investorList
        ];
        for (CT_PE__Account_Vehicle__c investor : investorRecords) {
            if (!underlineInvestorSet.contains(investor.Id)) {
                investerMap.put(investor.Id, investor.Name);
            }
        }
        return investerMap;
    }
    @AuraEnabled
    public static ToastMessage deletePermissionData(Id fundId,List<String> investorList){
        list<Underlined_Fund_Investor_relation__c> underlineList = [select Id,Is_Deleted__c from Underlined_Fund_Investor_relation__c where Fund__c =: fundId 
                                                                                                                                    and Investor__c IN: investorList 
                                                                                                                                    AND Status__c = 'Completed for Create permissions'];

        list<Underlined_Fund_Investor_relation__c> deletedUnderlineList = getUnderLinedFIRecBasedOnStatus(fundId,investorList,'Completed for Delete permissions');

        system.debug('underlineList **** ' + underlineList);
        ToastMessage msg = new ToastMessage();
        // if(investorList.size() == 0) {
        //     msg.toastMsg = 'Please select at least one investor.';
        //     msg.toastVariant = 'error';     
        // } 
        //else 
        if(underlineList.isEmpty()){
            msg.toastMsg = 'You do not have permissions to delete for this combination';
            msg.toastVariant = 'error';     
        } else if(!deletedUnderlineList.isEmpty()){
            msg.toastMsg = 'There are no permissions to Delete.';
            msg.toastVariant = 'error'; 
        }
        else {
          /*  for(Underlined_Fund_Investor_relation__c underLine : underlineList){
                underLine.Is_Deleted__c = true;
            }
            update underlineList;*/
            Integer batchSize = 200;
            RIOStructredPermissionActionBatch  PermissionBatch = New RIOStructredPermissionActionBatch(fundId,investorList,'Delete');
            database.executebatch(PermissionBatch,batchSize); 
            msg.toastMsg = 'Permission records are being deleted';
            msg.toastVariant = 'success'; 
        }


        return msg;
    }

    private static list<Underlined_Fund_Investor_relation__c> getUnderLinedFIRecBasedOnStatus(Id fundId,List<String> investorList,String status){
        return [select Id,Is_Deleted__c,Investor__c from Underlined_Fund_Investor_relation__c where Fund__c =: fundId 
                and Investor__c IN: investorList 
                AND Status__c =: status AND Is_Deleted__c = true] ;     
    }
    public class ToastMessage{
        @AuraEnabled public string toastMsg;
        @AuraEnabled public string toastVariant;
    }
}