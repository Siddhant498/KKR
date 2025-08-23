@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_IER_LeadConvert extends CT_PE.BatchApex_Base_Job {
    private LeadStatus convertStatus;

    public override Database.QueryLocator start(Database.BatchableContext ctx) {
        initialize();
        convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];

        CT_UI.Common_QueryBuilder qb = new CT_UI.Common_QueryBuilder('Lead');
        qb.addQueryField('Id');
        qb.addQueryField('RIO_Contact__c');
        qb.addQueryField('RIO_Contact__r.AccountId');
        qb.addWhereFilter('IsConverted=FALSE AND Campaign__r.Sent__c=true');//AND Id IN (SELECT et4ae5__Lead__c FROM et4ae5__IndividualEmailResult__c)');
        qb.addOrderField('RIO_Contact__r.AccountId');
        qb.addOrderField('RIO_Contact__c');

        log.addMessage('Running with query: ' + qb.toString());
        log.addMessage('Batch job started at ' + System.now());
        log.addMessage('Job ID: ' + ctx.getJobId());

        return Database.getQueryLocator(qb.toString());
    }

    public override void execute(Database.BatchableContext ctx, List<sObject> scope) {
        try {
            List<Lead> lstLeads = (List<Lead>) scope;

            List<Database.LeadConvert> lstLeadConvert = new List<Database.LeadConvert>();
            try {
                for(Lead objLead : lstLeads) {
                    Database.LeadConvert objLeadConvert = new Database.LeadConvert();
                    objLeadConvert.setLeadId(objLead.Id);
                    objLeadConvert.setAccountId(objLead.RIO_Contact__r.AccountId);
                    objLeadConvert.setContactId(objLead.RIO_Contact__c);
                    objLeadConvert.setDoNotCreateOpportunity(true);
                    objLeadConvert.setConvertedStatus(convertStatus.MasterLabel);
                    lstLeadConvert.add(objLeadConvert);
                }
            } catch(Exception ex) {
                log.addError(ex.getMessage());
                system.debug(ex.getMessage() + '/' + ex.getStackTraceString());
            }
            if(!lstLeadConvert.isEmpty()) {
                List<Database.LeadConvertResult> lstLeadConvertResult = Database.convertLead(lstLeadConvert, false);
                for (Database.LeadConvertResult objLeadConvertResult : lstLeadConvertResult) {
                    if (!objLeadConvertResult.isSuccess()) {
                        Set<String> errorMessages = new Set<String>();
                        for (Database.Error objError : objLeadConvertResult.getErrors()) {
                            errorMessages.add(objError.getMessage());
                        }
                        log.addError(String.join(new List<String>(errorMessages), ';'));
                    }
                }
            }
        } catch (Exception ex) {
            log.addError(ex.getMessage());
            system.debug(ex.getMessage() + '/' + ex.getStackTraceString());
        }
    }

    public override void finish(Database.BatchableContext ctx) {
        try{
            log.addMessage('Batch job finished at' + System.now());
        }catch(Exception e){
        }finally {
            log.writeLog();
            runNextInSequence();
        }
    }
}