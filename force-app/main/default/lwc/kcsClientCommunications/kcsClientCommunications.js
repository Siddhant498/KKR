import { LightningElement, api, wire, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import FORM_FACTOR from "@salesforce/client/formFactor";//KS1-4250
import LightningConfirm from 'lightning/confirm';
import getUpcomingEvents from '@salesforce/apex/KcsClientCommunicationCtrl.getUpcomingEvents';
import getAllEvents from '@salesforce/apex/KcsClientCommunicationCtrl.getAllEvents';
import getPastEmails from '@salesforce/apex/KcsClientCommunicationCtrl.getPastEmails';
import getInteractionTypeOptions from '@salesforce/apex/KcsClientCommunicationCtrl.getInteractionTypeOptions';
import getinteractionEmailList from '@salesforce/apex/KcsClientCommunicationCtrl.interactionEmailList';
import getinteractiondetails from '@salesforce/apex/KcsClientCommunicationCtrl.getinteractiondetails';
import kcsdeleteinteraction from '@salesforce/apex/KcsClientCommunicationCtrl.kcsdeleteinteraction';
import { getRecord } from 'lightning/uiRecordApi';
import uId from '@salesforce/user/Id';
import hasKCSAdmin from '@salesforce/customPermission/KCS_Admin';
import ProfileName from '@salesforce/schema/User.Profile.Name';
//import getRelatedComments from '@salesforce/apex/KcsClientCommunicationCtrl.getRelatedComments';
import sendEmail from '@salesforce/apex/KCSMeetingNotesLWCController.sendDynamicEmail';
import TIME_ZONE  from '@salesforce/i18n/timeZone';
import { updateRecord } from 'lightning/uiRecordApi';
import{ NavigationMixin } from 'lightning/navigation';
import { subscribe, MessageContext } from 'lightning/messageService'; // KS1-4145 Changes
import Interaction_Refresh from '@salesforce/messageChannel/InteractionRefresh__c'; // KS1-4145 Changes

//define row actions
const actions = [
    { label: 'View Interaction', name: 'View'},
    { label: 'Edit Interaction', name: 'Edit'},
    { label: 'Delete Interaction', name: 'Delete'}
    ];

//KS1-4250
const desktopColumns = [
        {
        label: 'Start Date/Time',
        fieldName: 'StartDateTimeFormatted',
        type: 'date', // Custom type to handle formatted date-time
        sortable: "true", //KS1-3999
        typeAttributes: {
            year: 'numeric', 
            month: 'short',  // Short month name (e.g., Sep, Oct)
            day: '2-digit', 
            hour: '2-digit', 
            minute: '2-digit', 
            timeZone: TIME_ZONE 
        },
        editable:true
    },
    {
        label: 'Interaction Type',
        fieldName: 'InteractionType', 
        initialWidth: 120,
        type: 'lookupColumn',
        sortable: "true", //KS1-3999
        typeAttributes: {
            object: 'KCS_Activity__c', 
            fieldName: 'KCS_Activity__c.KCS_Meeting_Type__c',  
            value: { fieldName:  'KCS_Meeting_Type__c'},
            context: { fieldName: 'ActivityID' },
            name: 'Interaction Type',
            fieldType : false
        },
        editable: false,
    },
    {
        label: 'Subject',
        fieldName: 'SubjectUrl',
        type: 'url',
        sortable: "true", //KS1-3999
        typeAttributes: {
            label: { fieldName: 'Subject' }, 
            target: '_self' 
        },
        editable:false
    },
    {
        label: 'Host',
        fieldName: 'HostUrl', 
            type: 'lookupColumn',
            sortable: "true", //KS1-3999
        typeAttributes: {
                object: 'User', // Use the correct object API name 
                fieldName: 'KCS_Originator__c',  
                value: { fieldName: 'userId' },  
                context: { fieldName: 'ActivityID' },
                name: 'User',  
                fields: ['User.Name'], 
                target: '_self',
                fieldType : true,
                filter: {
                    criteria: [{
                        fieldPath: 'IsActive',
                        operator: 'eq',
                        value: true
                    }
                ],
                    filterLogic: '1'
                }
            },
            editable: false,
    },
    { label: 'External Attendees', fieldName: 'ContactAttendees', type: 'Text'},
    { label: 'RelatedProducts', fieldName: 'RelatedProducts', type: 'Text'},
    {
        label: 'Meeting Notes',
        //fieldName: 'MeetingNotes',
        type: 'button-icon',
        typeAttributes: {
            iconName: { fieldName: 'meetingNotesIconName' },
            //iconName: 'utility:note', // Use the desired icon name from Salesforce
            alternativeText: 'View Meeting Notes', // Alt text for accessibility
            title: 'View Meeting Notes', // Tooltip
            variant: 'bare', // Style variant
            name: 'showMeetingNotes' // Button name for event handling
            //label: { fieldName: 'MeetingNotesSummary' }, // Display the truncated text
            //name: 'showMeetingNotes', // Button name for event handling
            //variant: 'base' // Change the variant as needed (e.g., 'neutral', 'brand', etc.)
        },
      
        initialWidth: 120
        
    },
    {
        type: 'action',
        typeAttributes: {
            rowActions: actions,
            menuAlignment: 'auto'
    }
    }
];

const mobileColumns = [
        {
        label: 'Start Date/Time',
        fieldName: 'StartDateTimeFormatted',
        type: 'date', // Custom type to handle formatted date-time
        sortable: "true", //KS1-3999
        typeAttributes: {
            year: 'numeric', 
            month: 'short',  // Short month name (e.g., Sep, Oct)
            day: '2-digit', 
            hour: '2-digit', 
            minute: '2-digit', 
            timeZone: TIME_ZONE 
        },
        editable:true,
        initialWidth:200,
    wrapText: true
    },
    {
        label: 'Interaction Type',
        fieldName: 'InteractionType', 
        initialWidth:200,
        wrapText: true,
        type: 'lookupColumn',
        sortable: "true", //KS1-3999
        typeAttributes: {
            object: 'KCS_Activity__c', 
            fieldName: 'KCS_Activity__c.KCS_Meeting_Type__c',  
            value: { fieldName:  'KCS_Meeting_Type__c'},
            context: { fieldName: 'ActivityID' },
            name: 'Interaction Type',
            fieldType : false
        },
        editable: false,
    },
    {
        label: 'Subject',
        fieldName: 'SubjectUrl',
        type: 'url',
        sortable: "true", //KS1-3999
        typeAttributes: {
            label: { fieldName: 'Subject' }, 
            target: '_self' 
        },
        editable:false,
        initialWidth:200,
        wrapText: true
    },
    {
        label: 'Host',
        fieldName: 'HostUrl', 
            type: 'lookupColumn',
            sortable: "true", //KS1-3999
        typeAttributes: {
                object: 'User', // Use the correct object API name 
                fieldName: 'KCS_Originator__c',  
                value: { fieldName: 'userId' },  
                context: { fieldName: 'ActivityID' },
                name: 'User',  
                fields: ['User.Name'], 
                target: '_self',
                fieldType : true,
                filter: {
                    criteria: [{
                        fieldPath: 'IsActive',
                        operator: 'eq',
                        value: true
                    }
                ],
                    filterLogic: '1'
                }
            },
            editable: false,
            initialWidth:200,
            wrapText: true
    },
    { label: 'External Attendees', fieldName: 'ContactAttendees', type: 'Text',initialWidth:200,
    wrapText: true},
    { label: 'RelatedProducts', fieldName: 'RelatedProducts', type: 'Text',initialWidth:200,
    wrapText: true},
    {
        label: 'Meeting Notes',
        //fieldName: 'MeetingNotes',
        type: 'button-icon',
        typeAttributes: {
            iconName: { fieldName: 'meetingNotesIconName' },
            //iconName: 'utility:note', // Use the desired icon name from Salesforce
            alternativeText: 'View Meeting Notes', // Alt text for accessibility
            title: 'View Meeting Notes', // Tooltip
            variant: 'bare', // Style variant
            name: 'showMeetingNotes' // Button name for event handling
            //label: { fieldName: 'MeetingNotesSummary' }, // Display the truncated text
            //name: 'showMeetingNotes', // Button name for event handling
            //variant: 'base' // Change the variant as needed (e.g., 'neutral', 'brand', etc.)
        },
      
        initialWidth:200,
    wrapText: true
        
    },
    {
        type: 'action',
        typeAttributes: {
            rowActions: actions,
            menuAlignment: 'auto'
    }
    }
];

const emailColumns = [
    { label: 'Message Date', fieldName: 'ActivityDate', type: 'date-local' },

    {
        label: 'Subject',
        fieldName: 'SubjectUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'Subject' }, 
            target: '_blank' 
        }
    },
    {
        label: 'From Contact',
        fieldName: 'FromContactUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'FromContact' }, 
            target: '_blank' 
        }
    },
    { label: 'From Address', fieldName: 'FromAddress', type: 'Text' },
    { label: 'Comments', fieldName: 'Comments', type: 'Text' }

];


