public class BulkSendHandler {
    public void updateBulksendjobCampaign(Map<Id, mcdm_15__Bulk_Send_Job__c> mapOld, List<mcdm_15__Bulk_Send_Job__c > lstBSJS) {
        Map<ID,mcdm_15__Bulk_Send_Job__c> mapCampaigns=new  Map<ID, mcdm_15__Bulk_Send_Job__c>();
        for(mcdm_15__Bulk_Send_Job__c bsjcr:lstBSJS){
           if( mapOld != null && mapOld.get(bsjcr.Id) != null && mapOld.get(bsjcr.Id).mcdm_15__Campaign__c != bsjcr.mcdm_15__Campaign__c ){
            	mapCampaigns.put(bsjcr.mcdm_15__Campaign__c ,bsjcr);
            } else{
               mapCampaigns.put(bsjcr.mcdm_15__Campaign__c ,bsjcr);     
            }
        }
        List<Campaign> lstCampaign =new  List<Campaign>();
        for(Id recid : mapCampaigns.keySet()){
            	System.debug(mapCampaigns.get(recid));
                Campaign cmp = new Campaign();
                cmp.id= recid;
                cmp.Bulk_Send_Job__c=  mapCampaigns.get(recid).id;   
           		lstCampaign.add(cmp);
            
        }
        
        if(lstCampaign!=null){
            update lstCampaign;
        }
        }
    
}