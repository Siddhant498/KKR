import { LightningElement, api, wire, track } from 'lwc';
import getRealEstateEquityRecordFromActivity from '@salesforce/apex/RealEstateEquityController.getRealEstateEquityRecordFromActivity';
import getApproverContacts from '@salesforce/apex/RealEstateEquityController.getApproverContacts';
import { getRecord, updateRecord, getRecordNotifyChange } from 'lightning/uiRecordApi';
import ACTIVITY_OBJECT from '@salesforce/schema/CT_PE__Activity__c';
import APPROVERS_FIELD from '@salesforce/schema/CT_PE__Activity__c.REE_IC_Approvers__c';
import REJECTORS_FIELD from '@salesforce/schema/CT_PE__Activity__c.REE_IC_Rejectors__c';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

/** Number of records to display per page */
const PAGE_SIZE = 10;

/**
 * Component that displays Real Estate Equity records related to an Activity
 * Allows approvers to approve or reject records
 * @extends NavigationMixin(LightningElement)
 */
export default class RealEstateEquityTable extends NavigationMixin(LightningElement) {
    /** Id of the current record */
    @api recordId;
    /** Complete set of Real Estate Equity records */
    @track allRecords = [];
    /** Records displayed on the current page */
    @track records = [];
    /** List of contact approvers */
    @track approvers = [];
    /** Map to store approval/rejection decisions by approver ID */
    @track selectedApprovers = {};
    /** Current page number for pagination */
    @track currentPage = 1;
    /** Total number of pages based on record count and page size */
    @track totalPages = 0;
    /** Controls the visibility of the approval/rejection modal */
    @track showModal = false;
    /** ID of the record selected for approval/rejection */
    @track selectedRecordId = null;
    /** ID of the approver who clicked the approval button */
    @track selectedApproverId = null;
    /** Current value of the REE_IC_Approvers__c field */
    @track currentApproversValue = '';
    /** Current value of the REE_IC_Rejectors__c field */
    @track currentRejectorsValue = '';
    /** Flag to indicate if approvers data is loaded */
    @track approversLoaded = false;
    /** Flag to indicate if activity data is loaded */
    @track activityDataLoaded = false;
    /** Flag to indicate if record data is loaded */
    @track recordsLoaded = false;
    /** Loading state for approval/rejection actions */
    @track isLoading = false;
    /** Debug mode flag */
    @track debugMode = false;
    /** Error object to store any errors that occur */
    error;

    /**
     * Wire adapter to fetch Real Estate Equity records related to the activity
     * @param {Object} data - The records returned from the Apex method
     * @param {Object} error - Error information if the call fails
     */
    @wire(getRealEstateEquityRecordFromActivity, { activityRecordId: '$recordId' })
    wiredRecords({ error, data }) {
        if (data) {
            console.log('Records loaded', data );
            // If the Apex method returns a single record, wrap it in an array
            const recordData = Array.isArray(data) ? data : [data];
            this.allRecords = recordData.map(record => ({
                ...record,
                approverList: []
            }));
            this.totalPages = Math.ceil(this.allRecords.length / PAGE_SIZE);
            this.recordsLoaded = true;
            this.updateButtons();
        } else if (error) {
            console.error('Error loading records:', error);
            this.error = error;
            this.showToast('Error', 'Error loading records: ' + this.reduceErrors(error), 'error');
        }
    }
    
    /**
     * Wire adapter to fetch approver contacts related to the activity
     * @param {Object} data - The approver contacts returned from the Apex method
     * @param {Object} error - Error information if the call fails
     */
    @wire(getApproverContacts, { activityRecordId: '$recordId' })
    wiredApprovers({ error, data }) {
        if (data) {
            console.log('Approvers loaded:', data.length);
            this.approvers = data;
            this.approversLoaded = true;
            this.updateButtons();
        } else if (error) {
            console.error('Error loading approvers:', error);
            this.error = error;
            this.showToast('Error', 'Error loading approvers: ' + this.reduceErrors(error), 'error');
        }
    }

    /**
     * Wire adapter to retrieve approver and rejector field values from the Activity record
     * @param {Object} data - The record data containing approver and rejector fields
     * @param {Object} error - Error information if the call fails
     */
    @wire(getRecord, { recordId: '$recordId', fields: [APPROVERS_FIELD, REJECTORS_FIELD] })
    wiredActivityRecord({ error, data }) {
        if (data) {
            console.log('Activity data loaded');
            this.currentApproversValue = data.fields.REE_IC_Approvers__c.value || '';
            this.currentRejectorsValue = data.fields.REE_IC_Rejectors__c.value || '';
            console.log('Approvers:', this.currentApproversValue);
            console.log('Rejectors:', this.currentRejectorsValue);
            this.activityDataLoaded = true;
            this.updateButtons();
        } else if (error) {
            console.error('Error loading activity data:', error);
            this.showToast('Error', 'Error loading activity data: ' + this.reduceErrors(error), 'error');
        }
    }