const TODAY = new Date().toISOString().split('T')[0];

export default class KcsClientCommunications extends NavigationMixin (LightningElement) {
    @api recordId; // Account record ID
    // columns = columns;//KS1-4250
    emailColumns = emailColumns;
    allError;
    upcomingError;
    emailError;
    isLoading = false;
    totalAllEvents = 0;
    totalPastEmails = 0;
    totalUpcomingEvents = 0;
    allEventsToDisplay = [];
    upcomingEventsToDisplay = [];
    pastEmailsToDisplay = [];
    allOffset = 0;
    allLimit = 10;
    upcomingOffset = 0;
    upcomingLimit = 10;
    emailOffset = 0;
    emailLimit = 10;
    interactionTypeFilter = '';
    interactionTypeFilterAll = '';
    interactionTypeFilterEmails = '';
    interactionTypeOptions = [];
    //showModel = false;
    @track showModal = false;
    @track showEventModal = false; // KS1-4145 Changes
	@track selectedEventId ; // KS1-4145 Changes
    @track selectedMeetingNotes = '';
    @track selectedSubject = ''; // Add this to hold the subject
    @track selectedRowId ;
    @track selectedContactAttendees;
    @track selectedKKRAttendees;
    @track selectedRelatedProducts;
    //added logic for ks1-3322
    kcsinteraction;
    userId = uId;
    kcsinterOriginator;
    kcsinterCreatedById;
    kcsinterOwnerId;
    userdeletevalue=true; //by defalut should not delete
    interactiondelId;//interactionId for delete
    userProfileName;
    subscription ; // KS1-4145
    @track draftValues = []; //KS1-4119
    showConfirmModal = false; // KS1-4116 Changes
    hasChanges = false; // KS1-4116 Changes
    @track sortBy = 'StartDateTimeFormatted'; //KS1-3999
    @track sortedDirection = 'desc'; //KS1-3999

