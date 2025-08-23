/* Bhargava V created for ks1-3184 Feb-17-2025.
   This class helps filter opportunities related to KCS_Investor ,to update credited territory and sales channel.
  */
public with sharing class  KCSPipelineRegionalSplitTrHelper {
    
    public void updateTerritoryChannel(Set<Id> opptyids)
    {
        system.debug('KCSPipelineRegionalSplitTrHelper'+opptyids);
        List<Opportunity> updateopptylist=new List<Opportunity>();

	list<Pipeline_Regional_Split__c> PipelineRegSplitrecs=[SELECT id,name,CreatedDate,Pipeline__c,Sales_Channel__c,
                                                         Territory__c from
                                                         Pipeline_Regional_Split__c where Pipeline__c IN:opptyids];        
    
    
        Map<id,List<string>> opptysalechannel=new Map<id,List<string>>();
        Map<id,List<string>> opptyterritory=new Map<id,List<string>>();
        
        system.debug('opptyterritory  map'+opptyterritory);
        system.debug('opptysalechannel map'+opptysalechannel);
        
        for(Pipeline_Regional_Split__c trsplit:PipelineRegSplitrecs)
        {
            //code for sales channel
            if(opptysalechannel.containsKey(trsplit.Pipeline__c)) 
            {
                 string trsc=trsplit.Sales_Channel__c;
                if(trsc!=null)
                {
                opptysalechannel.get(trsplit.Pipeline__c).add(trsc);
                }     
            } 
            else 
            {
             	  opptysalechannel.put(trsplit.Pipeline__c, new List<string> { trsplit.Sales_Channel__c });
              
            }//end 
           
                //code for territory
                if(opptyterritory.containsKey(trsplit.Pipeline__c)) 
                {
                    string terr=trsplit.Territory__c;
                    if(terr!=null)
                    {
                        opptyterritory.get(trsplit.Pipeline__c).add(terr);  
                    }
                }
                else {
                    opptyterritory.put(trsplit.Pipeline__c, new List<string> { trsplit.Territory__c });
                }
        
            system.debug('opptyterritory'+opptyterritory);
            system.debug('opptysalechannel'+opptysalechannel);
     
        }//for close
        
        for(Id Oppid:opptyids)
        {
            string opptschanel = '';
            string oppterritory = '';
            if(!opptyterritory.isEmpty() && opptyterritory.containsKey(Oppid))
            {
             
            list<String> Opptrritorylist=opptyterritory.get(Oppid);
            //Credit Territory  create a concatinated string
           
            system.debug('opptyterritory after sort'+Opptrritorylist);
            if(Opptrritorylist!=null)
            {
                Opptrritorylist.sort();
                oppterritory = String.join(Opptrritorylist, ';');
               /* 
                for(String terr:Opptrritorylist)
                {
                    if(oppterritory!=null)
                    {
                        oppterritory=oppterritory+';'+terr;
                    }
                    else {
                        oppterritory=terr;
                    }
        
                }
				*/
            }
            else
            {
                oppterritory = null;               
            }
                
            }//map contains check
            
            //Sales channel 
           
           if(!opptysalechannel.isEmpty() && opptysalechannel.containsKey(Oppid))
           {
            list<String> Oppsalechalistnew=opptysalechannel.get(Oppid);
            //convert list to set (this removes duplicates)
            system.debug('Oppsalechalistnew after sort'+Oppsalechalistnew);
            if(Oppsalechalistnew!=null)
            {
                Set<String> Oppsalechalset = new Set<String>(Oppsalechalistnew);
                System.debug('Oppsalechalistnew: '  + Oppsalechalistnew);
                //convert set to list (converts set back to list if needed)
                list<String> Oppsalechalist = new List<String>(Oppsalechalset);
                Oppsalechalist.sort();
                
                opptschanel = String.join(Oppsalechalist, ';');
               
                 /*
                 for(String scnal:Oppsalechalist)
                {
                   if(opptschanel!=null)
                    {
                        opptschanel=opptschanel+';'+scnal;
                    }
                    else {
                        opptschanel=scnal;
                    }
					
					
        
                }*/
            }
            else
            {
                opptschanel=null;
                
            }
               
           }//map contains check
            system.debug('opptschanel'+opptschanel);
            system.debug('oppterritory'+oppterritory);
            
            Opportunity oppToUpdate = new Opportunity(Id=Oppid,KCS_Territory__c=oppterritory,KCS_Credited_Sales_Channel__c=opptschanel);
            
            updateopptylist.add(oppToUpdate);
            
        }//for close
        // Insert records
        if(updateopptylist!=null)
        {
            try
            {
                update updateopptylist; 
            }
            
            Catch(Exception ex){
                KCSExceptionHandler.logException(ex,'KCSPipelineRegionalSplitTrHelper','Apex Controller');
            }
            
        }
    
    }

}