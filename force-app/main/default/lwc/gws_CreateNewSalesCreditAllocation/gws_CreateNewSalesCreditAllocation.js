import { LightningElement, api, track, wire } from 'lwc';
import { NavigationMixin, CurrentPageReference  } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import validateSCAllocationRecords from '@salesforce/apex/GWS_CreateSCAllocationController.validateSCAllocationRecords';
import upsertSCAllocationList from '@salesforce/apex/GWS_CreateSCAllocationController.upsertSCAllocationList';
import fetchSCAllocations from '@salesforce/apex/GWS_CreateSCAllocationController.fetchSCAllocations';
import fetchSCAllocationDetails from '@salesforce/apex/GWS_CreateSCAllocationController.fetchSCAllocationRecord';
import deleteSCAllocation from '@salesforce/apex/GWS_CreateSCAllocationController.deleteSCAllocation';
// import CSS from staticresources
import modalContainerCss from '@salesforce/resourceUrl/ModalContainerCss';
import { loadStyle } from 'lightning/platformResourceLoader';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import GWS_SALES_CREDIT_ALLOCATION_RULES_OBJECT from '@salesforce/schema/GWS_Sales_Credit_Allocation_Rules__c';
import GWS_SALES_CHANNEL_FIELD from '@salesforce/schema/GWS_Sales_Credit_Allocation_Rules__c.GWS_Sales_Channel__c';
import GWS_TERRITORY_FIELD from '@salesforce/schema/GWS_Sales_Credit_Allocation_Rules__c.GWS_Territory__c';

export default class gws_CreateNewSalesCreditAllocation extends NavigationMixin(LightningElement) {
    showFirstScreen = true;
    showSecondScreen = false;
    showModal = false;
    disableFirstScreen = false;
    disableCompany = true;
    hidePrevious = false;
    ruleType = '';
    product = '';
    currency = '';
    companyId = '';
    scaRecordTypeId = '';
    selectedSalesChannelValue = '';
    selectedTerritoryValue = '';
    scaRecordId;
    keyIndex = 0;

    @api recordId;
    @api objectApiName;
    @api addressData;

    @track itemList;
    @track existingRMRecords = []; // Initialize as an empty array
    @track existingTerritoryrecords = []; // Initialize as an empty array
    @track salesChannelOptions = [];
    @track territoryOptions = {};
    @track rulesToBeDeleted = [];
    
    @wire(getObjectInfo, { objectApiName: GWS_SALES_CREDIT_ALLOCATION_RULES_OBJECT })
    objectInfo;

    @wire(getPicklistValues, { recordTypeId: '$objectInfo.data.defaultRecordTypeId', fieldApiName: GWS_SALES_CHANNEL_FIELD })
    wiredSalesChannelValues({ error, data }) {
        if (data) {
            this.salesChannelOptions = data.values.map(option => ({
                label: option.label,
                value: option.value
            }));
        } else if (error) {
            console.error('Error fetching Sales Channel picklist values:', error);
        }
    }

    @wire(getPicklistValues, { recordTypeId: '$objectInfo.data.defaultRecordTypeId', fieldApiName: GWS_TERRITORY_FIELD })
    wiredTerritoryValues({ error, data }) {
        if (data) {
            // Initialize territoryOptions as an empty object
            this.territoryOptions = {};

            // Iterate over controllerValues using Object.keys()
            Object.keys(data.controllerValues).forEach(controllerKey => {
                const controllerValue = data.controllerValues[controllerKey];

                // Filter and map territory options based on the validFor property
                this.territoryOptions[controllerKey] = data.values
                    .filter(option => option.validFor.includes(controllerValue))
                    .map(option => ({
                        label: option.label,
                        value: option.value
                    }));
            });
        } else if (error) {
            console.error('Error fetching Territory picklist values:', error);
        }
    }

    @wire(CurrentPageReference)
    currentPageReference;