    //KS1-4250
    get columns(){
        return FORM_FACTOR == 'Small' ? mobileColumns : desktopColumns;
    }


    @wire(getRecord, { recordId: uId, fields: [ ProfileName] })
    userDetails({ error, data }) {
        if (error) {
            this.error = error;
        } else if (data) {
          
            if (data.fields.Profile.value != null) {
                this.userProfileName = data.fields.Profile.value.fields.Name.value;
            }
           
        }
    }
    // KS1-4145 Changes - Start
    @wire(MessageContext)
    messageContext;
    // KS1-4145 Changes - End

    connectedCallback() {
        this.subscribeToMessage(); // KS1-4145 Changes
        this.loadMoreUpcomingData();
        this.loadMoreAllData();
        this.loadMorePastEmailsData();
    }

    @wire(getInteractionTypeOptions)
    handleInteractionTypeOptions({ error, data }) {
        if (data) {
            this.interactionTypeOptions = [
                { label: 'All Interactions', value: '' }, // Adding All Interactions
                ...data.map(option => ({
                    label: option.label,
                    value: option.value
                }))
            ];
        } else if (error) {
            console.error('Error fetching interaction type options:', error);
        }
    }

    get hasKCSAdmin()
    {
        return hasKCSAdmin;
    }
    //KS1-3999 start
    get filteredUpcomingEvents() {
        let cloneData = this.upcomingEventsToDisplay.filter(event => 
            !this.interactionTypeFilter || 
            this.interactionTypeFilter === '' || // Allow all records
            event.InteractionType === this.interactionTypeFilter
        );
        const isAsc = this.sortedDirection === 'asc';
        const field = this.sortBy;
        return cloneData.sort((a, b) => {
            let valA;
            let valB;
            if(field == 'HostUrl'){
                valA = a['Host'];
                valB = b['Host'];
                
            } else if(field == 'StartDateTimeFormatted'){
                valA = a['StartDateTime'];
                valB = b['StartDateTime'];
            } else {
                valA = a[field];
                valB = b[field];
            }
            
            if(typeof valA === 'string'){
                valA = valA.toLowerCase();
            }
            if(typeof valB === 'string'){
                valB = valB.toLowerCase();
            }
            
            
           return isAsc ? (valA > valB ? 1 : -1) : (valA < valB ? 1 : -1);
        });
       
    }