    /**
     * Updates the approval buttons when all required data is loaded
     * This ensures we have all necessary information before rendering the UI
     */
    updateButtons() {
        if (this.recordsLoaded && this.approversLoaded && this.activityDataLoaded) {
            console.log('All data loaded, updating approver buttons');
            this.allRecords = this.allRecords.map(record => ({
                ...record,
                approverList: this.getApproverButtons(record.Id)
            }));
            this.updateRecords();
        }
    }

    /**
     * Generates approver buttons with appropriate color coding based on approval status
     * @param {String} recordId - The ID of the record to generate approver buttons for
     * @return {Array} Array of button objects with label, value, and variant properties
     */
    getApproverButtons(recordId) {
        if (!this.approvers || this.approvers.length === 0) {
            return [];
        }

        // Parse approver and rejector lists more reliably
        const approverNames = this.parseNames(this.currentApproversValue);
        const rejectorNames = this.parseNames(this.currentRejectorsValue);
        
        console.log('Parsed approver names:', approverNames);
        console.log('Parsed rejector names:', rejectorNames);

        return this.approvers.map(approver => {
            const approverName = approver.Name;
            const isApproved = approverNames.includes(approverName);
            const isRejected = rejectorNames.includes(approverName);

            console.log(`Approver: ${approverName}, Approved: ${isApproved}, Rejected: ${isRejected}`);

            return {
                label: approver.Name,
                value: approver.Id,
                variant: this.getButtonColor(isApproved, isRejected)
            };
        });
    }

    /**
     * Parses a comma-separated string of names into an array of individual names
     * Handles edge cases like empty strings and extra whitespace
     * @param {String} namesString - Comma-separated string of names
     * @return {Array} Array of individual names
     */
    parseNames(namesString) {
        if (!namesString) {
            return [];
        }
        
        // Split by comma, trim whitespace, and filter out empty strings
        return namesString.split(',')
            .map(name => name.trim())
            .filter(name => name.length > 0);
    }

    /**
     * Determines the appropriate button color based on approval status
     * @param {Boolean} isApproved - Whether the item is approved
     * @param {Boolean} isRejected - Whether the item is rejected
     * @return {String} The button variant: 'success', 'destructive', or 'brand'
     */
    getButtonColor(isApproved, isRejected) {
        if (isApproved) {
            return 'success'; // Green for approved
        } else if (isRejected) {
            return 'destructive'; // Red for rejected
        } else {
            return 'brand'; // Default blue color instead of neutral
        }
    }

    /**
     * Handles click events on approver buttons to open the approval modal
     * @param {Event} event - The click event from the button
     */
    handleApproverSelection(event) {
        this.selectedRecordId = event.target.dataset.recordId;
        this.selectedApproverId = event.target.dataset.approverId;
        this.showModal = true; // Open modal
    }

    /**
     * Processes the approval or rejection decision from the modal
     * Updates the Activity record with new approver/rejector values
     * @param {Event} event - The event containing the approval decision
     */
    handleApprovalDecision(event) {
        // Set loading state
        this.isLoading = true;
        console.log('Loading state set to:', this.isLoading);
        const decision = event.target.dataset.decision;
        const approver = this.approvers.find(a => a.Id === this.selectedApproverId);
        const approverName = approver.Name;
        
        // Store original values for rollback in case of error
        const originalApproversValue = this.currentApproversValue;
        const originalRejectorsValue = this.currentRejectorsValue;
        
        const fields = {};
        fields.Id = this.recordId;

        // Parse names reliably
        let approversList = this.parseNames(this.currentApproversValue);
        let rejectorsList = this.parseNames(this.currentRejectorsValue);

        if (decision === 'approve') {
            // Remove from rejectors if present
            rejectorsList = rejectorsList.filter(name => name !== approverName);
            // Add to approvers if not present
            if (!approversList.includes(approverName)) {
                approversList.push(approverName);
            }
        } else {
            // Remove from approvers if present
            approversList = approversList.filter(name => name !== approverName);
            // Add to rejectors if not present
            if (!rejectorsList.includes(approverName)) {
                rejectorsList.push(approverName);
            }
        }

        // Convert arrays back to strings with proper formatting - improved version
        this.currentApproversValue = approversList.length > 0 ? approversList.join(', ') : '';
        this.currentRejectorsValue = rejectorsList.length > 0 ? rejectorsList.join(', ') : '';

        // Assign to fields
        fields[APPROVERS_FIELD.fieldApiName] = this.currentApproversValue;
        fields[REJECTORS_FIELD.fieldApiName] = this.currentRejectorsValue;

        // Update UI immediately before server call
        this.allRecords = this.allRecords.map(record => ({
            ...record,
            approverList: this.getApproverButtons(record.Id)
        }));
        this.updateRecords();

        // Close modal but keep loading state
        this.showModal = false;

        // Server update
        if (Object.keys(fields).length > 1) {
            const recordInput = { fields };
            updateRecord(recordInput)
                .then(() => {
                    console.log('Record updated successfully');
                    // Notify any other components that the record has changed
                    getRecordNotifyChange([{recordId: this.recordId}]);
                    this.showToast('Success', 'Record updated successfully', 'success');
                    this.isLoading = false;
                })
                .catch(error => {
                    console.error('Error updating record:', error);
                    
                    // Log full error details in debug mode
                    if (this.debugMode) {
                        console.log('Full error object:', JSON.stringify(error));
                        if (error.body && error.body.output) {
                            console.log('Error output:', JSON.stringify(error.body.output));
                        }
                    }
                    
                    // Show detailed error message
                    const errorMessage = this.reduceErrors(error);
                    this.showToast('Update Failed', errorMessage, 'error');
                    
                    // Revert local changes
                    this.currentApproversValue = originalApproversValue;
                    this.currentRejectorsValue = originalRejectorsValue;
                    
                    // Update UI with original values
                    this.allRecords = this.allRecords.map(record => ({
                        ...record,
                        approverList: this.getApproverButtons(record.Id)
                    }));
                    this.updateRecords();
                    
                    this.isLoading = false;
                });
        } else {
            this.isLoading = false;
        }
    }

