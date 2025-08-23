@JsonAccess(serializable='always' deserializable='always')
global class RIODraftApprovalRecCreationBatch extends CT_PE.BatchApex_Base_Job {
    
    global override Database.QueryLocator start(Database.BatchableContext BC){
       
        return Database.getQueryLocator([SELECT  CT_PE__Permission_Type__c,CT_PE__Status__c,CT_PE__Alert_Status__c,Id,CT_PE__Contact__c, Requestor__c,
                                                CT_PE_Fund_Vehicle__r.Name,CT_PE__Account_Vehicle__r.Name,CT_PE_Fund_Vehicle__c,CT_PE__Account_Vehicle__c,
                                                CT_PE__Account_Vehicle__r.CT_PE__Account__r.Name,CT_PE__Fund__c, CT_PE__Investment__c, Internal_Permission__c,
                                                CreatedById
                                                FROM CT_PE__Permission__c
                                                WHERE CT_PE__Status__c = 'Draft'
                                                AND Approval_Rec_Batch_Executed__c = false]);
    }

    global override void execute(Database.BatchableContext BC, List<sObject> scope){
    
        Map<id,CT_PE__Permission_Type__c> ptm= new Map<id,CT_PE__Permission_Type__c>();
        Map<id,String> holdingsurl= new Map<id,String>();   
        List<id> inids=new List<id>();
        List<CT_PE__Permission__c> permList = new List<CT_PE__Permission__c>();
        List<Database.SaveResult> results = new  List<Database.SaveResult>();
        Boolean updateSuccess = false;
        
        System.debug('Scope Size@@@@' + scope.size());
        List<CT_PE__Permission__c> lstRecords = (List<CT_PE__Permission__c>) scope;
        for (CT_PE__Permission_Type__c pt : [Select Id ,Name, Migration_Id__c from CT_PE__Permission_Type__c]) {
            ptm.put(pt.id,pt);
        }
        for(CT_PE__Permission__c perre : lstRecords){
            if(!String.isBlank(perre.CT_PE__Investment__c)) {
                inids.add(perre.CT_PE__Investment__c);
            }
        }
        if(!inids.isEmpty()) {
            for(CT_PE__Finaccount_Transaction__c holrec:[select id,LEO_Subscription_URL__c,CT_PE__Finaccount__c from CT_PE__Finaccount_Transaction__c where CT_PE__Type__c = 'Original Commitment' and CT_PE__Finaccount__c IN: inids]){
                holdingsurl.put(holrec.CT_PE__Finaccount__c,holrec.LEO_Subscription_URL__c);
            }
        }
        List<Permission_Approval_Request__c> listpar= new List<Permission_Approval_Request__c>();
        Map<String, Permission_Approval_Request__c> parmap= new Map<String, Permission_Approval_Request__c> ();
        
        for(CT_PE__Permission__c perRec: lstRecords){
        String uniquestr= '';
        if(!perRec.Internal_Permission__c) {
            uniquestr= perRec.CT_PE__Contact__c+'|'+perRec.CT_PE__Account_Vehicle__c+'|'+perRec.CT_PE_Fund_Vehicle__c+'|'+perRec.CT_PE__Investment__c ;
        }
        else {
            uniquestr= perRec.CT_PE__Contact__c+'|'+perRec.CT_PE__Account_Vehicle__c ;
        }
        Permission_Approval_Request__c parrec=null;
        System.debug('****************'+parmap.get(uniquestr));
            if(parmap.containsKey(uniquestr)){       
                parrec=parmap.get(uniquestr);
                if(!parrec.Permissions__c.contains(ptm.get(perRec.CT_PE__Permission_Type__c).Name)) {
                    parrec.Permissions__c = parrec.Permissions__c+', '+ptm.get(perRec.CT_PE__Permission_Type__c).Name;
                    parrec.Permission_Migration_ID__c = parrec.Permission_Migration_ID__c+', '+ptm.get(perRec.CT_PE__Permission_Type__c).Migration_Id__c;
                }
                if(!perRec.Internal_Permission__c) {
                    parrec.LEO_Subscription_URL__c = holdingsurl.containsKey(perRec.CT_PE__Investment__c) ? holdingsurl.get(perRec.CT_PE__Investment__c) : null;
                }
                parmap.put(uniquestr,parrec);
            }else{
                parrec=new Permission_Approval_Request__c();
                parrec.Contact__c = perRec.CT_PE__Contact__c;
                if(!perRec.Internal_Permission__c) {
                    parrec.Fund__c=perRec.CT_PE_Fund_Vehicle__c;
                    parrec.Investment__c=perRec.CT_PE__Investment__c;
                    parrec.LEO_Subscription_URL__c= holdingsurl.containsKey(perRec.CT_PE__Investment__c) ? holdingsurl.get(perRec.CT_PE__Investment__c) : null;
                }
                parrec.Investor__c=perRec.CT_PE__Account_Vehicle__c;
                parrec.Permissions__c= ptm.get(perRec.CT_PE__Permission_Type__c).Name;
                parrec.Permission_Migration_ID__c = ptm.get(perRec.CT_PE__Permission_Type__c).Migration_Id__c;
                parrec.Requestor__c=perRec.CreatedById;
                parmap.put(uniquestr,parrec);
            }
        }
        System.debug('*********size*******'+parmap.size());
        if(!parmap.isEmpty()) {
            listpar = parmap.values();
            results = Database.insert(listpar, false);
        }
        for (Database.SaveResult sr : results) {
            if (sr.isSuccess()) {
                updateSuccess = true;   
            } 
            else {
                for(Database.Error err : sr.getErrors()) {
                    KKRLogger KKL=New KKRLogger();KKL.log('RIODraftApprovalRecCreationBatch','Permission_Approval_Request__c',results,'Error_Log','RIO','Method Name-execute','BatchApex');
                }
            }
        }
        if(updateSuccess) {
            for(CT_PE__Permission__c per : lstRecords){
                per.Approval_Rec_Batch_Executed__c = true;
                permList.add(per);   
                System.debug('@@permList size' +permList.size());
            }
        }
        if(!permList.isEmpty()) {
        System.debug('permList@@@@@@' +permList);
            Database.update(permList, false);
        }       
    
    }
    global override void finish(Database.BatchableContext BC){ 
                
    }
}