    get filteredAllEvents() {
        let cloneData = this.allEventsToDisplay.filter(event => 
            !this.interactionTypeFilterAll || 
            this.interactionTypeFilterAll === '' || // Allow all records
            event.InteractionType === this.interactionTypeFilterAll
        );
        const isAsc = this.sortedDirection === 'asc';
        const field = this.sortBy;
        return cloneData.sort((a, b) => {
            let valA;
            let valB;
            if(field == 'HostUrl'){
                valA = a['Host'];
                valB = b['Host'];
                
            } else if(field == 'StartDateTimeFormatted'){
                valA = a['StartDateTime'];
                valB = b['StartDateTime'];
            } else {
                valA = a[field];
                valB = b[field];
            }
            
            if(typeof valA === 'string'){
                valA = valA.toLowerCase();
            }
            if(typeof valB === 'string'){
                valB = valB.toLowerCase();
            }
            
           return isAsc ? (valA > valB ? 1 : -1) : (valA < valB ? 1 : -1);
        });
       
    }
    //KS1-3999 End

    // KS1-4145 Changes - Start
    subscribeToMessage(){
        if(!this.subscription){
            this.subscription = subscribe(this.messageContext, Interaction_Refresh, (message) =>{
                if(message.recordId === this.recordId){
                    this.eventRefresh();
                }
            })
        }
    }
    // KS1-4145 Changes - End

    loadMoreUpcomingData() {
        this.isLoading = true;
        getUpcomingEvents({ accountId: this.recordId, today: TODAY, limitSize: this.upcomingLimit, offset: this.upcomingOffset, interactionTypeFilter: this.interactionTypeFilter })
            .then(result => {
                if (result.error) {
                    this.upcomingError = result.error;
                    this.isLoading = false;
                    return;
                }

                if (result) {
                    this.upcomingError = '';
                    this.totalUpcomingEvents = result.totalUpcomingEvents;
                    
                   let filteredData = result.records;
                   filteredData = filteredData.map(record => {
                        return {
                            ...record,
                            StartDateTimeFormatted: this.formatDateTime(record.StartDateTime),
                            KCS_Meeting_Type__c : record.InteractionType ? record.InteractionType : '',
                            userId : record.HostUrl ? record.HostUrl.split('/')[1] : '',
                            //MeetingNotesSummary: record.MeetingNotes ? record.MeetingNotes.substring(0, 50) + '...' : '',
                            SubjectUrl: `/${record.ActivityID}` , // KS1-4145 Changes
                            meetingNotesIconName: record.MeetingNotes ? 'utility:note' : ' ' // Adjust icon names as needed
                            //meetingNotesIconUrl: record.MeetingNotes ? KCS_MEETING_NOTES_GREEN_ICON : KCS_MEETING_NOTES_RED_ICON // URL for the red/green icon 
                        };
                    });

                    
                    this.upcomingEventsToDisplay = [...this.upcomingEventsToDisplay, ...filteredData];
                    //this.offset += this.limit;
                }
                this.isLoading = false;
                console.log('New Upcoming Records: ', this.upcomingEventsToDisplay);
            })
            .catch(error => {
                this.upcomingError = 'An error occurred while fetching upcoming events.';
                console.log('Upcoming Error: ', this.upcomingError, error);
                this.isLoading = false;
            });
    }