    connectedCallback() {
        loadStyle(this, modalContainerCss);
        if(!this.recordId) {
            this.recordId = this.currentPageReference && this.currentPageReference.state.recordId;
        }
        // Check if recordId is available and starts with 001
        if (this.recordId && this.recordId.substring(0, 3) !== '001') {
            this.scaRecordId = this.recordId;
            this.extractRequiredDetailsFromSCA();
        } else if(this.recordId) {
            this.companyId = this.recordId;
        } else if(!this.recordId) {
            this.disableCompany = false;
        }
        // !!!!! this.addressData : {"type":"standard__recordPage","attributes":{"recordId":"001Dv00003PPOWqIAP","objectApiName":"Account","actionName":"view"},"state":{}}
        // check if this.addressData is a string or object
        if (typeof(this.addressData) == "string") {
            // convert the string to an object
            this.addressData = JSON.parse(this.addressData);
        }
        // Read the this.addressData object and if the objectApiName is Account, set the companyId
        if (this.addressData && this.addressData.attributes && this.addressData.attributes.objectApiName === 'Account') {
            this.companyId = this.addressData.attributes.recordId;
            this.disableCompany = true;
        }
        if (!this.existingRMRecords) {
            this.existingRMRecords = [];
        }
        if (!this.existingTerritoryrecords) {
            this.existingTerritoryrecords = [];
        }
    }

    /**
     * Extracts required details from the SCA record.
     * Calls the Apex method to fetch the details from the SCA record.
     */
    extractRequiredDetailsFromSCA() {
        // Call the Apex method to fetch the details from the SCA record
        fetchSCAllocationDetails({ scaRecordId : this.scaRecordId })
            .then(result => {
                if (result.length > 0) {
                    const scaRecord = result[0];
                    this.product = scaRecord.GWS_Product__c;
                    this.currency = scaRecord.CurrencyIsoCode;
                    this.companyId = scaRecord.GWS_Company_ID__c;
                    this.showFirstScreen = true;
                    this.showSecondScreen = true;
                    this.disableFirstScreen = true;
                    this.showModal = true;
                    this.hidePrevious = true;
                    this.loadExistingRecords();
                }
            })
            .catch(error => {
                console.error('Error fetching SCA record:', error);
            });
    }

    /**
     * Handles changes in input fields and updates corresponding variables.
     */
    handleChange(event) {
        const fieldvalue = event.target.value;
        const fieldname = event.target.dataset.name;
        if (fieldname === 'product') {
            this.product = fieldvalue;
        } else if (fieldname === 'currency') {
            this.currency = fieldvalue;
        } else if (fieldname === 'company') {
            this.companyId = fieldvalue;
        }
    }

