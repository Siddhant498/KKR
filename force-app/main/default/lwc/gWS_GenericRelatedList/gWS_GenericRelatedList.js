import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import executeSOQL from '@salesforce/apex/GWS_GenericRelatedListController.executeSOQL';
import getFieldLabels from '@salesforce/apex/GWS_GenericRelatedListController.getFieldLabels';

export default class GWS_GenericRelatedList extends LightningElement {
    @api objectName; // Object API Name
    @api fields; // Comma-separated list of fields to display
    @api soqlQuery; // Custom SOQL query
    @api title = 'Related Records'; // Title of the component
    @api recordId; // Record ID for context
    @api relatedRecordFieldAPIName; // API Name of the field to relate records
    @api pageSize = 50000; // Number of records per page

    @track records = []; // List of records fetched
    @track columns = []; // Columns for the data table
    @track isLoading = false; // Loading spinner
    @track error; // Error message
    @track sortBy = 'CreatedDate';
    @track sortDirection = 'desc';

    constructor() {
        super();
        // Initialize default properties
        this.initialize();
    }

    /**
     * Initializes the component properties.
     */
    initialize() {
        this.objectName = 'GWS_Audit__c'; // Default object
        this.fields = 'GWS_Field__c, GWS_Old_Value__c, GWS_New_Value__c, GWS_Edited_By_Name__c, GWS_Update_from_DST__c, CreatedDate'; // Default fields to display
        this.soqlQuery = ''; // Default SOQL query
        this.relatedRecordFieldAPIName = 'GWS_Record_Id__c'; // Default related record field API name
        this.title = ''; // Default title
        this.pageSize = 50000; // Default page size
        this.isLoading = false;
        this.error = null;
    }

    /**
     * Lifecycle hook called when the component is inserted into the DOM.
     * Initializes the columns and fetches records.
     */
    connectedCallback() {
        this.initializeColumns();
        this.fetchRecords();
    }

    /**
     * Initializes the columns for the data table by fetching field labels from Apex.
     */
    initializeColumns() {
        if (this.fields && this.objectName) {
            getFieldLabels({ objectApiName: this.objectName, fieldApiNames: this.fields })
                .then(result => {
                    this.columns = this.fields.split(',').map(field => ({
                        label: result[field.trim()] || field.trim(),
                        fieldName: field.trim(),
                        type: 'text',
                        sortable: true // Enable sorting
                    }));
                })
                .catch(error => {
                    this.error = error;
                    this.showToast('Error', 'Failed to fetch field labels.', 'error');
                });
        }
    }

    /**
     * Handles sorting when a column header is clicked.
     */
    handleSort(event) {
        this.sortBy = event.detail.fieldName;
        this.sortDirection = event.detail.sortDirection;
        this.fetchRecords();
    }

    /**
     * Fetches records using the provided SOQL query or constructs one dynamically.
     */
    fetchRecords() {
        this.isLoading = true;
        let query = this.soqlQuery;

        if (!query) {
            if (!this.objectName || !this.fields) {
                this.showToast('Error', 'Object API Name and Fields are required to fetch records.', 'error');
                this.isLoading = false;
                return;
            }
            // Add dynamic ORDER BY
            query = `SELECT ${this.fields} FROM ${this.objectName} WHERE ${this.relatedRecordFieldAPIName} = '${this.recordId}' ORDER BY ${this.sortBy} ${this.sortDirection.toUpperCase()} LIMIT ${this.pageSize}`;
        }
        console.log(' @@@@ Query :::: ' + query);
        executeSOQL({ queryString: query })
            .then(result => {
                this.records = result;
                this.isLoading = false;
            })
            .catch(error => {
                this.error = error;
                this.showToast('Error', 'Failed to fetch records.', 'error');
                this.isLoading = false;
            });
    }

    /**
     * Refreshes the records by calling fetchRecords again.
     */
    refreshRecords() {
        this.fetchRecords();
        this.showToast('Success', 'Records refreshed successfully.', 'success');
    }

    /**
     * Displays a toast message.
     */
    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title,
            message,
            variant
        });
        this.dispatchEvent(event);
    }
}