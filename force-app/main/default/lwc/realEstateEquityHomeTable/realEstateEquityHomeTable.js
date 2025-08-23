import { LightningElement, wire, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getAllRealEstateEquityRecords from '@salesforce/apex/RealEstateEquityHomeController.getAllRealEstateEquityRecords';
import getApproverContacts from '@salesforce/apex/RealEstateEquityHomeController.getApproverContacts';
import { updateRecord, getRecordNotifyChange } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const PAGE_SIZE = 10;

export default class RealEstateEquityHomeTable extends NavigationMixin(LightningElement) {
    @track allRecords = [];
    @track filteredRecords = [];
    @track records = [];
    @track approvers = {
        'US Regional Real Estate IC': [],
        'Global Real Estate IC': []
    };
    @track currentPage = 1;
    @track totalPages = 0;
    @track showModal = false;
    @track selectedRecordId = null;
    @track selectedApproverId = null;
    @track selectedICType = 'US Regional Real Estate IC'; // Default tab
    @track debugMode = false; // Set to false in production
    @track isLoading = false; // Added loading state
    @track initialLoad = true; // Track initial load state
    
    // Multi-column sorting - store an array of sort criteria
    @track sortCriteria = [
        { field: 'Created_Date__c', direction: 'desc' },
        { field: 'Deal__r.Name', direction: 'asc' }
        
    ];
    
    error;
    
    // For template display purposes
    get approvers_US_Regional_Real_Estate_IC() {
        return this.approvers['US Regional Real Estate IC'] || [];
    }
    
    get approvers_Global_Real_Estate_IC() {
        return this.approvers['Global Real Estate IC'] || [];
    }
    
    // Compute sort icons and classes for column headers
    get dealNameSortInfo() {
        return this.getSortInfo('Deal__r.Name');
    }
    
    get createdDateSortInfo() {
        return this.getSortInfo('Created_Date__c');
    }
    
    // Helper to get the appropriate sort info for a field
    getSortInfo(field) {
        const sortItem = this.sortCriteria.find(item => item.field === field);
        
        if (!sortItem) {
            return {
                icon: 'utility:sort',
                sortClass: '',
                sortOrder: null
            };
        }
        
        const sortOrderIndex = this.sortCriteria.findIndex(item => item.field === field) + 1;
        const sortOrderBadge = this.sortCriteria.length > 1 ? sortOrderIndex : '';
        
        return {
            icon: sortItem.direction === 'asc' ? 'utility:arrowup' : 'utility:arrowdown',
            sortClass: 'slds-is-sorted',
            sortOrder: sortOrderBadge,
            sortOrderClass: sortOrderBadge ? 'slds-m-left_xx-small sort-order-badge' : ''
        };
    }
    
    connectedCallback() {
        // Initialize with default tab
        console.log('Component connected, initializing default tab');
        this.filterRecordsByICType();
        
        // Delay the initial approver fetch slightly to ensure records are filtered first
        setTimeout(() => {
            this.fetchApproversForCurrentTab();
        }, 100);
    }

    @wire(getAllRealEstateEquityRecords)
    wiredRecords({ error, data }) {
        if (data) {
            console.log('All records fetched:', data);
            this.allRecords = data.map(record => ({
                ...record,
                approverList: []
            }));
            
            this.filterRecordsByICType();
            
            // If this is initial load, fetch approvers immediately
            if (this.filteredRecords.length > 0 && 
                (!this.approvers[this.selectedICType] || this.approvers[this.selectedICType].length === 0)) {
                console.log('Initial load detected, fetching approvers for:', this.selectedICType);
                this.fetchApproversForCurrentTab();
            }
        } else if (error) {
            console.error('Error fetching records:', error);
            this.error = error;
            if (!this.initialLoad) {
                this.showToast('Error', 'Error fetching records: ' + this.reduceErrors(error), 'error');
            }
        }
    }

    handleActiveTabChange(event) {
        // No longer initial load after tab change
        this.initialLoad = false;
        
        // Get the selected tab value
        this.selectedICType = event.target.value;
        console.log('Tab changed to:', this.selectedICType);
        
        // Reset pagination
        this.currentPage = 1;
        
        // Filter records based on selected IC type
        this.filterRecordsByICType();
        
        // Always fetch approvers for the current tab to ensure we have the latest
        this.fetchApproversForCurrentTab();
    }
    
    filterRecordsByICType() {
        if (!this.allRecords || this.allRecords.length === 0) {
            console.log('No records to filter yet');
            return;
        }
        
        console.log('Filtering records for IC type:', this.selectedICType);
        this.filteredRecords = this.allRecords.filter(record => 
            record.IC__c === this.selectedICType
        );
        
        console.log('Filtered records count:', this.filteredRecords.length);
        this.totalPages = Math.ceil(this.filteredRecords.length / PAGE_SIZE);
        this.updateRecords();
        
        // If we already have approvers for this tab, update the buttons
        if (this.approvers[this.selectedICType] && this.approvers[this.selectedICType].length > 0) {
            console.log('Using cached approvers for', this.selectedICType);
            this.updateApproverButtons();
        }
    }
    
    fetchApproversForCurrentTab() {
        // Get the first record of the current tab to use for approver query
        if (this.filteredRecords.length > 0) {
            // Force a refresh of approvers even if we already have them
            this.selectedRecordId = null; // Reset first to force the wire to re-fire
            setTimeout(() => {
                this.selectedRecordId = this.filteredRecords[0].Id;
                console.log('Setting selectedRecordId to fetch approvers:', this.selectedRecordId);
            }, 0);
        } else {
            console.log('No filtered records available to fetch approvers');
            // Set selectedRecordId to null to prevent fetching approvers when no records
            this.selectedRecordId = null;
        }
    }

    @wire(getApproverContacts, { activityRecordId: '$selectedRecordId' })
    wiredApprovers({ error, data }) {
        if (data) {
            console.log('Approvers received from Apex for IC type:', this.selectedICType, JSON.stringify(data));
            
            // Store approvers by IC type
            if (!this.approvers[this.selectedICType]) {
                this.approvers[this.selectedICType] = [];
            }
            this.approvers[this.selectedICType] = data;
            
            // Update approver buttons for all records of the current type
            this.updateApproverButtons();
            
            // Update displayed records
            this.updateRecords();
            
            console.log('Updated approvers for', this.selectedICType, 'Count:', data.length);
            
            // Mark initial load as complete after successfully loading approvers
            this.initialLoad = false;
        } else if (error) {
            console.error('Error fetching approvers:', error);
            this.error = error;
            
            // Only show toast if it's not an empty record set during initial load
            if (!this.initialLoad && this.selectedRecordId) {
                const errorMsg = this.reduceErrors(error);
                // Don't show the "List has no rows" error
                if (!errorMsg.includes('List has no rows for assignment to SObject')) {
                    this.showToast('Error', 'Error fetching approvers: ' + errorMsg, 'error');
                }
            }
            
            // Mark initial load as complete
            this.initialLoad = false;
        }
    }
    
    updateApproverButtons() {
        if (!this.approvers[this.selectedICType] || this.approvers[this.selectedICType].length === 0) {
            console.log('No approvers available for', this.selectedICType);
            return;
        }
        
        console.log('Updating approver buttons for', this.filteredRecords.length, 'records with', 
                   this.approvers[this.selectedICType].length, 'approvers');
                   
        // Update in both filteredRecords and allRecords to ensure consistency
        this.filteredRecords = this.filteredRecords.map(record => {
            const updatedRecord = {
                ...record,
                approverList: this.getApproverButtons(record)
            };
            
            // Also update in allRecords
            const allRecordIndex = this.allRecords.findIndex(r => r.Id === record.Id);
            if (allRecordIndex !== -1) {
                this.allRecords[allRecordIndex] = updatedRecord;
            }
            
            return updatedRecord;
        });
    }

    getApproverButtons(record) {
        const currentApprovers = this.approvers[this.selectedICType] || [];
        return currentApprovers.map(approver => {
            const approverName = approver.Name;
            const isApproved = record.REE_IC_Approvers__c && 
                record.REE_IC_Approvers__c.split(',').map(name => name.trim()).includes(approverName);
            const isRejected = record.REE_IC_Rejectors__c && 
                record.REE_IC_Rejectors__c.split(',').map(name => name.trim()).includes(approverName);

            return {
                label: approver.Name,
                value: approver.Id,
                variant: this.getButtonColor(isApproved, isRejected)
            };
        });
    }

    getButtonColor(isApproved, isRejected) {
        if (isApproved) return 'success';
        if (isRejected) return 'destructive';
        return 'brand';
    }

    handleApproverSelection(event) {
        this.selectedRecordId = event.target.dataset.recordId;
        this.selectedApproverId = event.target.dataset.approverId;
        this.showModal = true;
    }

    // New method to handle multi-column sorting
    handleSort(event) {
        const field = event.currentTarget.dataset.field;
        const isMultiSort = event.shiftKey; // Use shift key for multi-sort
        
        // Find if this field is already in the sort criteria
        const existingIndex = this.sortCriteria.findIndex(item => item.field === field);
        
        if (existingIndex !== -1) {
            // Field already exists in sort criteria - toggle direction
            const newDirection = this.sortCriteria[existingIndex].direction === 'asc' ? 'desc' : 'asc';
            
            if (isMultiSort) {
                // Just update the direction for this field
                this.sortCriteria[existingIndex].direction = newDirection;
            } else {
                // Make this the only sort criterion
                this.sortCriteria = [{ field, direction: newDirection }];
            }
        } else {
            // Field doesn't exist in sort criteria yet
            if (isMultiSort && this.sortCriteria.length > 0) {
                // Add as additional sort criterion
                this.sortCriteria.push({ field, direction: 'asc' });
            } else {
                // Make this the only sort criterion
                this.sortCriteria = [{ field, direction: 'asc' }];
            }
        }
        
        console.log('Sort criteria updated:', JSON.stringify(this.sortCriteria));
        this.updateRecords();
    }
    
    // Helper method to get values from nested fields (e.g., "Deal__r.Name")
    getFieldValue(record, fieldPath) {
        const fields = fieldPath.split('.');
        let value = record;
        
        for (let i = 0; i < fields.length; i++) {
            if (value === null || value === undefined) {
                return null;
            }
            value = value[fields[i]];
        }
        
        return value;
    }
    
    // Sort records based on multiple sort criteria
    sortRecords(records) {
        const cloneData = [...records];
        
        cloneData.sort((a, b) => {
            // Loop through all sort criteria in order
            for (const criterion of this.sortCriteria) {
                const { field, direction } = criterion;
                
                const valueA = this.getFieldValue(a, field) || '';
                const valueB = this.getFieldValue(b, field) || '';
                
                // Handle date values
                if (field === 'Created_Date__c') {
                    const dateA = valueA ? new Date(valueA) : new Date(0);
                    const dateB = valueB ? new Date(valueB) : new Date(0);
                    
                    const dateDiff = direction === 'asc' ? dateA - dateB : dateB - dateA;
                    
                    if (dateDiff !== 0) {
                        return dateDiff; // Return if there's a difference, otherwise check next criterion
                    }
                } else {
                    // Handle string values (case-insensitive)
                    const stringA = valueA.toString().toLowerCase();
                    const stringB = valueB.toString().toLowerCase();
                    
                    const stringCompare = direction === 'asc' 
                        ? stringA.localeCompare(stringB)
                        : stringB.localeCompare(stringA);
                    
                    if (stringCompare !== 0) {
                        return stringCompare; // Return if there's a difference
                    }
                }
            }
            
            return 0; // If all criteria are equal
        });
        
        return cloneData;
    }

    handleApprovalDecision(event) {
        // Set loading state
        this.isLoading = true;
        console.log('Loading state set to:', this.isLoading);
        
        const decision = event.target.dataset.decision;
        const activityRecord = this.allRecords.find(r => r.Id === this.selectedRecordId);
        const approver = this.approvers[this.selectedICType].find(a => a.Id === this.selectedApproverId);
        const approverName = approver.Name;

        // Create a backup copy of the original record before modification
        const originalRecord = JSON.parse(JSON.stringify(activityRecord));

        const fields = {
            Id: this.selectedRecordId,
            REE_IC_Approvers__c: activityRecord.REE_IC_Approvers__c || '',
            REE_IC_Rejectors__c: activityRecord.REE_IC_Rejectors__c || ''
        };

        // Split into separate arrays and remove empty entries
        let approversList = fields.REE_IC_Approvers__c ? 
            fields.REE_IC_Approvers__c.split(',').map(name => name.trim()).filter(name => name) : [];
        let rejectorsList = fields.REE_IC_Rejectors__c ? 
            fields.REE_IC_Rejectors__c.split(',').map(name => name.trim()).filter(name => name) : [];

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

        // Convert arrays back to strings with proper formatting
        fields.REE_IC_Approvers__c = approversList.length > 0 ? 
            approversList.join(', ') : '';
        fields.REE_IC_Rejectors__c = rejectorsList.length > 0 ? 
            rejectorsList.join(', ') : '';

        // Close modal but keep loading state
        this.showModal = false;

        // Temporarily update UI optimistically
        const recordIndex = this.allRecords.findIndex(r => r.Id === this.selectedRecordId);
        if (recordIndex !== -1) {
            const updatedRecord = { 
                ...this.allRecords[recordIndex],
                REE_IC_Approvers__c: fields.REE_IC_Approvers__c,
                REE_IC_Rejectors__c: fields.REE_IC_Rejectors__c
            };
            updatedRecord.approverList = this.getApproverButtons(updatedRecord);
            this.allRecords[recordIndex] = updatedRecord;
            
            // Also update in the filtered records
            const filteredIndex = this.filteredRecords.findIndex(r => r.Id === this.selectedRecordId);
            if (filteredIndex !== -1) {
                this.filteredRecords[filteredIndex] = updatedRecord;
            }
            
            this.updateRecords();
        }

        // Server update
        updateRecord({ fields })
            .then(() => {
                getRecordNotifyChange([{recordId: this.selectedRecordId}]);
                console.log('Record updated successfully');
                this.showToast('Success', 'Record updated successfully', 'success');
                this.isLoading = false;
            })
            .catch(error => {
                console.error('Error updating record:', error);
                
                // Log the full error object for debugging
                if (this.debugMode) {
                    console.log('Full error object:', JSON.stringify(error));
                    if (error.body && error.body.output) {
                        console.log('Error output:', JSON.stringify(error.body.output));
                    }
                }
                
                // Try to extract the most helpful error message using our enhanced reduceErrors method
                const errorMessage = this.reduceErrors(error);
                
                // Show toast with detailed error message
                this.showToast('Update Failed', errorMessage, 'error');
                
                // Revert the local state to the original values
                if (recordIndex !== -1) {
                    this.allRecords[recordIndex] = originalRecord;
                    
                    const filteredIndex = this.filteredRecords.findIndex(r => r.Id === this.selectedRecordId);
                    if (filteredIndex !== -1) {
                        this.filteredRecords[filteredIndex] = originalRecord;
                    }
                    
                    this.updateRecords();
                }
                
                // Make sure we still have approver buttons visible after error
                this.updateApproverButtons();
                this.isLoading = false;
            });
    }

    // Enhanced error message handling to capture Salesforce validation errors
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

    // Toast message helper
    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant
            })
        );
    }

    closeModal() {
        this.showModal = false;
    }

    updateRecords() {
        // First, sort the filtered records
        const sortedRecords = this.sortRecords(this.filteredRecords);
        
        // Then apply pagination
        const start = (this.currentPage - 1) * PAGE_SIZE;
        const end = start + PAGE_SIZE;
        this.records = sortedRecords.slice(start, end);
    }

    nextPage() {
        if (this.currentPage < this.totalPages) {
            this.currentPage++;
            this.updateRecords();
        }
    }

    prevPage() {
        if (this.currentPage > 1) {
            this.currentPage--;
            this.updateRecords();
        }
    }

    get disablePrevious() {
        return this.currentPage <= 1;
    }

    get disableNext() {
        return this.currentPage >= this.totalPages;
    }

    navigateToDeal(event) {
        const dealId = event.currentTarget.dataset.dealId;
        
        // Navigate to the Deal record page
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: dealId,
                objectApiName: 'CT_PE__Project__c',
                actionName: 'view'
            }
        });
    }
}