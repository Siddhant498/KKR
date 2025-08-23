@JsonAccess(serializable='always' deserializable='always')
global with sharing class BatchApex_ProcessInstance_Rollup extends CT_PE.BatchApex_Base_Job implements Database.Stateful {
    private CT_PE__System_Batch_Job__c  SystemBatchJobSetting = null;
    private Map<String,Object> jobParameters = null;
    private EventLogWrapper logWrapper {get; set;}

    global override Database.QueryLocator start(Database.BatchableContext BC) {
        initialize();
        system.debug('SystemBatchJobSetting: ' + SystemBatchJobSetting);
        DateTime lastQueryDate = SystemBatchJobSetting.CT_PE__Last_Query_Date_Time__c;
        system.debug('lastQueryDate: ' + lastQueryDate);

        Set<Id> setDealDocumentIds = new Set<Id>();
        for (Deal_Document__c dd : [select Id from Deal_Document__c where (Approval_Status__c = 'Pending' or Approval_Status__c = 'Rejected') and LastModifiedDate = LAST_N_DAYS:365]) {
            setDealDocumentIds.add(dd.Id);
        }

        String sQuery = 'SELECT Id, TargetObjectId FROM ProcessInstance WHERE TargetObjectId in :setDealDocumentIds';

        return Database.getQueryLocator(sQuery);
    }

    global override void execute(Database.BatchableContext BC, List<sObject> scope) {
        List<ProcessInstance> lstProcessInstances = (List<ProcessInstance>)scope;
        Set<Id> setProcessInstanceIds = new Set<Id>();
        system.debug('lstProcessInstances: ' + lstProcessInstances);
        for (ProcessInstance pi : lstProcessInstances) {
            setProcessInstanceIds.add(pi.Id);
        }
		
        Map<Id, ProcessInstanceStep> mapProcessInstanceId_ApprovedStep = new Map<Id, ProcessInstanceStep>();
        Map<Id, Set<String>> mapProcessInstanceId_ApprovedStepActors = new Map<Id, Set<String>>();
        Map<Id, Set<String>> mapProcessInstanceId_ApprovedAmericaStepActors = new Map<Id, Set<String>>();
        Map<Id, Set<String>> mapProcessInstanceId_RejectedStepActors = new Map<Id, Set<String>>();
        Map<Id, Set<String>> mapProcessInstanceId_NotApprovedStepActors = new Map<Id, Set<String>>();
        Map<Id, List<String>> mapProcessInstanceId_LatestComments = new Map<Id, List<String>>();
        Set<Id> setApprovedNodeIds = new Set<Id>();

        List<ProcessInstanceStep> lstProcessInstanceSteps = [select Id, OriginalActor.FirstName, OriginalActor.LastName, StepNodeId, OriginalActor.Name, StepStatus, ProcessInstanceId, Comments FROM ProcessInstanceStep WHERE ProcessInstanceId IN :setProcessInstanceIds and ActorId != null and (StepStatus = 'Approved' OR StepStatus = 'Rejected') ORDER BY CreatedDate ASC];


        for (ProcessInstanceStep piStep : lstProcessInstanceSteps) {
            if (piStep.StepStatus == 'Approved') {
                setApprovedNodeIds.add(piStep.StepNodeId);
            }
        }

        Set<Id> setRECICApprovalNodes = new Set<Id>();
        for (ProcessNode node : [SELECT Id from ProcessNode where Id in :setApprovedNodeIds AND (DeveloperName='REC_IC_Approval' OR DeveloperName='EMEA_REC_IC_Approval') ]) {
            setRECICApprovalNodes.add(node.Id);
        }


        Map<id, Integer> mapApprovedNodeCount = new Map<Id, Integer>();
        for (ProcessInstanceStep piStep : lstProcessInstanceSteps) {
            if (piStep.StepStatus == 'Approved') {
                if (mapApprovedNodeCount.get(piStep.ProcessInstanceId) == null){
                    mapApprovedNodeCount.put(piStep.ProcessInstanceId, 0);
                }
                if (setRECICApprovalNodes.contains(piStep.StepNodeId)) {
                    mapApprovedNodeCount.put(piStep.ProcessInstanceId, mapApprovedNodeCount.get(piStep.ProcessInstanceId)+1);
                }
                if (mapProcessInstanceId_ApprovedStep.get(piStep.ProcessInstanceId) == null) {
                    mapProcessInstanceId_ApprovedStep.put(piStep.ProcessInstanceId, piStep);
                }
                if (mapProcessInstanceId_ApprovedStepActors.get(piStep.ProcessInstanceId) == null) {
                    mapProcessInstanceId_ApprovedStepActors.put(piStep.ProcessInstanceId, new Set<String>());
                }
                mapProcessInstanceId_ApprovedStepActors.get(piStep.ProcessInstanceId).add(piStep.OriginalActor.Name);
            } else {
                if (mapProcessInstanceId_RejectedStepActors.get(piStep.ProcessInstanceId) == null) {
                    mapProcessInstanceId_RejectedStepActors.put(piStep.ProcessInstanceId, new Set<String>());
                }
                mapProcessInstanceId_RejectedStepActors.get(piStep.ProcessInstanceId).add(piStep.OriginalActor.Name);
            }
            
            

            system.debug('before mapProcessInstanceId_LatestComments: ' + mapProcessInstanceId_LatestComments.get(piStep.ProcessInstanceId));
            if (mapProcessInstanceId_LatestComments.get(piStep.ProcessInstanceId) == null) {
                mapProcessInstanceId_LatestComments.put(piStep.ProcessInstanceId, new List<String>());
            }
            if (String.isNotBlank(piStep.Comments)) {
                mapProcessInstanceId_LatestComments.get(piStep.ProcessInstanceId).add(piStep.OriginalActor.Name + ': ' + piStep.Comments);
            }
            system.debug('after mapProcessInstanceId_LatestComments: ' + mapProcessInstanceId_LatestComments.get(piStep.ProcessInstanceId));
        }
        
        for (ProcessInstanceWorkItem piStep : [select Id, OriginalActor.FirstName, OriginalActor.LastName, OriginalActor.Name, ProcessInstanceId FROM ProcessInstanceWorkItem WHERE ProcessInstanceId IN :setProcessInstanceIds and ActorId != null ORDER BY CreatedDate DESC]) {
            if (mapProcessInstanceId_NotApprovedStepActors.get(piStep.ProcessInstanceId) == null) {
                mapProcessInstanceId_NotApprovedStepActors.put(piStep.ProcessInstanceId, new Set<String>());
            }
            mapProcessInstanceId_NotApprovedStepActors.get(piStep.ProcessInstanceId).add(piStep.OriginalActor.Name);
        }
        
        

        system.debug('mapProcessInstanceId_ApprovedStep: ' + mapProcessInstanceId_ApprovedStep);
        system.debug('mapProcessInstanceId_NotApprovedStep: ' + mapProcessInstanceId_NotApprovedStepActors);

        Set<Id> setDealDocumentIds = new Set<Id>();
        Map<Id, String> mapDealDocumentId_LatestComment = new Map<Id, String>();
        for (ProcessInstance pi : lstProcessInstances) {
            setDealDocumentIds.add(pi.TargetObjectId);
            if (mapProcessInstanceId_LatestComments.get(pi.Id) != null) {
                mapDealDocumentId_LatestComment.put(pi.TargetObjectId, String.join(mapProcessInstanceId_LatestComments.get(pi.Id), '\n'));
            }
        }
        
        //mir - update links
        Map<Id, List<ProcessInstanceWorkItem>> mapProcessInstanceId_Links = new Map<Id, List<ProcessInstanceWorkItem>>();
        for (ProcessInstanceWorkitem workitem : [SELECT Id, ProcessInstance.TargetObjectId, ActorId, Actor.Name FROM ProcessInstanceWorkItem WHERE ProcessInstance.TargetObjectId in :setDealDocumentIds order by Actor.Name]) {
            if (mapProcessInstanceId_Links.get(workitem.ProcessInstance.TargetObjectId) == null)
                mapProcessInstanceId_Links.put(workitem.ProcessInstance.TargetObjectId, new List<ProcessInstanceWorkItem>());
            mapProcessInstanceId_Links.get(workitem.ProcessInstance.TargetObjectId).add(workitem);
        }
        String baseUrl = URL.getOrgDomainUrl().toExternalForm();
		String mobileUrl = 'salesforce1://sObject/';
        String mobileUrl2 = '/view';
        
        system.debug('mapProcessInstanceId_Links: ' + mapProcessInstanceId_Links);
        
        Map<Id, Deal_Document__c> mapDealDocuments = new Map<Id, Deal_Document__c>([select Id, Name, Europe_Deal__c, Most_Recent_Approver__c, Approved_By__c, Rejected_By__c, Awaiting_Response_From__c, Latest_Comments__c, User_Approval_URL__c from Deal_Document__c where Id in :setDealDocumentIds]);

        List<Deal_Document__c> lstDealDocumentsToUpdate = new List<Deal_Document__c>();
        Set<Id> setAddedDealDocumentIds = new Set<Id>();
        for (ProcessInstance pi : lstProcessInstances) {
            Deal_Document__c dd = mapDealDocuments.get(pi.TargetObjectId);
            if (dd != null && setAddedDealDocumentIds.add(dd.Id)) {
                boolean needsUpdate = false;
                if (mapProcessInstanceId_ApprovedStep.get(pi.Id) != null) {
                    if (dd.Most_Recent_Approver__c != mapProcessInstanceId_ApprovedStep.get(pi.Id).OriginalActor.Name) {
                        dd.Most_Recent_Approver__c = mapProcessInstanceId_ApprovedStep.get(pi.Id).OriginalActor.Name;
                        needsUpdate = true;
                    }
                }
                if (mapProcessInstanceId_Links.get(dd.Id) != null){
                    List<String> lstLinks = new List<String>();
                    List<ProcessInstanceWorkItem> workitems = mapProcessInstanceId_Links.get(dd.Id);
                    for (ProcessInstanceWorkItem workitem : workitems) {
                    	String mobileLink = EncodingUtil.urlEncode(mobileUrl + workitem.Id + mobileUrl2, 'UTF-8');
                    	lstLinks.add(workitem.Actor.Name + '<a href="'+ baseUrl + '/' +workitem.Id + '"> (Link to Approve)</a>');
                        System.debug('Work Item Actor Name ==== ' + workitem.Actor.Name + ' and Link is ' + workitem.Id);
                    }
                    if (dd.User_Approval_URL__c != String.join(lstLinks, '<br/>')) {
                        dd.User_Approval_URL__c = String.join(lstLinks, '<br/>');
                        needsUpdate = true;
                    }
                }
                if (mapProcessInstanceId_ApprovedStepActors.get(pi.Id) != null) {
                    List<String> lstApprovers = new List<String>();
                    lstApprovers.addAll(mapProcessInstanceId_ApprovedStepActors.get(pi.Id));
                    lstApprovers.sort();
                    if (dd.Approved_By__c != String.join(lstApprovers, ', ')) {
                        dd.Approved_By__c = String.join(lstApprovers, ', ');
                        needsUpdate = true;
                        if (mapApprovedNodeCount.get(pi.Id) != null) {
                            dd.Approval_Count__c = mapApprovedNodeCount.get(pi.Id);
                        } else {
                            dd.Approval_Count__c = 0;
                        }

                        System.debug('Approval Count for ' + dd.Name + ' Approvers is =====' + dd.Approval_Count__c);
                    }
                }
                if (mapProcessInstanceId_RejectedStepActors.get(pi.Id) != null) {
                    List<String> lstRejectors = new List<String>();
                    lstRejectors.addAll(mapProcessInstanceId_RejectedStepActors.get(pi.Id));
                    lstRejectors.sort();
                    if (dd.Rejected_By__c != String.join(lstRejectors, ', ')) {
                        dd.Rejected_By__c = String.join(lstRejectors, ', ');
                        needsUpdate = true;
                    }
                }
                if (mapProcessInstanceId_NotApprovedStepActors.get(pi.Id) != null) {
                    List<String> lstActors = new List<String>();
                    lstActors.addAll(mapProcessInstanceId_NotApprovedStepActors.get(pi.Id));
                    lstActors.sort();
                    if (dd.Awaiting_Response_From__c != String.join(lstActors, ', ')) {
                        dd.Awaiting_Response_From__c = String.join(lstActors, ', ');
                        needsUpdate = true;
                    } else if (lstActors.size() == 0) {
                        dd.Awaiting_Response_From__c = null;
                        needsUpdate = true;
                    }
                }
                system.debug('mapDealDocumentId_LatestComment.get(dd.Id): ' + mapDealDocumentId_LatestComment.get(dd.Id));
                if (mapDealDocumentId_LatestComment.get(dd.Id) != null &&
                        dd.Latest_Comments__c != mapDealDocumentId_LatestComment.get(dd.Id)) {
                    system.debug('Latest_Comments__c1: ' + dd.Latest_Comments__c);

                    dd.Latest_Comments__c = mapDealDocumentId_LatestComment.get(dd.Id);

                    system.debug('Latest_Comments__c2: ' + dd.Latest_Comments__c);
                    needsUpdate = true;
                }
                if (needsUpdate) {
                    lstDealDocumentsToUpdate.add(dd);
                }
            }
        }

        system.debug('lstDealDocumentsToUpdate: ' + lstDealDocumentsToUpdate);
        update lstDealDocumentsToUpdate;
    }

    global override void finish(Database.BatchableContext BC){
        SystemBatchJobSetting.CT_PE__Last_Query_Date_Time__c = System.now();
        update SystemBatchJobSetting;
    }

    private void initialize() {
        logWrapper = new EventLogWrapper();

        logWrapper.addDescriptionLine('=== start ===');
        logWrapper.addDescriptionLine('Start Time: ' + Datetime.now());

        system.debug('SystemBatchJobName: ' + SystemBatchJobName);

        // GET SETTING
        List<CT_PE__System_Batch_Job__c> systemBatchJob = [
                SELECT Id, Name, CT_PE__Job_Parameters__c, CT_PE__Active__c, CT_PE__Apex_Class__c, CT_PE__Last_Query_Date_Time__c, CT_PE__Frequency_Minutes__c, CT_PE__Next_Run__c,
                        CT_PE__Last_Trigger_Id__c, CT_PE__Query_Where_Clause__c, CT_PE__Related_Query_Where_Clause__c, CT_PE__Batch_Iterator_Type__c, CT_PE__Scope_Size__c
                FROM CT_PE__System_Batch_Job__c
                WHERE CT_PE__Active__c = true AND Name =: SystemBatchJobName
                LIMIT 1
        ];
        if (systemBatchJob.size() > 0) {
            SystemBatchJobSetting = systemBatchJob.get(0);

            if(!String.isBlank(SystemBatchJobSetting.CT_PE__Job_Parameters__c)){
                try {
                    jobParameters = (Map<String, Object>) JSON.deserializeUntyped(SystemBatchJobSetting.CT_PE__Job_Parameters__c);
                } catch (Exception e) {
                    system.debug('Failed to parse job prams: ' + e);
                }
            }
        } else {
            system.debug('No System Batch Job Found');
        }

        // SETUP STATISTICS
        //Statistics = new BatchApex_Statistics();

        // SETUP EVENT LOG
        //EventLog = new BatchApex_EventLog(SystemBatchJobSetting);

    }

    private class EventLogWrapper {
        private Map<String,String> params {get; set;}
        private String description {get; set;}
        private String exceptionDescription {get; set;}

        public EventLogWrapper() {
            params = new Map<String,String>();
            description = '';
            exceptionDescription = '';
        }

        public void addDescriptionLine(String value) {
            description += value + '\n';
        }

        /*public void addException(Exception e) {
            exceptionDescription += '[line ' + e.getLineNumber() + '] : ' + e.getMessage() + '\n';
            exceptionDescription += e.getStackTraceString() + '\n';
            exceptionDescription += e.getTypeName() + '\n';
            exceptionDescription += e.getCause() + '\n';
        }

        public void writeLog() {
            if (description.length() >= 32768) description = description.substring(0, 32767);

            CT_PE__System_Event_Log__c eventLog = new CT_PE__System_Event_Log__c(
                    CT_PE__Source_Type__c = 'Batch Apex',
                    CT_PE__Source_Name__c = 'BatchApex_RemoveExDealTeams_Job',
                    CT_PE__Event_Description__c = description,
                    CT_PE__Source_Parameters__c = params + ''
            );
            if (String.isNotEmpty(exceptionDescription)) {
                eventLog.CT_PE__Exception_Occured__c = true;
                eventLog.CT_PE__Exception_Description__c = exceptionDescription;
            }
            CT_UI.Common_Database.secureInsert2(eventLog);
        }*/
    }

}