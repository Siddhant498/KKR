import { LightningElement, api, wire, track } from 'lwc';
import getPastEmails from '@salesforce/apex/KcsClientCommunicationCtrl.getPastEmails';

const columns = [
    {
        label: 'Start Date/Time',
        fieldName: 'StartDateTimeFormatted',
        type: 'text' // Custom type to handle formatted date-time
    }
];

import FORM_FACTOR from "@salesforce/client/formFactor";//KS1-4250

//KS1-4250
const desktopEmailColumns = [
    { label: 'Message Date', fieldName: 'ActivityDate', type: 'date-local' },

    {
        label: 'Subject',
        fieldName: 'SubjectUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'Subject' }, 
            target: '_self'  // KS1-4238 Changes 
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

//KS1-4250
const mobileEmailColumns = [
    { label: 'Message Date', fieldName: 'ActivityDate', type: 'date-local',initialWidth:200,
    wrapText: true, },

    {
        label: 'Subject',
        fieldName: 'SubjectUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'Subject' }, 
            target: '_blank' 
        },
        initialWidth:200,
        wrapText: true,
    },
    {
        label: 'From Contact',
        fieldName: 'FromContactUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'FromContact' }, 
            target: '_blank' 
        },
        initialWidth:200,
        wrapText: true,
    },
    { label: 'From Address', fieldName: 'FromAddress', type: 'Text',initialWidth:200,
        wrapText: true, },
    { label: 'Comments', fieldName: 'Comments', type: 'Text',initialWidth:200,
        wrapText: true, }

];


const TODAY = new Date().toISOString().split('T')[0];


export default class KcsEmailDatatable extends LightningElement {
    @api recordId; // Account record ID
    columns = columns;
    // emailColumns = emailColumns;//KS1-4250
    allError;
    upcomingError;
    emailError;
    isLoading = false;
    totalPastEmails = 0;
    pastEmailsToDisplay = [];
    emailOffset = 0;
    emailLimit = 10;
    // @track showModal = false;
    // @track selectedSubject = ''; // Add this to hold the subject
    // @track selectedRowId ;

    //KS1-4250
    get emailColumns(){
        return FORM_FACTOR == 'Small' ? mobileEmailColumns : desktopEmailColumns;
    }


    connectedCallback() {
        this.loadMorePastEmailsData();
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
}