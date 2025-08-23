import { LightningElement, api, wire } from 'lwc';
import getActivities from '@salesforce/apex/KcsActivityTabsController.getActivities';
import { subscribe, MessageContext } from 'lightning/messageService'; // KS1-4300 Changes
import Interaction_Refresh from '@salesforce/messageChannel/InteractionRefresh__c'; // KS1-4300 Changes
//import { getRecordId } from 'lightning/uiRecordApi';

const TODAY = new Date().toISOString().split('T')[0];
const DEFAULT_LIMIT = 10; // Number of records to load initially
const LOAD_MORE_LIMIT = 10; // Number of additional records to load per "Load More" click


export default class KcsActivityTabs extends LightningElement {
    @api recordId;
    activeTab = 'Interactions';

    upcomingEvents = [];
    pastEvents = [];
    upcomingTasks = [];
    pastTasks = [];
    pastEmails = [];
    //rowLimit = DEFAULT_LIMIT;
    upcomingEventsRowLimit = DEFAULT_LIMIT;
    pastEventsRowLimit = DEFAULT_LIMIT;
    upcomingTasksRowLimit = DEFAULT_LIMIT;
    pastTasksRowLimit = DEFAULT_LIMIT;
    pastEmailsRowLimit = DEFAULT_LIMIT;

    isLoading = false;
    showUpcomingEvents = false;
    showPastEvents = false; 
    showUpcomingTasks = false; 
    showLPastTasks = false;  
    showPastEmails = false;
    subscription // KS1-4300 Changes

    /*@wire(getActivities, { recordId: '$recordId', today: TODAY, rowLimit: '$rowLimit' })
    wiredActivities({ error, data }) {
        if (data) {
            console.log('Wrapper result: ', data);
            this.upcomingEvents = data.upcomingEvents;
            this.pastEvents = data.pastEvents;
            this.upcomingTasks = data.upcomingTasks;
            this.pastTasks = data.pastTasks;
            this.pastEmails = data.pastEmails;
            this.showUpcomingEvents = data.upcomingEvents.length === this.rowLimit;
            this.showPastEvents = data.pastEvents.length === this.rowLimit;
            this.showUpcomingTasks = data.upcomingTasks.length === this.rowLimit;
            this.showPastTasks = data.pastTasks.length === this.rowLimit;
            this.showPastEmails = data.pastEmails.length === this.rowLimit;


        } else if (error) {
            console.error(error);
        }
        this.isLoading = false;
    }*/
   // KS1-4300 Changes - Start
    @wire(MessageContext)
    messageContext;
    
    connectedCallback() {
        this.subscribeToMessage(); 
    }
    // KS1-4300 Changes - End

    @wire(getActivities, { recordId: '$recordId', today: TODAY, rowLimit: '$upcomingEventsRowLimit' })
    wiredUpcomingEvents({ error, data }) {
        if (data) {
            console.log('upcomingEvents result: ', data);
            this.upcomingEvents = data.upcomingEvents.map(Activity => {
                return {
                    ...Activity,
                    activityLink: `/lightning/r/KCS_Activity__c/${Activity.Activity_Extension__c}/view` // KS1-4300 Changes
                };
            });;
            //this.upcomingEvents = data.upcomingEvents;
            this.showUpcomingEvents = data.upcomingEvents.length === this.upcomingEventsRowLimit;
        } else if (error) {
            console.error(error);
        }
        this.isLoading = false;
    }

    @wire(getActivities, { recordId: '$recordId', today: TODAY, rowLimit: '$pastEventsRowLimit' })
    wiredPastEvents({ error, data }) {
        if (data) {
            console.log('pastEvents result  : ', data);
            this.pastEvents = data.pastEvents.map(Activity => {
                return {
                    ...Activity,
                    activityLink: `/lightning/r/KCS_Activity__c/${Activity.Activity_Extension__c}/view` // KS1-4300 Changes
                };
            });;
            //this.pastEvents = data.pastEvents;
            this.showPastEvents = data.pastEvents.length === this.pastEventsRowLimit;
        } else if (error) {
            console.error(error);
        }
        this.isLoading = false;
    }

