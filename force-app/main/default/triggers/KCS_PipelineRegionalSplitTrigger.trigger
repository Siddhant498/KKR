/*  created for ks1-3000 Feb-17-2025.
  
  */
trigger KCS_PipelineRegionalSplitTrigger on Pipeline_Regional_Split__c (after insert,after delete) {
    
    system.debug('KCS_PipelineRegionalSplitTrigger'+Trigger.new);
    KCS_PipelineRegTrgHandler objtsHandler=new KCS_PipelineRegTrgHandler();
    
    list<Id>  opptylist=new list<id>();
    
    if (Trigger.isInsert && Trigger.isAfter) {
       for(Pipeline_Regional_Split__c ts:Trigger.new)
                {
                    system.debug(' newopptylist new  Pipeline'+ts.Pipeline__c);
                 
                    if(!opptylist.contains(ts.Pipeline__c))
                    {
                        opptylist.add(ts.Pipeline__c);
                    }
                 
                    
                }
    }//if closed
    
    if (Trigger.isDelete && Trigger.isAfter) {
      for(Pipeline_Regional_Split__c ts:Trigger.old)
                {
                    system.debug(' newopptylist new  Pipeline'+ts.Pipeline__c);
               
                    if(!opptylist.contains(ts.Pipeline__c))
                    {
                        opptylist.add(ts.Pipeline__c);
                    }
                                 
                }
    }
  //Call handler method
     if (!opptylist.isEmpty()) {
      objtsHandler.PipelineRegOpporty(opptylist);
    }
     
}