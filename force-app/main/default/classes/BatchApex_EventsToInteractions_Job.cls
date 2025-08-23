/*****************************************************************************
* @description     : From Event & TimeTrade_SF1__Meeting__c (Engageware Meeting),
*                    INSERTS CT_PE_Activity__c (Interactions) & CT_PE__Activity_Link__c (Interaction Links)
*                    Extensive logging for Interaction Link failures
* @author          : Anand Vijayakumar
* @group           : Default-namespace batch job
* @createdDate     : 07-14-2023
* @lastModifiedDate : 01-10-2024
* @testClass       : TEST_BatchApex_EventsToInteractions_Job
* Modifications Log
* Ver   Date         Author                               Modification
* 1.1   01-10-2024   Anand Vijayakumar(IF)                - Added map of EventIds => Set<Id> of contacts to ensure
*                                                         extraneous Contacts/Accounts aren't added to Interactions
****************************************************************************/

@JsonAccess(Serializable='always' Deserializable='always') //Allows CT_PE System Batches to handle running the class. Global required on all methods
global without sharing class BatchApex_EventsToInteractions_Job extends CT_PE.BatchApex_Base_Job implements Database.Stateful {
    private Datetime lastRun; //End time of last run
    public static Map<Id, Contact> mapUserIdInternalContact = new Map<Id, Contact>(); //Used to get internal Contact from User
    public static List<String> interactionLinkIds = new List<String>(); //Created Interaction LinkIds
    public static List<CT_PE__System_Event_Log_Data__c> eventLogData = new List<CT_PE__System_Event_Log_Data__c>(); //Begin logging vars
    public static List<ErrorObject> lstErrorObj = new List<ErrorObject>();
    public static List<CT_PE__Activity_Link__c> linksToInsert = new List<CT_PE__Activity_Link__c>(); //Links to attempt Insertion
    public Integer createdRecords; //Totals
    @TestVisible
    private CT_PE__System_Event_Log_Data__c testLog;

    global override Database.QueryLocator start(Database.BatchableContext bc) {
        initialize();
        if(log == null) {
            log = new CT_PE.EventLogger('BatchApex_EventsToInteractions_Job', 'Batch Apex');
            statistics = new BatchApex_Statistics();
            statistics.startTime = Datetime.now();
            log.addMessage('Started job at ' + statistics.startTime);
        }
        log.addMessage('Job Id: ' + bc.getJobId());

        Set<String> eventFields = new Set<String>();
        Schema.SObjectType targetType = Schema.getGlobalDescribe().get('Event');
        Map<String, Schema.SObjectField> fieldMap = targetType.getDescribe().fields.getMap();
        for(Schema.SObjectField field : fieldMap.values()) {
            eventFields.add(field.getDescribe().getName());
        }
        String eventQueryString = (
                'SELECT ' +
                        String.join(new List<String>(eventFields), ',') +
                        ', Account.Name, ' +
                        'TimeTrade_SF1__Meeting__r.TimeTrade_SF1__Description__c, ' +
                        'TimeTrade_SF1__Meeting__r.TimeTrade_SF1__Event_Owner_Email__c, ' +
                        'TimeTrade_SF1__Meeting__r.TimeTrade_SF1__Location__c, ' +
                        'TimeTrade_SF1__Meeting__r.TimeTrade_SF1__Meeting_Status__c, ' +
                        'TimeTrade_SF1__Meeting__r.TimeTrade_SF1__Notes__c, ' +
                        'TimeTrade_SF1__Meeting__r.TimeTrade_SF1__Scheduled__c, ' +
                        'TimeTrade_SF1__Meeting__r.TimeTrade_SF1__Web_Conference_Link__c, ' +
                        'TimeTrade_SF1__Meeting__r.TimeTrade_SF1__Web_Conference_Type__c, ' +
                        'TimeTrade_SF1__Meeting__r.TimeTrade_SF1__Subject__c, ' +
                        '(SELECT RelationId, Relation.Name FROM EventRelations) ' +
                'FROM Event ' +
                'WHERE EndDateTime < :lastRun ' +
                'AND TimeTrade_SF1__Meeting__c != NULL ' +
                'AND (NOT Subject LIKE \'%Canceled%\') ' +
                'AND Interaction__c = NULL'
        );

        log.addMessage('\n' + ' Query: ' + eventQueryString + '\n');
        return Database.getQueryLocator(eventQueryString);
    }

    /**
     * @description Constructs interaction objects from Event and TimeTrade Meeting__c. Updates Event to include link to new Interaction.
     * @param List<SObject> scope - queried records from QueryLocator.
     **/
    global override void execute(Database.BatchableContext info, List<SObject> scope) {
        statistics.sourceSize += scope.size();
        log.addMessage('Begin updates on: ' + scope + '\n');
        Map<String, Schema.RecordTypeInfo> mapInteractionRecordTypeInfo = new Map<String, RecordTypeInfo>(Schema.SObjectType.CT_PE__Activity__c.getRecordTypeInfosByDeveloperName());
        List<Event> events = (List<Event>)scope;

        Set<Id> ownerIds = new Set<Id>(); //For internal Contacts, if applicable
        Set<Id> contactIds = new Set<Id>(); //Houses all contact Ids for links
        Map<Id, Set<Id>> mapEventIdContacts = new Map<Id, Set<Id>>(); //Ensures data integrity
        for(Event event : events) { //Get any contacts and user records
            ownerIds.add(event.OwnerId);
            Set<Id> currentContacts = new Set<Id>();
            for(EventRelation relationObject : event.EventRelations) {
                String relationId = (String) relationObject.RelationId;
                if(relationId.left(3) == '003') {
                    contactIds.add(relationId);
                    currentContacts.add(relationId);
                }
            }
            mapEventIdContacts.put(event.Id, currentContacts);
        }

        if(!ownerIds.isEmpty()) {
            for(Contact con : [ //Get Internal Contacts
                    SELECT
                            Id,
                            Name,
                            Email,
                            CT_PE__Email_2__c,
                            CT_PE__Email_3__c,
                            CT_PE__Email_4__c,
                            CT_PE__Employee_User__c
                    FROM Contact
                    WHERE CT_PE__Employee_User__c IN :ownerIds
            ]) {
                mapUserIdInternalContact.put(con.CT_PE__Employee_User__c, con);
            }
        }

        List<CT_PE__Activity__c> interactionsToInsert = new List<CT_PE__Activity__c>(); //Interaction insertion
        Map<Id, CT_PE__Activity__c> mapInteractions = new Map<Id, CT_PE__Activity__c>(); //For updating Events after interactions insert

        for(Event currentEvent : events) { //new interaction creation
            if(currentEvent.Interaction__c == null) { //Only process Events w/o a linked Interaction
                String location = currentEvent.TimeTrade_SF1__Meeting__r.TimeTrade_SF1__Location__c;
                String ownerEmail = currentEvent.TimeTrade_SF1__Meeting__r.TimeTrade_SF1__Event_Owner_Email__c;
                CT_PE__Activity__c newInteraction = new CT_PE__Activity__c(
                        OwnerId = currentEvent.OwnerId,
                        Name = currentEvent.Subject,
                        CT_PE__Start_Date_Time__c = currentEvent.ActivityDateTime,
                        CT_PE__End_Date_Time__c = currentEvent.EndDateTime,
                        CT_PE__Description__c = currentEvent.Description,
                        CT_PE__Location__c = location,
                        Interaction_Sub_Type__c = 'Meeting (Video Conference)',
                        Interaction_Type_CPG__c = 'Event / Meeting',
                        Date_Indexed__c = currentEvent.ActivityDate,
                        RecordTypeId = mapInteractionRecordTypeInfo.get('Meeting').getRecordTypeId(),
                        CT_PE__Email_From__c = ownerEmail
                );
                mapInteractions.put(currentEvent.Id, newInteraction);
                interactionsToInsert.add(newInteraction);
            }
        }

        System.debug(interactionsToInsert);
        log.addMessage('Attempting to insert new Interactions: ' + interactionsToInsert.size());

        createdRecords = 0;
        List<Database.SaveResult> results = Database.insert(interactionsToInsert, false);
        List<String> interactionIds = new List<String>();
        for (Database.SaveResult sr : results) {
            if (sr.isSuccess()) {
                createdRecords++;
                interactionIds.add(sr.getId());
            } else {
                for(Database.Error err : sr.getErrors()) {
                    System.debug('*****EXCEPTION IN EXECUTE*****');
                    System.debug('[' + err + ']');
                    log.addError(
                            'Error inserting Interactions with Id: ' + sr.getId() + '\n' + err.getMessage(),
                            'Warning',
                            'BatchApex_EventsToInteractions_Job',
                            'execute'
                    );
                    mapInteractions.remove(sr.getId());
                }
            }
        }

        Map<Id, Contact> allContacts = new Map<Id, Contact>([SELECT Id, Email, CT_PE__Employee_User__c, AccountId FROM Contact WHERE Id IN :contactIds]);
        if(!interactionsToInsert.isEmpty()) { //Create links for interactions
            createInteractionLinks(events, mapInteractions, allContacts, mapEventIdContacts);
        }

        for(Event event : events) { //Track new interaction on old event, to minimize future jobs' scope.
            CT_PE__Activity__c interaction = mapInteractions.get(event.Id);
            if(event.IsChild) { //Skip children, as they cause failures.
                continue;
            }
            if(interaction != null) {
                event.Interaction__c = interaction.Id;
            }
        }
        update events;

        statistics.updatedRecords = createdRecords;
        log.addMessage('Newly created Interaction Ids: ' + String.join(interactionIds, ', '));
        log.addMessage('Newly created Interaction Link Ids: ' + String.join(interactionLinkIds, ', '));
        if(!eventLogData.isEmpty()) {
            storeErrorData(lstErrorObj, linksToInsert);
            Database.insert(eventLogData, AccessLevel.SYSTEM_MODE);
        }
    }

    /**
     * @description stores previous run time and updates logs.
     **/
    global override void finish(Database.BatchableContext context) {
        lastRun = Datetime.now();
        try {
            statistics.endTime = Datetime.now();
        } catch (Exception e) {
            log.addError('Exception: ' + e.getMessage() + ' [ line ' + e.getLineNumber() + ' ]\r\n', 'Alert', 'BatchApex_EventsToInteractions_Job', 'Finish');
        } finally {
            log.addMessage('\n ' + 'Interactions/Links created : [' + statistics.updatedRecords + ']');
            log.addMessage('Finished job at ' + statistics.endTime);
            log.writeLog();
            runNextInSequence();
        }
    }

    /**
     * @param lstEvents List<Event> queried recordLocator events
     * @param interactions  Map<Id, CT_PE__Activity__c>  Interactions that need links
     * @param contacts  Map<Id, Contact> All contacts, accounts that need links created. Referntial integrity by mapContactsByEvent
     */
    global void createInteractionLinks(List<Event> lstEvents, Map<Id, CT_PE__Activity__c> interactions, Map<Id, Contact> contacts, Map<Id, Set<Id>> mapContactsByEvent) {
        Set<CT_PE__Activity_Link__c> ownerLinks = new Set<CT_PE__Activity_Link__c>();
        if(!interactions.isEmpty()) {
            for(Event event : lstEvents) {
                Contact internalContact = mapUserIdInternalContact?.get(event.OwnerId);
                CT_PE__Activity__c interaction = interactions?.get(event.Id);
                Set<Id> eventContacts = mapContactsByEvent?.get(event.Id);
                if(interaction != null && eventContacts != null) {
                    if(internalContact != null) {
                        CT_PE__Activity_Link__c ownerLink = new CT_PE__Activity_Link__c(
                                CT_PE__Employee__c = internalContact.Id,
                                CT_PE__Activity__c = interaction.Id
                        );
                        ownerLinks.add(ownerLink);
                    }
                    Set<Id> accountIds = new Set<Id>();
                    for(Contact con : contacts.values()) {
                        if(eventContacts.contains(con.Id)) {
                            accountIds.add(con.AccountId);
                            if(con.CT_PE__Employee_User__c != null) {
                                CT_PE__Activity_Link__c employeeLink = new CT_PE__Activity_Link__c(
                                        CT_PE__Employee__c = con.Id,
                                        CT_PE__Activity__c = interaction.Id
                                );
                                linksToInsert.add(employeeLink);
                            } else {
                                CT_PE__Activity_Link__c contactLink = new CT_PE__Activity_Link__c(
                                        CT_PE__Contact__c = con.Id,
                                        CT_PE__Activity__c = interaction.Id
                                );
                                linksToInsert.add(contactLink);
                            }
                        }
                    }
                    if(!accountIds.isEmpty()) {
                        for(Id accId : accountIds) {
                            CT_PE__Activity_Link__c accountLink = new CT_PE__Activity_Link__c(
                                    CT_PE__Account__c = accId,
                                    CT_PE__Activity__c = interaction.Id
                            );
                            linksToInsert.add(accountLink);
                        }
                    }
                }
            }
        }
        if(!ownerLinks.isEmpty()) {
            linksToInsert.addAll(ownerLinks);
        }

        System.debug(linksToInsert);
        log.addMessage('Attempting to insert new InteractionLinks: ' + linksToInsert.size());
        List<Database.SaveResult> linkResults = Database.insert(linksToInsert, false);
        List<String> interactionLinkIds = new List<String>();
        for (Database.SaveResult sr : linkResults) {
            if (sr.isSuccess()) {
                createdRecords++;
                interactionLinkIds.add(sr.getId());
            } else {
                for(Database.Error err : sr.getErrors()) {
                    System.debug('*****EXCEPTION IN EXECUTE*****');
                    System.debug('[' + err + ']');
                    System.debug('[' + sr.getId() + ']');
                    ErrorObject errorObj = new ErrorObject();
                    errorObj.addException(err.getMessage());
                    errorObj.addStatusCode(JSON.serialize(err.getStatusCode()));
                    errorObj.setId(sr.getId());
                    lstErrorObj.add(errorObj);
                }
                storeErrorData(lstErrorObj, linksToInsert);
            }
        }
    }

    @TestVisible
    private void storeErrorData(List<ErrorObject> lstErrors, List<CT_PE__Activity_Link__c> linkErrors) {
        for(Integer i=0; i<lstErrors.size(); i++) {
            ErrorObject errorObj = lstErrors.get(i);
            CT_PE__Activity_Link__c linkError = linkErrors.get(i);
            CT_PE__System_Event_Log_Data__c data = new CT_PE__System_Event_Log_Data__c(
                    CT_PE__Status__c = 'Pending',
                    CT_PE__Error_Message__c = errorObj.exceptionDescription,
                    CT_PE__Target_Object__c = 'CT_PE__Activity_Link__c',
                    CT_PE__Parent_Id__c = linkError.CT_PE__Activity__c
            );
            if(!Test.isRunningTest()) {
                data.CT_PE__System_Event_Log__c = log.log.Id;
            }
            eventLogData.add(data);
        }
    }

    public class ErrorObject {
        private String exceptionDescription { get; set; }
        private String statusCode { get; set; }
        private String saveResultId { get; set; }

        public void addException(String e) {
            this.exceptionDescription = e;
        }
        public void addStatusCode(String statusCode) {
            this.statusCode = statusCode;
        }
        public void setId (String s) {
            this.saveResultId = s;
        }
    }

}