    handleLoadMore(event) {
        if (this.upcomingEventsToDisplay.length >= this.totalUpcomingEvents) {
            console.log('Total Upcoming count: ',this.totalUpcomingEvents);
            event.target.isLoading = false;
            return;
        }
        
        event.target.isLoading = true;

        this.upcomingOffset += this.upcomingLimit;
        this.loadMoreUpcomingData();
    }

    loadMoreAllData() {
        this.isLoading = true;
        getAllEvents({ accountId: this.recordId, today: TODAY, limitSize: this.allLimit, offset: this.allOffset,  interactionTypeFilter: this.interactionTypeFilterAll  })
            .then(result => {
                if (result.error) {
                    this.allError = result.error;
                    this.isLoading = false;
                    return;
                }
                if (result) {
                    this.allError = '';
                    this.totalAllEvents = result.totalAllEvents;
                    
                   let filteredData = result.records;
                   filteredData = filteredData.map(record => {
                        return {
                            ...record,
                            StartDateTimeFormatted: this.formatDateTime(record.StartDateTime),
                            KCS_Meeting_Type__c : record.InteractionType ? record.InteractionType : '',
                            userId : record.HostUrl ? record.HostUrl.split('/')[1] : '',
                            //MeetingNotesSummary: record.MeetingNotes ? record.MeetingNotes.substring(0, 50) + '...' : '',
                            SubjectUrl: `/${record.ActivityID}` , // KS1-4145 Changes
                            meetingNotesIconName: record.MeetingNotes ? 'utility:note' : '    ' // Adjust icon names as needed
                            //meetingNotesIconUrl: record.MeetingNotes ? 'filled-green' : 'empty-red' // URL for the red/green icon 
                        };
                    });


                    this.allEventsToDisplay = [...this.allEventsToDisplay, ...filteredData];
                    //this.offset += this.limit;
                }
                console.log('New all Records: ', this.allEventsToDisplay);
                this.isLoading = false;
            })
            .catch(error => {
                this.allError = 'An error occurred while fetching all events.';
                console.log('All Events Error: ', this.allError, error);
                this.isLoading = false;
            });
    }

    handleLoadMoreAllEvents(event) {
        if (this.allEventsToDisplay.length >= this.totalAllEvents) {
            console.log('Total All count: ',this.totalAllEvents);
            event.target.isLoading = false;
            return;
        }
        
        event.target.isLoading = true;

        this.allOffset += this.allLimit;
        this.loadMoreAllData();
    }

    loadMorePastEmailsData() {
        this.isLoading = true;
        getPastEmails({ accountId: this.recordId, today: TODAY, limitSize: this.emailLimit, offset: this.emailOffset })
            .then(result => {
                if (result.error) {
                    this.emailError = result.error;
                    this.isLoading = false;
                    return;
                }
                if (result) {
                    this.totalPastEmails = result.totalPastEmails;
                    
                   let filteredData = result.records;
                   filteredData = filteredData.map(record => {
                        return {
                            ...record,
                            SubjectUrl: `/${record.TskId}` 
                        };
                    });

                    
                    this.pastEmailsToDisplay = [...this.pastEmailsToDisplay, ...filteredData];
                    //this.offset += this.limit;
                }
                console.log('New Past Email Records: ', this.pastEmailsToDisplay);
                this.isLoading = false;
            })
            .catch(error => {
                this.emailError = 'An error occurred while fetching past emails.';
                console.log('Email Error: ', this.emailError, error);
                this.isLoading = false;
            });
    }

    handleLoadMoreEmails(event) {
        if (this.pastEmailsToDisplay.length >= this.totalPastEmails) {
            console.log('Total Emails count: ',this.totalPastEmails);
            event.target.isLoading = false;
            return;
        }
        
        event.target.isLoading = true;

        this.emailOffset += this.emailLimit;
        this.loadMorePastEmailsData();
    }
    

    handleInteractionTypeFilterChange(event) {
        this.interactionTypeFilter = event.detail.value;
        this.upcomingOffset = 0;
        this.upcomingEventsToDisplay = [];
        this.loadMoreUpcomingData();
    }

    handleInteractionTypeFilterAllEventsChange(event) {
        this.interactionTypeFilterAll = event.detail.value;
        this.allOffset = 0;
        this.allEventsToDisplay = [];
        this.loadMoreAllData();
    }

