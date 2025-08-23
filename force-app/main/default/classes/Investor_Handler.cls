public class Investor_Handler {

    //FECS-4432
    //Intent: Investments that are tagged to a different Company than the Company of the Investor that made the Investment, which affects Company Investment totals.
    //Decision: Automation
    //Scenario: When Investor's Company changes, RIO should update Company on the Investor as well as downstream Investments and Permissions
    //Given: Investor exists in RIO linked to 'Company A' (Company <> NULL)
    //When: Investor's Company changes from 'Company A' to 'Company B'
    //Then: Update any Investments related to the Investor (Company field) to 'Company B'
    //AND update any Permissions related to the Investor (Company field) to 'Company B'
    public void onCompanyChange(Map<Id, CT_PE__Account_Vehicle__c> mapOld, List<CT_PE__Account_Vehicle__c> lstInvestors) {
        Map<Id, Id> mapInvestorId_CompanyId = new Map<Id, Id>();
        for (CT_PE__Account_Vehicle__c investor : lstInvestors) {
            if (mapOld != null && mapOld.get(investor.Id) != null && mapOld.get(investor.Id).CT_PE__Account__c != investor.CT_PE__Account__c) {
                mapInvestorId_CompanyId.put(investor.Id, investor.CT_PE__Account__c);
            }
        }

        List<CT_PE__Finaccount__c> lstInvestmentsToUpdate = new List<CT_PE__Finaccount__c>();
        for (CT_PE__Finaccount__c investment : [SELECT Id, CT_PE__Account_Vehicle__c FROM CT_PE__Finaccount__c WHERE CT_PE__Account_Vehicle__c in :mapInvestorId_CompanyId.keySet()]) {
            if (mapInvestorId_CompanyId.get(investment.CT_PE__Account_Vehicle__c) != null) {
                investment.CT_PE__Account__c = mapInvestorId_CompanyId.get(investment.CT_PE__Account_Vehicle__c);
                lstInvestmentsToUpdate.add(investment);
            }
        }

        if (lstInvestmentsToUpdate.size() > 0) {
            update lstInvestmentsToUpdate;
        }

        // Moved to batch process, look at Permission_Handler.updateCompanyOnInvestorCompanyChange
        /*List<CT_PE__Permission__c> lstPermissionsToUpdate = new List<CT_PE__Permission__c>();
        for (CT_PE__Permission__c permission : [SELECT Id, CT_PE__Account_Vehicle__c FROM CT_PE__Permission__c WHERE CT_PE__Account_Vehicle__c in :mapInvestorId_CompanyId.keySet()]) {
            if (mapInvestorId_CompanyId.get(permission.CT_PE__Account_Vehicle__c) != null) {
                permission.CT_PE__Account__c = mapInvestorId_CompanyId.get(permission.CT_PE__Account_Vehicle__c);
                lstPermissionsToUpdate.add(permission);
            }
        }

        if (lstPermissionsToUpdate.size() > 0) {
            update lstPermissionsToUpdate;
        }*/
    }
    //RIO Changes - FECS-8504
    public void populateSpecialHandlingInvestorModifiedBy(Map<Id, CT_PE__Account_Vehicle__c> oldMap, List<CT_PE__Account_Vehicle__c> lstInvestors){
        for (CT_PE__Account_Vehicle__c invRec : lstInvestors) {
            if((oldMap == NULL && invRec.Special_Handling_Investor__c) || 
               (oldMap != NULL && oldMap.get(invRec.Id).Special_Handling_Investor__c == false && invRec.Special_Handling_Investor__c) || 
               (oldMap != NULL && oldMap.get(invRec.Id).Special_Handling_Investor__c == true && !invRec.Special_Handling_Investor__c)){
                DateTime now = DateTime.now();
                String formattedDateTime = now.format('M/d/yyyy h:mm a');
                invRec.Special_Handling_Investor_Modified_By__c = userInfo.getName()+' '+'on'+' '+' '+formattedDateTime;
                   
            }
            if(oldMap != NULL && oldMap.get(invRec.Id).Special_Handling_Investor__c == true && !invRec.Special_Handling_Investor__c){
                invRec.Special_Handling_Investor_Comment__c = '';
            }
        }
    }
    /****************************************************************************
    @@@Method Name: UpdateSpecialHandlingInvestor
    @@@Inputs : lstOfInvestors, mapOfInvestors
    @@@Purpose : This is used to populate Special Handling investor in the inquiry 
                 object
    *****************************************************************************/
    public void UpdateSpecialHandlingInvestor(List<CT_PE__Account_Vehicle__c> lstOfInvestors,Map<Id,CT_PE__Account_Vehicle__c> mapOfInvestors){
        map<Id,Boolean> mapOfSplInvestors = new Map<Id,Boolean>();
        List<Case> lstOfInqToUpdate = new List<Case>();
        try{
            for(CT_PE__Account_Vehicle__c newInvestor:lstOfInvestors){
                CT_PE__Account_Vehicle__c oldInvestor = mapOfInvestors.get(newInvestor.Id);
                /****New special handling investor not equal to old special handling investor***/ 
                if(newInvestor.Special_Handling_Investor__c != oldInvestor.Special_Handling_Investor__c){
                    mapOfSplInvestors.put(newInvestor.Id,newInvestor.Special_Handling_Investor__c);
                }
            }
            if(!mapOfSplInvestors.isEmpty()){
                /***Fetch Inquiries related to the investors ***/
                for(Case inquiryObj:[SELECT Id,Special_Handling_Investor__c,Investor__c FROM Case Where  Investor__c IN : mapOfSplInvestors.Keyset()]){
                    /***Check if investor exists in the map or not***/
                    if(mapOfSplInvestors.containsKey(inquiryObj.Investor__c)){
                        inquiryObj.Special_Handling_Investor__c = mapOfSplInvestors.get(inquiryObj.Investor__c);
                        lstOfInqToUpdate.add(inquiryObj);
                    }
                }
            }
            if(!lstOfInqToUpdate.isEmpty()){
                update lstOfInqToUpdate;
            }
        }catch(Exception e){
          /*  KKRLogger KKL=New KKRLogger();
            KKL.log('Investor_Handler',e,'Error_Log','RIO','Method Name-UpdateSpecialHandlingInvestor','QUE'); */
        }
    }

}