/* Bhargava V created for ks1-3000 Feb-17-2025.
 This class helps filter opportunities related to KCS_Investor 
  */
public with sharing class KCS_PipelineRegTrgHandler {
        
        list<Id>  newopptylist=new list<id>(); 
        KCSPipelineRegionalSplitTrHelper objHelper = new KCSPipelineRegionalSplitTrHelper();
        
            
        public void PipelineRegOpporty(List<Id> opptylist)
        {  
            system.debug('KCS_PipelineRegionalSplitTrigger opptylist'+opptylist+'opptylist.isEmpty()'+opptylist.isEmpty());
            try
            {
                
                if(!opptylist.isEmpty())
                {
                    
                    //get opportunties for KCS_Investor
                    map<Id,Opportunity> opptyidMap =new map<Id,Opportunity> ([select id from Opportunity  where id =:opptylist AND (RecordType.DeveloperName='KCS_Investor' OR RecordType.DeveloperName='KCS_Consultant')]);
                    if(opptyidMap!=null && !opptyidMap.isEmpty())
                    {
                    Set<id> opptyidlist=opptyidMap.keyset();
                    
                    system.debug('KCS_PipelineRegionalSplitTrigger opptyidlist'+opptyidlist+'opptyidlist.isEmpty()'+opptyidlist.isEmpty());
                    if(!opptyidlist.isEmpty())
                    {
                        objHelper.updateTerritoryChannel(opptyidlist);
                    }
                    
                    }//map null check
                }
                
            }
             Catch(Exception ex){
                KCSExceptionHandler.logException(ex,'KCS_PipelineRegTrgHandler','Apex Controller');
            }
        }
        
    }