    @wire(getActivities, { recordId: '$recordId', today: TODAY, rowLimit: '$upcomingTasksRowLimit' })
    wiredUpcomingTasks({ error, data }) {
        if (data) {
            console.log('upcomingTasks result: ', data);
            this.upcomingTasks = data.upcomingTasks.map(Activity => {
                return {
                    ...Activity,
                    activityLink: `/lightning/r/Task/${Activity.Id}/view`
                };
            });;
            //this.upcomingTasks = data.upcomingTasks;
            this.showUpcomingTasks = data.upcomingTasks.length === this.upcomingTasksRowLimit;
        } else if (error) {
            console.error(error);
        }
        this.isLoading = false;
    }

    @wire(getActivities, { recordId: '$recordId', today: TODAY, rowLimit: '$pastTasksRowLimit' })
    wiredPastTasks({ error, data }) {
        if (data) {
            console.log('PastTasks result: ', data);
            this.pastTasks = data.pastTasks.map(Activity => {
                return {
                    ...Activity,
                    activityLink: `/lightning/r/Task/${Activity.Id}/view`
                };
            });;
            //this.pastTasks = data.pastTasks;
            this.showPastTasks = data.pastTasks.length === this.pastTasksRowLimit;
        } else if (error) {
            console.error(error);
        }
        this.isLoading = false;
    }

    @wire(getActivities, { recordId: '$recordId', today: TODAY, rowLimit: '$pastEmailsRowLimit' })
    wiredPastEmails({ error, data }) {
        if (data) {
            console.log('pastEmails result: ', data);
            this.pastEmails = data.pastEmails.map(Activity => {
                return {
                    ...Activity,
                    activityLink: `/lightning/r/EmailMessage/${Activity.Id}/view`
                };
            });;
            //this.pastEmails = data.pastEmails;
            this.showPastEmails = data.pastEmails.length === this.pastEmailsRowLimit;
        } else if (error) {
            console.error(error);
        }
        this.isLoading = false;
    }

// Similar adjustments for other @wire methods (pastEvents, upcomingTasks, pastTasks, pastEmails)


   /* handleTabChange(event) {
        this.activeTab = event.target.value;
        console.log('Active Tab', this.activeTab);
    }*/

   /* loadMoreEvents() {
        this.isLoading = true;
        this.rowLimit += LOAD_MORE_LIMIT;
    }*/

        // KS1-4300 Changes - Start
    subscribeToMessage(){
        if(!this.subscription){
            this.subscription = subscribe(this.messageContext, Interaction_Refresh, (message) =>{
                if(message.recordId === this.recordId){
                    this.loadMoreUpcomingEvents();
                    this.loadMorePastEvents();
                }
            })
        }
    }
    // KS1-4300 Changes - End
    loadMoreUpcomingEvents() {
        this.isLoading = true;
        this.upcomingEventsRowLimit += LOAD_MORE_LIMIT;
    }
    
    loadMorePastEvents() {
        this.isLoading = true;
        this.pastEventsRowLimit += LOAD_MORE_LIMIT;
    }
    
    loadMoreUpcomingTasks() {
        this.isLoading = true;
        this.upcomingTasksRowLimit += LOAD_MORE_LIMIT;
    }
    
    loadMorePastTasks() {
        this.isLoading = true;
        this.pastTasksRowLimit += LOAD_MORE_LIMIT;
    }
    
    loadMorePastEmails() {
        this.isLoading = true;
        this.pastEmailsRowLimit += LOAD_MORE_LIMIT;
    }
    

    /*get columns() {
        return [
            { label: 'Subject', fieldName: 'Subject' },
            { label: 'Activity Date', fieldName: 'ActivityDate' }
        ];
    }*/

    get columns() {
        return [
            {
                label: 'Subject',
                fieldName: 'activityLink',
                type: 'url',
                typeAttributes: {
                    label: { fieldName: 'Subject' },
                    target: '_blank'
                }
            },
            { label: 'Activity Date', fieldName: 'ActivityDate', type: 'date-local' }
        ];
    }

    get eventColumns() {
        return [
            {
                label: 'Subject',
                fieldName: 'activityLink',
                type: 'url',
                typeAttributes: {
                    label: { fieldName: 'Subject' },
                    target: '_self'
                }
            },
            { label: 'Activity Date', fieldName: 'ActivityDate', type: 'date-local' }
        ];
    }
    

    get emailColumns() {
        return [
            {
                label: 'Subject',
                fieldName: 'activityLink',
                type: 'url',
                typeAttributes: {
                    label: { fieldName: 'Subject' },
                    target: '_blank'
                }
            },
            { label: 'Message Date', fieldName: 'ActivityDate', type: 'date-local' }
        ];
    }
            

}