/*****************************************************************************
* @description     : Test class - BatchApex_EventsToInteractions_Job
* @author          : Anand Vijayakumar
* @group           : Default-namespace batch job
* @createdDate     : 07-14-2023
* @lastModifiedDate : 08-10-2023
****************************************************************************/

@IsTest
public with sharing class TEST_BatchApex_EventsToInteractions_Job {

    @TestSetup
    static void setup() {
        RecordType companyRecordType = [SELECT Id FROM RecordType WHERE SobjectType = 'Account' AND Name = 'CKA'][0];
        Id internalContactRTId = [SELECT Id FROM RecordType WHERE SobjectType = 'Contact' AND Name = 'Internal Contact' LIMIT 1].Id;
        Map<String, Schema.RecordTypeInfo> mapInteractionRecordTypeInfo = new Map<String, RecordTypeInfo>(Schema.SObjectType.CT_PE__Activity__c.getRecordTypeInfosByDeveloperName());

        Account acc = new Account(
                Name = 'Batch EventsToInteractions Test Acc',
                RecordTypeId = companyRecordType.Id
        );
        insert acc;

        Contact contact = new Contact(
                Contact_Id__c = '88428941',
                AccountId = acc.Id,
                LastName = 'CPG',
                FirstName = 'Internal Contact',
                Email = 'invalid@invalid.invalid',
                CT_PE__Employee_User__c = UserInfo.getUserId(),
                RecordTypeId = internalContactRTId
        );
        Contact contact1 = new Contact(
                Contact_Id__c = '884289411',
                AccountId = acc.Id,
                LastName = 'CPG2',
                FirstName = 'Internal Contact2',
                Email = 'invalid2@invalid.invalid'
        );
        insert new List<Contact>{contact, contact1};

        TimeTrade_SF1__Invitation__c invitation = new TimeTrade_SF1__Invitation__c();
        insert invitation;

        TimeTrade_SF1__Meeting__c meeting = new TimeTrade_SF1__Meeting__c(
                TimeTrade_SF1__Invitation__c = invitation.Id,
                TimeTrade_SF1__Description__c = 'Test meeting',
                TimeTrade_SF1__Event_Owner_Email__c = 'invalid@kkr.com.invalid',
                TimeTrade_SF1__Location__c = 'Zoom',
                TimeTrade_SF1__Meeting_Status__c = 'Completed',
                TimeTrade_SF1__Scheduled__c = true,
                TimeTrade_SF1__Web_Conference_Link__c = 'https://kkr.zoom.us/j/99121284312?pwd=TWNHOENvSzNDaWV0K2lwNkR3Ykd3QT09'
        );
        TimeTrade_SF1__Meeting__c meeting1 = new TimeTrade_SF1__Meeting__c(
                TimeTrade_SF1__Invitation__c = invitation.Id,
                TimeTrade_SF1__Description__c = 'Test meeting',
                TimeTrade_SF1__Event_Owner_Email__c = 'invalid@kkr.com.invalid',
                TimeTrade_SF1__Location__c = 'Zoom',
                TimeTrade_SF1__Meeting_Status__c = 'Canceled',
                TimeTrade_SF1__Scheduled__c = false,
                TimeTrade_SF1__Web_Conference_Link__c = 'https://kkr.zoom.us/j/99121284312?pwd=TWNHOENvSzNDaWV0K2lwNkR3Ykd3QT09'
        );
        insert new List<TimeTrade_SF1__Meeting__c>{meeting, meeting1};

        Event event = new Event(
                TimeTrade_SF1__Meeting__c = meeting.Id,
                Subject = 'Time with Lily',
                DurationInMinutes = 30,
                ActivityDateTime = Datetime.now()-.5
        );

        Event event1 =  new Event(
                TimeTrade_SF1__Meeting__c = meeting1.Id,
                Subject = 'Time with Lily',
                DurationInMinutes = 30,
                ActivityDateTime = Datetime.now()-.5
        );
        Event event2 =  new Event(
                TimeTrade_SF1__Meeting__c = meeting1.Id,
                Subject = 'Undeletable',
                DurationInMinutes = 30,
                ActivityDateTime = Datetime.now()-.5
        );
        insert new List<Event>{event, event1, event2};

        EventRelation relation = new EventRelation(
                RelationId = contact.Id,
                EventId = event.Id
        );
        insert relation;

        CT_PE__Activity__c interaction = new CT_PE__Activity__c(
                OwnerId = UserInfo.getUserId(),
                Name = 'MeepMeep',
                CT_PE__Start_Date_Time__c = System.now(),
                CT_PE__End_Date_Time__c = System.now() + 1,
                Interaction_Sub_Type__c = 'Meeting (Video Conference)',
                Interaction_Type_CPG__c = 'Event / Meeting',
                RecordTypeId = mapInteractionRecordTypeInfo.get('Meeting').getRecordTypeId()
        );
        insert interaction;
        CT_PE__Activity_Link__c link = new CT_PE__Activity_Link__c(
                CT_PE__Contact__c = contact1.Id,
                CT_PE__Activity__c = interaction.Id
        );
        link.addError('Error Test');
        insert link;
    }

    @IsTest
    private static void testInteractionsCreation() {
        System.Test.startTest();
        Database.executeBatch(new BatchApex_EventsToInteractions_Job());
        System.Test.stopTest();

        Assert.areEqual(3, [SELECT Id FROM CT_PE__Activity__c WHERE CT_PE__Location__c = 'Zoom'].size(), '3 new Interactions created.');
    }

    @IsTest
    private static void testError() {
        List<Event> events = [SELECT Id FROM Event WHERE Subject = 'Undeletable'];
        List<Event> updatedEvents = new List<Event>();
        for(Event event : events) {
            event.addError('undeletable');
            updatedEvents.add(event);
        }
        update updatedEvents;

        System.Test.startTest();
        Database.executeBatch(new BatchApex_EventsToInteractions_Job());
        System.Test.stopTest();

        Assert.areEqual(1, [SELECT Id FROM CT_PE__Activity__c WHERE Name = 'Undeletable'].size(), '1 Interaction found');
    }

    @IsTest
    private static void testInteractionLinks() {
        System.Test.startTest();
        Database.executeBatch(new BatchApex_EventsToInteractions_Job());
        System.Test.stopTest();
        Map<Id, CT_PE__Activity__c> interactions = new Map<Id, CT_PE__Activity__c>([SELECT Id FROM CT_PE__Activity__c WHERE CT_PE__Location__c = 'Zoom']);

        Assert.areEqual(4, [SELECT Id FROM CT_PE__Activity_Link__c WHERE CT_PE__Activity__c IN :interactions.keySet()].size(), '4 Links created');
    }

    @IsTest
    private static void testInteractionLinkErrors() {
        List<CT_PE__Activity_Link__c> links = [SELECT Id, CT_PE__Activity__c FROM CT_PE__Activity_Link__c LIMIT 2];
        System.Test.startTest();
        BatchApex_EventsToInteractions_Job batch = new BatchApex_EventsToInteractions_Job();
        CT_PE__System_Event_Log_Data__c log = new CT_PE__System_Event_Log_Data__c();
        BatchApex_EventsToInteractions_Job.ErrorObject errorObj = new BatchApex_EventsToInteractions_Job.ErrorObject();
        errorObj.addException('blah');
        List<BatchApex_EventsToInteractions_Job.ErrorObject> errors = new List<BatchApex_EventsToInteractions_Job.ErrorObject>{errorObj};
        batch.storeErrorData(errors, links);
        System.Test.stopTest();
    }

    @IsTest
    private static void testSchedule() {

        System.Test.startTest();
        String CRON_EXP = '0 0 11 1/1 * ? *';
        BatchSchedule_EventsToInteractions_Job scheduled = new BatchSchedule_EventsToInteractions_Job();
        System.schedule('Daily Batch Events to Interactions', CRON_EXP, scheduled);
        System.Test.stopTest();

        Assert.areEqual(1, [SELECT Id FROM AsyncApexJob WHERE JobType IN ('BatchApexWorker', 'ScheduledApex') AND ApexClass.Name = 'BatchSchedule_EventsToInteractions_Job'].size(), '1 job scheduled');
    }

}