    /**
     * Enhanced error message handling to capture Salesforce validation errors
     * @param {Object|Array} errors - Error object or array of error objects
     * @return {String} Formatted error message
     */
    reduceErrors(errors) {
        if (!Array.isArray(errors)) {
            errors = [errors];
        }
        
        return errors
            .filter(error => !!error)
            .map(error => {
                // Check for detailed field errors first (validation rules, etc.)
                if (error.body && error.body.output && error.body.output.errors) {
                    return error.body.output.errors.map(e => e.message).join(', ');
                }
                // Check for field-specific errors
                else if (error.body && error.body.output && error.body.output.fieldErrors) {
                    const fieldErrors = error.body.output.fieldErrors;
                    const errorMessages = [];
                    
                    // Collect all field error messages
                    Object.keys(fieldErrors).forEach(fieldName => {
                        fieldErrors[fieldName].forEach(fieldError => {
                            errorMessages.push(fieldError.message);
                        });
                    });
                    
                    if (errorMessages.length > 0) {
                        return errorMessages.join(', ');
                    }
                }
                // UI API read errors
                else if (Array.isArray(error.body)) {
                    return error.body.map(e => e.message).join(', ');
                }
                // Handle error messages from flow/process builder failures
                else if (error.body && typeof error.body.message === 'string') {
                    // Try to extract a more specific message from a flow/validation rule error
                    const message = error.body.message;
                    
                    // Look for validation rule pattern in the error message
                    const validationMatch = message.match(/FIELD_CUSTOM_VALIDATION_EXCEPTION:\s*(.*?)(?:\.|$)/);
                    if (validationMatch && validationMatch[1]) {
                        return validationMatch[1];
                    }
                    
                    // Look for flow error pattern
                    const flowMatch = message.match(/CANNOT_EXECUTE_FLOW_TRIGGER.*?:\s*(.*?)(?:\.|$)/);
                    if (flowMatch && flowMatch[1]) {
                        return flowMatch[1];
                    }
                    
                    return message;
                }
                // JS errors
                else if (typeof error.message === 'string') {
                    return error.message;
                }
                // Unknown error shape so try HTTP status text
                return error.statusText || 'Unknown error';
            })
            .join(', ');
    }

    /**
     * Shows a toast message
     * @param {String} title - Toast title
     * @param {String} message - Toast message
     * @param {String} variant - Toast variant (success, error, warning, info)
     */
    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant
            })
        );
    }

    /**
     * Refreshes component data by notifying the platform of record changes
     * This triggers a refresh of all @wire adapters that use the recordId
     */
    refreshData() {
        // Notify the platform about the change and let the @wire handle the refresh
        getRecordNotifyChange([{recordId: this.recordId}]);
    }

    /**
     * Closes the approval/rejection modal
     */
    closeModal() {
        this.showModal = false;
    }

    /**
     * Updates the records displayed on the current page based on pagination settings
     */
    updateRecords() {
        const start = (this.currentPage - 1) * PAGE_SIZE;
        const end = start + PAGE_SIZE;
        this.records = this.allRecords.slice(start, end);
    }

    /**
     * Navigates to the next page of records
     */
    nextPage() {
        if (this.currentPage < this.totalPages) {
            this.currentPage++;
            this.updateRecords();
        }
    }

    /**
     * Navigates to the previous page of records
     */
    prevPage() {
        if (this.currentPage > 1) {
            this.currentPage--;
            this.updateRecords();
        }
    }

    /**
     * Determines if the Previous button should be disabled
     * @return {Boolean} True if on the first page, false otherwise
     */
    get disablePrevious() {
        return this.currentPage <= 1;
    }

    /**
     * Determines if the Next button should be disabled
     * @return {Boolean} True if on the last page, false otherwise
     */
    get disableNext() {
        return this.currentPage >= this.totalPages;
    }
}