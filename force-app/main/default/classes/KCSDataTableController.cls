public with sharing class KCSDataTableController {

    @InvocableMethod(label='Get Pipeline Records' description='Get Pipeline records from prior Product related Investments')
    public static List<SetPipelineList> getPipelineRecordsfromVintageProduct(List<InputParametersList> inputList) {
        
        // Collect input and initialize collections
        List<Opportunity> oppList = new List<Opportunity>();
        List<Opportunity> existingOppList = new List<Opportunity>();
        Set<ID> accIdSet = new Set<ID>();
        Set<Id> prevOppIdSet = new Set<Id>();
        
        // Extract Opportunity records and collect Account IDs
        for (Opportunity opp : inputList[0].pipelineList) {
            accIdSet.add(opp.AccountId);
            prevOppIdSet.add(opp.Id);
        }

        List<Opportunity> vintageOppList = [SELECT ID, AccountId, KCS_High_Opportunity_Amount_Est__c, KCS_Low_Opportunity_Amount_Est__c, KCS_Consultant_Third_Party_Involved__c, KCS_Consultant_Account__c, KCS_Consultant_Opportunity_Type__c FROM Opportunity WHERE Id IN : prevOppIdSet ORDER By KCS_Estimated_Close_Date__c DESC, Amount DESC]; // KS1-3221 Changes

        // Bulk query for Account records
        Map<Id, Account> accIdMap = new Map<Id, Account>(
            [SELECT ID, Name, Territory__c, Territory_Reporting__c, HQ_Country__c 
             FROM Account WHERE ID IN :accIdSet]
        );

        // Query the required records from ProductCloseDate and FundProduct
        KCS_Product_Close_Dates__c productCloseDate = [SELECT ID, Name, KCS_Product_Close_Date__c 
                                                       FROM KCS_Product_Close_Dates__c 
                                                       WHERE id = :inputList[0].ProductCloseDateId LIMIT 1];
        
        KCS_Fund_Product__c kcsProduct = [SELECT ID, KCS_RRR__c 
                                          FROM KCS_Fund_Product__c 
                                          WHERE id = :inputList[0].ProductId LIMIT 1];
        
        system.debug('productCloseDate: ' + productCloseDate);
		
        Set<id> ExistingAccIdSet = new Set<id>();
        for(opportunity opp: [Select AccountId from opportunity where KCS_Product__c = :inputList[0].ProductId]){
            ExistingAccIdSet.add(opp.AccountId);
        }

        Set<Id> accountIdSetNew = new Set<Id>(); // To collected all the accountIds which are already added to the New pipeline list // // KS1-3221 Changes
        // Create opportunities based on the input list and account map 
        for (Opportunity opp : vintageOppList) {
            Account account = accIdMap.get(opp.AccountId); // Use the cached Account from the map
            
            Opportunity oppty = new Opportunity(
                Account = account,
                AccountId = opp.AccountId, 
                KCS_High_Opportunity_Amount_Est__c = opp.KCS_High_Opportunity_Amount_Est__c, 
                KCS_Product_Amount__c = opp.KCS_High_Opportunity_Amount_Est__c,
                KCS_Low_Opportunity_Amount_Est__c = opp.KCS_Low_Opportunity_Amount_Est__c,
                KCS_Product__c = inputList[0].ProductId, 
                RRR_Percent__c = kcsProduct.KCS_RRR__c,
                KCS_Product_Low_Amount__c = opp.KCS_Low_Opportunity_Amount_Est__c, 
                KCS_Sales_Close_Date_Name__c = inputList[0].ProductCloseDateId,
                KCS_Product_Close_Date_Name__c = inputList[0].ProductCloseDateId,
                CloseDate = productCloseDate.KCS_Product_Close_Date__c,
                X_Sell_Status__c = 'Re-Up',
                KCS_Key_contact__c = null,
                StageName = inputList[0].StageName,
                KCS_Product_Probability__c = inputList[0].StageName.split('-')[1].trim(),
                KCS_Consultant_Third_Party_Involved__c = opp.KCS_Consultant_Third_Party_Involved__c,
                KCS_Consultant_Account__c = opp.KCS_Consultant_Account__c,
                KCS_Consultant_Opportunity_Type__c = opp.KCS_Consultant_Opportunity_Type__c,
                KCS_Country__c = account.HQ_Country__c,
                KCS_Territory__c = account.Territory_Reporting__c, 
                KCS_Previous_Fund_Vintage_Pipeline_ID__c = opp.Id
            );
            if(ExistingAccIdSet.contains(oppty.AccountId)){
                existingOppList.add(oppty);
            }else{
                if(!accountIdSetNew.contains(oppty.AccountId)){ // START : KS1-3221 Changes 
                    oppList.add(oppty); 
                    accountIdSetNew.add(oppty.AccountId); // END : KS1-3221 Changes 
                }
            }
        }

        // Query Opportunity Team Members in bulk (avoid queries in loops)
        List<OpportunityTeamMember> vintagePipelineTeam = [
            SELECT Id, UserId, TeamMemberRole, OpportunityId 
            FROM OpportunityTeamMember 
            WHERE OpportunityId IN :prevOppIdSet and user.isactive = True
        ];
        
        List<Pipeline_Regional_Split__c> vintagePipelineRegionalSplit = [SELECT Id, Name, Pipeline__c, Sales_Channel__c, Territory__c 
                                                                         FROM Pipeline_Regional_Split__c 
                                                                         where Pipeline__c IN :prevOppIdSet];
        

        // Prepare the result list
        List<SetPipelineList> listOfPipelines = new List<SetPipelineList>();
        SetPipelineList pipelineList = new SetPipelineList();
        pipelineList.oppList = oppList;
        pipelineList.CloseDateName = productCloseDate.Name;
        pipelineList.vintagePipelineTeam = vintagePipelineTeam;
        pipelineList.vintagePipelineRegionalSplit = vintagePipelineRegionalSplit;
        pipelineList.existingOppList = existingOppList;
        pipelineList.IsexistingPipelinesNull = existingOppList.size()==0?True:False;
        pipelineList.IsNewPipelinesNull = OppList.size()==0?True:False;
        listOfPipelines.add(pipelineList);
        
        return listOfPipelines;
    }

    // Input class for parameters
    public class InputParametersList {
        @InvocableVariable(required=true)
        public List<Opportunity> pipelineList;
        @InvocableVariable(required=true)
        public String StageName;
        @InvocableVariable(required=true)
        public String ProductId;
        @InvocableVariable(required=true)
        public String ProductCloseDateId;
    }

    // Output class for results
    public class SetPipelineList {
        @InvocableVariable(required=true)
        public List<Opportunity> oppList;
        @InvocableVariable(required=true)
        public List<Opportunity> existingOppList;
        @InvocableVariable
        public String CloseDateName;
        @InvocableVariable(required=true)
        public List<OpportunityTeamMember> vintagePipelineTeam;
        @InvocableVariable(required=true)
        public List<Pipeline_Regional_Split__c> vintagePipelineRegionalSplit;
        @InvocableVariable
        public Boolean IsexistingPipelinesNull;
        @InvocableVariable
        public Boolean IsNewPipelinesNull;
    }

    // AuraEnabled method to get RecordType Id by name
    @AuraEnabled
    public static Id getRecordTypeIdByName(String objectApiName, String recordTypeName) {
        RecordType rt = [SELECT Id 
                         FROM RecordType 
                         WHERE SObjectType = :objectApiName 
                         AND DeveloperName = :recordTypeName 
                         LIMIT 1];
        return rt != null ? rt.Id : null;
    }
}