    formatDateTime(dateTime) {
        const date = new Date(dateTime);
        const options = { 
            year: 'numeric', 
            month: 'short',  // Short month name (e.g., Sep, Oct)
            day: '2-digit', 
            hour: '2-digit', 
            minute: '2-digit', 
            //timeZone: TIME_ZONE 
        };
        //return new Date(dateTime).toLocaleString('en-US', options);
        return new Intl.DateTimeFormat(navigator.language, options).format(date);
    }
//added logic for ks1-3322
    showdeletevalidation() {
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Error',
                variant: 'Error',
                mode:'dismissible',
                message:
                    'You can only delete meetings where you are the created by, owner, and/or host of the interaction.'
            })
        )
    }
    async openDeleteConfirmModal() {
		const result = await LightningConfirm.open({
			message: 'Are you sure you want to delete this Interaction?',
			theme: 'error'
		});

		// Confirm modal has been closed, user clicked either 'OK' or 'Cancel'
		// If user clicked 'Cancel' promise returns false
		if (result) {
           //this.isLoading = true;
        
            await kcsdeleteinteraction({interactionId:this.interactiondelId});
            // await refreshApex(this.allEventsToDisplay);
            this.allEventsToDisplay = [];
            this.loadMoreAllData();
            this.isLoading = false;
            const event = new ShowToastEvent({
                title: 'Success',
                message: 'Record  deleted Successfully.',
                    variant: 'success',
                    mode: 'dismissible'
            });
        this.dispatchEvent(event);
      
		}

	}
    async openDeleteConfirmNew()
    {
       
        await this.openDeleteConfirmModal();
    }
    handleRowAction(event) {
        const row = event.detail.row;
        this.selectedMeetingNotes = row.MeetingNotes; // Full rich text
        this.selectedSubject = row.Subject; // Get the subject
        this.showModal = true; // Show the modal
        this.selectedRowId = row.ActivityID; // Get the Id of the row
        this.selectedContactAttendees = row.ContactAttendees;
        this.selectedKKRAttendees = row.KKRAttendees;
        this.selectedRelatedProducts = row.RelatedProducts;
        const actionName = event.detail.action.name;
        const ActivityID = event.detail.row.ActivityID;
        const EventId = event.detail.row.EventID;
    
       // event.preventDefault();
      
        switch(actionName){

            case'View':
                this.showModal = false;
                this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: ActivityID,
                    objectApiName: 'KCS_Activity__c',
                    actionName: 'view'
                }
                });
            break;

            // KS1-4145 Changes - Start
            case'Edit':
            this.showModal = false;
            this.selectedEventId = ActivityID;
            this.showEventModal = true;
            break;   // KS1-4145 Changes - End

            case'Delete':
            this.showModal = false;
            this.userdeletevalue=true;
     getinteractiondetails({ interactionId: ActivityID })
     .then(result => {
        this.kcsinteraction = result;
        //You can only delete meetings where you are the created by, owner, and/or host of the interaction.
        this.kcsinterOriginator=this.kcsinteraction.KCS_Originator__c;
        this.kcsinterCreatedById=this.kcsinteraction.CreatedById;
        this.kcsinterOwnerId=this.kcsinteraction.OwnerId;
        this.interactiondelId=ActivityID;

      
         //showdeletevalidation();
            if(this.userId==this.kcsinterCreatedById)
            {
                 this.userdeletevalue=false;     
            }
            if(this.userId==this.kcsinterOwnerId)
            {
                  this.userdeletevalue=false;
            }
            if(this.userId==this.kcsinterOriginator)
            {
                    this.userdeletevalue=false;
            }
            //for admin user and KCS Admin permissionset
            if(hasKCSAdmin || this.userProfileName=="System Administrator")
            {
                    this.userdeletevalue=false;
            }

            if(this.userdeletevalue)
            {
                this.showdeletevalidation();
             
            }
            else{
                this.openDeleteConfirmNew();
         
            }

            })
            .catch(error => {
                console.error(error);
            });
         
            break;     
            default:
                break;
        }
    

    }
    // KS1-4145 Changes - Start
   handleEventAfterSave(event){
    const eventModal = event.detail.showEventModal;
        this.showEventModal = eventModal;
        this.eventRefresh();
   }
    // KS1-4145 Changes - End
    
    handleEventCloseModal(){ // KS1-4116 & KS1-4145 Changes
        if(this.hasChanges) {
            this.showConfirmModal = true;
        }
        if(!this.showConfirmModal) {
            this.showEventModal = false; // KS1-4145 Changes
        }
        
    }

    handleCloseModal(){
        this.showModal = false;
    }
    // Helper method to update the activity record
