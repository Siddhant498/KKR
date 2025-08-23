trigger RIO_BulkSendJob on mcdm_15__Bulk_Send_Job__c (After insert, after update) {
    BulkSendHandler objHandler = new BulkSendHandler();
    if (Trigger.isUpdate) {
        if (Trigger.isAfter ){
            objHandler.updateBulksendjobCampaign(Trigger.oldMap,Trigger.new);
        }
    }
     if (Trigger.isInsert) {
      if (Trigger.isAfter ){
           objHandler.updateBulksendjobCampaign(Trigger.oldMap,Trigger.new);
      }
    }
}