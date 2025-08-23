public with sharing class KCSPipelineTeamHandler {

    @InvocableMethod(Label = 'Create new pipelineteam')
    public static void AddNewPipelineTeam(List<inputParameters> inputList){
        List<opportunity> NewPipelineRecList = inputList[0].NewPipelineList;
        List<opportunityTeamMember> VintagePipelineTeamRecList = inputList[0].VintagePipelineTeamList;
        List<Pipeline_Regional_Split__c> vintagePipelineRegionalSplit = inputList[0].vintagePipelineRegionalSplit;
        
        map<String,Id> VintageOpptoNewOppmap = new map<string,Id>();
        
        for(opportunity opp: NewPipelineRecList){
            VintageOpptoNewOppmap.put(opp.KCS_Previous_Fund_Vintage_Pipeline_ID__c,opp.Id);
        }
        
        List<opportunityTeamMember> otmList = new List<opportunityTeamMember>();
        
        for(opportunityTeamMember otm: VintagePipelineTeamRecList){
            if(VintageOpptoNewOppmap.containskey(otm.OpportunityId)){
                opportunityTeamMember clonedPTM = otm.clone(false, true, false, false);
                system.debug('otm.opportunityId: '+otm);
                clonedPTM.OpportunityId = VintageOpptoNewOppmap.get(otm.opportunityId);
                otmList.add(clonedPTM);
            }
        }
        
        if(!otmList.isempty()){
            insert otmList;            
        }
        
        List<Pipeline_Regional_Split__c> PRSList = new List<Pipeline_Regional_Split__c>();
        
        for(Pipeline_Regional_Split__c PRS: vintagePipelineRegionalSplit){
            if(VintageOpptoNewOppmap.containskey(PRS.Pipeline__c)){
                Pipeline_Regional_Split__c newPRS = PRS.clone(false, true, false, false);
                system.debug('newPRS: '+newPRS);
                newPRS.Pipeline__c = VintageOpptoNewOppmap.get(PRS.Pipeline__c);
                PRSList.add(newPRS);
            }
        }
        
        if(!PRSList.isempty()){
            insert PRSList;            
        }
        
    }
    
    public class inputParameters{
        @InvocableVariable
        public List<Opportunity> NewPipelineList;
        @InvocableVariable
        public List<opportunityTeamMember> VintagePipelineTeamList;
        @InvocableVariable
        public List<Pipeline_Regional_Split__c> vintagePipelineRegionalSplit;
    }
    
}