updateActivityRecord(actObj) {
    const recordInput = { fields: actObj };

    return updateRecord(recordInput)
        .then(() => {
            console.log('Record updated successfully');
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Record updated successfully.',
                    variant: 'success',
                })
            );
        })
        .catch(error => {
            console.error('Error updating record: ', error);
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error updating record',
                    message: error.body.message,
                    variant: 'error',
                })
            );
            throw error; // Re-throw error for further handling
        });
}

// Updated handleSaveModal
handleSaveModal(event) {
    const updatedRichText = event.detail.updatedRichText; // Get the updated rich text

    const actObj = {
        Id: this.selectedRowId, // Assuming you need to send the activity ID
        KCS_Notes__c: updatedRichText // Adjust to match your field API name
    };

    this.updateActivityRecord(actObj)
        .then(() => {
            this.allOffset = 0;
            this.upcomingOffset = 0;
            this.allEventsToDisplay = [];
            this.upcomingEventsToDisplay = [];
            this.loadMoreAllData();
            this.loadMoreUpcomingData();
            this.showModal = false; // Close the modal
        });
}

// Updated handleSaveEmailModal
handleSaveEmailModal(event) {
    const updatedRichText = event.detail.updatedRichText; // Get the updated rich text

    getinteractionEmailList({ interactionId: this.selectedRowId })
        .then(recipientEmails => {
            if (recipientEmails && recipientEmails.length > 0) {
                const actObj = {
                    Id: this.selectedRowId,
                    KCS_Notes__c: updatedRichText,
                    KCS_Contact_Attendees__c: this.selectedContactAttendees,
                    KCS_KKR_Attendees__c: this.selectedKKRAttendees,
                    KCS_Related_Products__c: this.selectedRelatedProducts
                };

                return this.updateActivityRecord(actObj)
                    .then(() => sendEmail({ recipientEmail: recipientEmails, actObj }));
            } else {
                throw new Error('No recipient emails found.');
            }
        })
        .then(() => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Email sent successfully.',
                    variant: 'success',
                })
            );
            this.allOffset = 0;
            this.upcomingOffset = 0;
            this.allEventsToDisplay = [];
            this.upcomingEventsToDisplay = [];
            this.loadMoreAllData();
            this.loadMoreUpcomingData();
            this.showModal = false; 
            //this.showModal = false; // Close the modal
        })
        .catch(error => {
            console.error('Error: ', error);
            // Additional error handling if necessary
        });
}

    // START : KS1-4116 Changes

    handleGoBack() {
        this.showConfirmModal = false;
    }

    hasUnsavedChanges() {
        this.hasChanges = true;
    }

    handleSaveAndClose() {
        this.template.querySelector('c-kcs-edit-meeting-notes').handleSubmit();
        this.showConfirmModal = false;
    }

    handleCloseWithoutSaving() {
        this.showConfirmModal = false;
        this.showEventModal = false;
        this.hasChanges = false;
    }
    // END : KS1-4116 Changes

    // <!-- KS1-4119 Changes - Start -->
    eventRefresh(){
        this.allEventsToDisplay = [];
        this.allOffset = 0;
        this.upcomingOffset = 0;
        this.upcomingEventsToDisplay = [];
        this.loadMoreAllData();
        this.loadMoreUpcomingData();
    }

    lookupChanged(event) {
        event.stopPropagation();
        let dataRecieved = event.detail.data;
        let contactIdValue = dataRecieved.value != undefined ? dataRecieved.value : null;
        let fieldName = dataRecieved.fieldName;  
        let updatedItem ;
        if(fieldName == 'KCS_Originator__c') {
            updatedItem = { ActivityID : dataRecieved.context, HostUrl: contactIdValue  };
        }else if(fieldName == 'KCS_Activity__c.KCS_Meeting_Type__c'){
            updatedItem = { ActivityID: dataRecieved.context, InteractionType: contactIdValue  };
        }
        
        if(updatedItem) {
            this.updateDraftValues(updatedItem);
        }
        
    }

    

    updateDraftValues(updateItem) {
        let draftValueChanged = false;
        let copyDraftValues = [...this.draftValues];
        updateItem.Subject  = this.allEventsToDisplay.find(item => item.ActivityID === updateItem.ActivityID)?.Subject;
        copyDraftValues.forEach(item => {           
            if (item.ActivityID === updateItem.ActivityID) {
                for (let field in updateItem) {
                    item[field] = updateItem[field];
                }
                draftValueChanged = true;
            }
        });
        if (draftValueChanged) {
            this.draftValues = [...copyDraftValues];
        } else {
            this.draftValues = [...copyDraftValues, updateItem];
        }
    }

    handleCellChange(event) {
        this.updateDraftValues(event.detail.draftValues[0]);
    }

    handleSave() {
        this.saveDraftValues = this.draftValues;
        console.log('Draft Values to Save: '+JSON.stringify(this.saveDraftValues));
        const recordInputs = this.draftValues.map(draft => {
        const {ActivityID,InteractionType,HostUrl,StartDateTimeFormatted,Subject, ...rest} = draft;
        const original = this.allEventsToDisplay.find(item => item.ActivityID === ActivityID);
        const finalMeetingType = InteractionType ?? original?.InteractionType;
        const finalStartDateTime = StartDateTimeFormatted ?? original?.StartDateTimeFormatted;
	
        const baseSubject = original.Subject.split('-')[0].trim();

        let afterDate = '';
        const match = original.Subject.match(/\d{2}\/\d{2}\/\d{4}-(.*)/);
        if (match && match[1]) {
            afterDate = match[1].trim();
        }
 
        let formattedDate = '';
        if(finalStartDateTime){
            const localDate = new Date(finalStartDateTime);
            formattedDate = new Intl.DateTimeFormat('en-US', {
                year: 'numeric',
                month: '2-digit',
                day: '2-digit',
                timeZone: TIME_ZONE // use local time zone
            }).format(localDate);
        }
        const newSubject = afterDate ? `${baseSubject}-${finalMeetingType}-${formattedDate}-${afterDate}` : `${baseSubject}-${finalMeetingType}-${formattedDate}`;
            return {
                fields: {
                    Id: ActivityID,
                    KCS_Meeting_Type__c : finalMeetingType,
                    KCS_Originator__c : HostUrl,
                    KCS_ActivityDate__c : StartDateTimeFormatted,
                    Name : newSubject,
                    KCS_Subject_Line_Prefix__c : afterDate ? `${baseSubject}-${finalMeetingType}-${formattedDate}` : `${baseSubject}-${finalMeetingType}-${formattedDate}`,
                    ...rest
                }
            };
        });
        
        const promises = recordInputs.map(recordInput => updateRecord(recordInput));
        Promise.all(promises).then(res => {
            this.dispatchEvent(new ShowToastEvent({title:'Success', message: 'Records Updated Successfully!', variant: 'success'})); 
            this.draftValues = [];
            setTimeout(() => {
              this.eventRefresh();
            }, 100);
        }).catch(error => {
            console.error('Error '+JSON.stringify(error));
            this.dispatchEvent(new ShowToastEvent({title:'Error', message: error.body.message, variant: 'error'})); 
        }).finally(() => {
            this.draftValues = [];
        });
    }
    // <!-- KS1-4119 Changes - End -->
    
        // KS1-3999 START
        handleSortAllEvents(event){
            const {fieldName: sortedBy, sortDirection: sortDirection} = event.detail;
            this.sortedDirection = sortDirection;
            this.sortBy = sortedBy;
            this.allEventsToDisplay = [...this.allEventsToDisplay];
        }
        handleSortUpcomingEvents(event){
            const {fieldName: sortedBy, sortDirection: sortDirection} = event.detail;
            this.sortedDirection = sortDirection;
            this.sortBy = sortedBy;
            this.upcomingEventsToDisplay = [...this.upcomingEventsToDisplay];
        }
        // KS1-3999 End
}