    /**
     * Navigates back to the Account record page.
     */
    handleCancel() {
        // check if this.addressData is a string or object
        if (typeof(this.addressData) == "string") {
            // convert the string to an object
            this.addressData = JSON.parse(this.addressData);
        }

        if(this.addressData) {
            this[NavigationMixin.Navigate](this.addressData);
        } else if (this.scaRecordId) {
            // If the component is triggered from an SCA record, navigate to the SCA record page
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    objectApiName: 'GWS_Sales_Credit_Allocation_Rules__c',
                    recordId: this.scaRecordId,
                    actionName: 'view'
                }
            });
        } else if (this.companyId) {
            // If the component is triggered from an Account record, navigate to the Account record page
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    objectApiName: 'Account',
                    recordId: this.companyId,
                    actionName: 'view'
                }
            });
        } else {
            // If no specific record context is available, navigate to the default object home page
            this[NavigationMixin.Navigate]({
                type: 'standard__objectPage',
                attributes: {
                    objectApiName: 'GWS_Sales_Credit_Allocation_Rules__c',
                    actionName: 'home'
                }
            });
        }
    }

    /**
     * Navigates to the previous screen.
     */
    handlePrevious() {
        this.showFirstScreen = true;
        this.showSecondScreen = false;
        this.disableFirstScreen = false;
    }

    /**
     * Validates required fields and navigates to the next screen.
     */
    handleNext() {
        if (!this.product || !this.currency) {
            this.showToast('Error', 'Please enter all the required fields', 'error');
            return;
        }
        this.loadExistingRecords();
        this.showSecondScreen = true;
        this.showFirstScreen = true;
        this.disableFirstScreen = true;
    }

    /**
     * Validates and submits the Sales Credit Allocation records.
     */
    async handleSubmit() {

        let isValid = true;
        let errorMessage = '';
        let updatedItemsList = [];
        
        for (let i = 0; i < this.existingRMRecords.length; i++) {
            const item = this.existingRMRecords[i];
            if (item.GWS_Rule_Type__c == "RM" && (!item.GWS_RM__c || !item.GWS_RM_Percent__c)) {
                isValid = false;
                errorMessage = 'Please enter all the required fields for RM row.';
                break;
            }
        }

        for (let i = 0; i < this.existingTerritoryrecords.length; i++) {
            const item = this.existingTerritoryrecords[i];
            if (!item.GWS_Territory__c || !item.GWS_Territory_Percent__c || !item.GWS_Sales_Channel__c) {
                isValid = false;
                errorMessage = 'Please enter all the required fields for Territory row.';
                break;
            }
        }
       
        if (!isValid) {
            this.showToast('Error', errorMessage, 'error');
            return;
        }

        const noDuplicates =  this.validateDuplicateEntries();
        if (!noDuplicates) {
            return;
        }

        updatedItemsList = this.existingRMRecords.map(item => ({
            GWS_Product__c: this.product,
            CurrencyIsoCode: this.currency,
            GWS_Company_ID__c: this.companyId,
            GWS_RM__c: item.GWS_RM__c,
            GWS_RM_Percent__c: item.GWS_RM_Percent__c,
            GWS_Sales_Channel__c: item.GWS_Sales_Channel__c,
            GWS_Territory__c: item.GWS_Territory__c,
            GWS_Territory_Percent__c: item.GWS_Territory_Percent__c,
            GWS_Rule_Type__c: item.GWS_Rule_Type__c,
            Id: item.id.length > 3 ? item.id : null
        }));

        updatedItemsList = updatedItemsList.concat(this.existingTerritoryrecords.map(item => ({
            GWS_Product__c: this.product,
            CurrencyIsoCode: this.currency,
            GWS_Company_ID__c: this.companyId,
            GWS_RM__c: item.GWS_RM__c,
            GWS_RM_Percent__c: item.GWS_RM_Percent__c,
            GWS_Sales_Channel__c: item.GWS_Sales_Channel__c,
            GWS_Territory__c: item.GWS_Territory__c,
            GWS_Territory_Percent__c: item.GWS_Territory_Percent__c,
            GWS_Rule_Type__c: item.GWS_Rule_Type__c,
            Id: item.id.length > 3 ? item.id : null
        })));

        // Call the Apex method to validate and save the records
        try {
            const result = await validateSCAllocationRecords({ scAllocationsString: JSON.stringify(updatedItemsList) });
            if (result === true) {
                await this.upsertSCArulesList(updatedItemsList);
            }
            if (this.rulesToBeDeleted.length > 0) {
                await this.removeRulesFromDB(this.rulesToBeDeleted);
            } 
            const url = `/lightning/r/Account/${this.companyId}/related/Sales_Credit_Allocation_Rules__r/view`;
            window.open(url, '_self');
        } catch (error) {
            this.showToast('Error', error.body.message, 'error');
        }
    }

    /**
     * Inserts or updates the Sales Credit Allocation records in the database.
     */
    async upsertSCArulesList() {
        try {
            let updatedItemsList = [];
            // Filter the existing records to only include those that are new or changed
            const filteredRecords = this.existingRMRecords.filter(item => item.isNewOrChanged);
            // Filter the existingTerritoryrecords that are new or changed and add to the filteredRecords
            const filteredTerritoryRecords = this.existingTerritoryrecords.filter(item => item.isNewOrChanged);
            // Combine the filtered RM and Territory records
            filteredRecords.push(...filteredTerritoryRecords);
            updatedItemsList = filteredRecords.map(item => ({
                GWS_Product__c: this.product,
                CurrencyIsoCode: this.currency,
                GWS_Company_ID__c: this.companyId,
                GWS_RM__c: item.GWS_RM__c,
                GWS_RM_Percent__c: item.GWS_RM_Percent__c,
                GWS_Sales_Channel__c: item.GWS_Sales_Channel__c,
                GWS_Territory__c: item.GWS_Territory__c,
                GWS_Territory_Percent__c: item.GWS_Territory_Percent__c,
                GWS_Rule_Type__c: item.GWS_Rule_Type__c,
                Id: item.id.length > 3 ? item.id : null,
            }));

            // Convert the filtered records to a JSON string
            const scAllocationString = JSON.stringify(updatedItemsList);
            // Call the Apex method to upsert the records
            await upsertSCAllocationList({ 
                    scAllocationsString: scAllocationString, 
                });
            this.showToast('Success', 'Sales Credit Allocation Rules created/updated successfully.', 'success');
            // const url = `/lightning/r/Account/${this.companyId}/related/Sales_Credit_Allocation_Rules__r/view`;
            // window.open(url, '_self');
        } catch (error) {
            this.showToast('Error', error.body.message, 'error');
        }
    }

    async removeRulesFromDB(rulesToBeDeleted) {
        try {
            await deleteSCAllocation({ scAllocationIdList: rulesToBeDeleted });
            this.showToast('Success', 'Sales Credit Allocation Rules deleted successfully.', 'success');
            // const url = `/lightning/r/Account/${this.companyId}/related/Sales_Credit_Allocation_Rules__r/view`;
            // window.open(url, '_self');
        } catch (error) {
            this.showToast('Error', error.body.message, 'error');
        }
    }

    /**
     * Handles changes in the Rule Type picklist and initializes the item list.
     */
    handleRuleTypeChange(event) {
        this.ruleType = event.detail.value;
        this.showModal = true;
    }

    /**
     * Handles changes in the Territory table and updates the corresponding records.
     */
    handleTerritoryTableChanges(event) {
        const fieldName = event.target.fieldName;
        const rowId = event.target.dataset.id;
        const fieldValue = event.target.value;

        this.existingTerritoryrecords = this.existingTerritoryrecords.map(item => {
            if (item.id == rowId) {
                item[fieldName] = fieldValue;
                item.isNewOrChanged = true;
            }
            return item;
        });
        this.validateDuplicateEntries();
    }

    /**
     * Handles changes in the RM table and updates the corresponding records.
     */
    hanldeRMTableChanges(event) {
        const fieldName = event.target.fieldName;
        const rowId = event.target.dataset.id;
        const fieldValue = event.target.value;
        const index = event.target.dataset.indx;
        this.existingRMRecords = this.existingRMRecords.map(item => {
            if (item.id == rowId) {
                item[fieldName] = fieldValue;
                item.isNewOrChanged = true;
            }
            return item;
        });
        this.validateDuplicateEntries();
    }

    /**
     * Adds a new row to the RM or Territory table based on the rule type.
     */
    addRow() {
        ++this.keyIndex;
        const newItem = {
            id: this.keyIndex,
            isRM: this.ruleType === 'RM',
            isTerritory: this.ruleType === 'Territory',
            GWS_Rule_Type__c: this.ruleType,
            GWS_RM__c: '',
            GWS_RM_Percent__c: '',
            GWS_Sales_Channel__c: '',
            GWS_Territory__c: '',
            GWS_Territory_Percent__c: '',
            lockedType: null,
            isRmDisabled: this.ruleType === 'Territory',
            isTerritoryDisabled: this.ruleType === 'RM',
            isNewOrChanged : true
        };

        if (this.ruleType === 'RM') {
            this.existingRMRecords = [...this.existingRMRecords, newItem];
        } else if (this.ruleType === 'Territory') {
            this.existingTerritoryrecords = [...this.existingTerritoryrecords, newItem];
        }
        this.showModal = true;
    }

    /**
     * Removes a row from the RM or Territory table or deletes it from the database.
     */
    removeRow(event) {
        const rowId = event.target.dataset.id;
        const ruleType = event.target.dataset.ruletype;
        const index = event.target.dataset.index;

        // Collect all the Ids to be deleted which have length > 3 in rulesToBeDeleted
        if (rowId.length > 3) {
            this.rulesToBeDeleted.push(rowId);
        }
        // Remove the row from the existingRMRecords or existingTerritoryrecords array                                                                       
        if (ruleType === 'RM') {
            this.existingRMRecords.splice(index, 1);
            this.existingRMRecords = [...this.existingRMRecords];
        } else if (ruleType === 'Territory') {
            this.existingTerritoryrecords.splice(index, 1);
            this.existingTerritoryrecords = [...this.existingTerritoryrecords];
        }
    }

    /**
     * Displays a toast message.
     */
    showToast(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(evt);
    }

    /**
     * Validates duplicate entries in RM or Territory records.
     */
    validateDuplicateEntries() {
        let isDuplicate = false;
        let errorMessage = '';
        if (this.ruleType === 'RM') {
            let rmSet = new Set();

            for (let item of this.existingRMRecords) {
                if (item.GWS_RM__c) {
                    if (rmSet.has(item.GWS_RM__c)) {
                        isDuplicate = true;
                        errorMessage = 'Same RM cannot be allocated multiple times for the same company';
                        //item.GWS_RM__c = '';
                        break;
                    }
                    rmSet.add(item.GWS_RM__c);
                }
            }
        } else if (this.ruleType === 'Territory') {
            let territorySet = new Set();
            for (let item of this.existingTerritoryrecords) {
                if (item.GWS_Sales_Channel__c && item.GWS_Territory__c) {
                    let key = `${item.GWS_Sales_Channel__c}_${item.GWS_Territory__c}`;
                    if (territorySet.has(key)) {
                        isDuplicate = true;
                        errorMessage = 'Same Sales Channel and Territory combination should not be allocated for the same company';
                        break;
                    }
                    territorySet.add(key);
                }
            }
        }
        if (isDuplicate) {
            this.showToast('Error', errorMessage, 'error');
            return false;
        }
        return true;
    }

    /**
     * Loads existing RM and Territory records from the server.
     */
    loadExistingRecords() {
        fetchSCAllocations({ companyId: this.companyId, productId: this.product, currencyCode: this.currency })
            .then(result => {
                if(result.length > 0) {
                    this.existingRMRecords = [];
                    this.existingTerritoryrecords = [];
                }
                // check this.existingRMRecords is null or length is 0 
                if(this.existingRMRecords.length == 0){
                    this.existingRMRecords = result.filter(item => item.GWS_Rule_Type__c === 'RM').map(item => ({
                        id: item.Id,
                        isRM: item.GWS_Rule_Type__c === 'RM',
                        Name: item.Name,
                        GWS_Rule_Type__c: item.GWS_Rule_Type__c,
                        GWS_RM__c: item.GWS_RM__c,
                        rmName : item.GWS_RM__r.Name,
                        GWS_RM_Percent__c: item.GWS_RM_Percent__c,
                        LastModifiedById: item.LastModifiedById,
                        LastModifiedDate: item.LastModifiedDate,
                        LastModifiedByName: item.LastModifiedBy.Name
                    }));
                }
                if(this.existingTerritoryrecords.length == 0) {
                    this.existingTerritoryrecords = result.filter(item => item.GWS_Rule_Type__c === 'Territory').map(item => ({
                        id: item.Id,
                        Name: item.Name,
                        isTerritory: item.GWS_Rule_Type__c === 'Territory',
                        GWS_Rule_Type__c: item.GWS_Rule_Type__c,
                        GWS_Sales_Channel__c: item.GWS_Sales_Channel__c,
                        GWS_Territory__c: item.GWS_Territory__c,
                        GWS_Territory_Percent__c: item.GWS_Territory_Percent__c,
                        // Fill the variable availableTerritoryOptions with the corresponding options
                        availableTerritoryOptions: this.territoryOptions[item.GWS_Sales_Channel__c] || [],
                        LastModifiedById: item.LastModifiedById,
                        LastModifiedDate: item.LastModifiedDate,
                        LastModifiedByName: item.LastModifiedBy.Name
                    }));
                }
                this.showModal = true;
            }).catch(error => {
                this.showToast('Error', error.body.message, 'error');
            }
        );
    }

    /**
     * Handles changes in the Sales Channel picklist and updates the available Territory options.
     */
    handleSalesChannelChange(event) {
        const recordId = event.target.dataset.id;
        const selectedValue = event.detail.value;
        // Update the corresponding record in existingTerritoryrecords
        const recordIndex = this.existingTerritoryrecords.findIndex(record => record.id == recordId);
        if (recordIndex !== -1) {
            this.existingTerritoryrecords[recordIndex].GWS_Sales_Channel__c = selectedValue;

            // Ensure territoryOptions[selectedValue] exists and update availableTerritoryOptions
            this.existingTerritoryrecords[recordIndex].availableTerritoryOptions = this.territoryOptions[selectedValue] || [];

            // Reset the Territory field value
            this.existingTerritoryrecords[recordIndex].GWS_Territory__c = '';
        }

        // Trigger UI update
        this.existingTerritoryrecords = [...this.existingTerritoryrecords];
    }

    /**
     * Handles changes in the Territory picklist and updates the corresponding record.
     */
    handleTerritoryChange(event) {
        const recordId = event.target.dataset.id;
        const selectedValue = event.detail.value;

        // Update the corresponding record in existingTerritoryrecords
        const recordIndex = this.existingTerritoryrecords.findIndex(record => record.id == recordId);
        if (recordIndex !== -1) {
            this.existingTerritoryrecords[recordIndex].GWS_Territory__c = selectedValue;
        }
    }
}