import { LightningElement, track, api, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import fetchTerritorySplit from '@salesforce/apex/KCS_TerritorySplitController.fetchTerritorySplit';
import saveTerritorySplit from '@salesforce/apex/KCS_TerritorySplitController.saveTerritorySplit';
import deleteTerritorySplit from '@salesforce/apex/KCS_TerritorySplitController.deleteTerritorySplit';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import PIPELINE_REGIONAL_SPLIT_OBJECT from '@salesforce/schema/Pipeline_Regional_Split__c';
import SALES_CHANNEL_FIELD from '@salesforce/schema/Pipeline_Regional_Split__c.Sales_Channel__c';
import TERRITORY_FIELD from '@salesforce/schema/Pipeline_Regional_Split__c.Territory__c';

export default class KCS_UpdateTerritorySplit extends NavigationMixin(LightningElement) {
    @api recordId;
    @track rawTerritorySplit = [];
    @track showModal = false;
    @track modalHeader = '';
    @track modalBody = '';
    @track showConfirmModal = false;
    wiredTerritorySplitResult
    showSpinner = false;
    isDuplicate;
    keyIndex = 0;
    @track itemList = [
        {
            id: 0
        }
    ];

     // Define columns with delete action
    columns = [  
        { label: 'Sales Channel', fieldName: 'Sales_Channel_Label', type: 'text' },
        { label: 'Territory', fieldName: 'Territory_Label', type: 'text' },
       
        {
            label: 'Actions',
            type: 'action',
            fixedWidth: 100,
            typeAttributes: {
                rowActions: [
                   // { label: 'Edit', name: 'edit' }
                    { label: 'Delete', name: 'delete' }
                ]
            }
        }
    ];

    // Use wired method to fetch Territory Split data from apex based on opportunity Id
    @wire(fetchTerritorySplit, { opportunityId: '$recordId' })
        wiredTerritorySplit(result) {
            this.wiredTerritorySplitResult = result;
            if (result.data) {
                this.rawTerritorySplit = result.data;
            } else if (result.error) {
                this.showToast('Error', result.error.body.message, 'error');
            }
        }

    get territorySplit() {
        // Only map when both picklists are loaded
        if (
            this.salesChannelPicklist && this.salesChannelPicklist.data &&
            this.territoryPicklist && this.territoryPicklist.data
        ) {
            return this.rawTerritorySplit.map(territory => {
                return {
                    ...territory,
                    Sales_Channel_Label: this.getPicklistLabel('salesChannelPicklist', territory.Sales_Channel__c),
                    Territory_Label: this.getPicklistLabel('territoryPicklist', territory.Territory__c)
                };
            });
        }
        return [];
    }

    getPicklistLabel(picklistName, value) {
        const picklist = this[picklistName];
        if (picklist && picklist.data && picklist.data.values) {
            const match = picklist.data.values.find(opt => opt.value === value);
            return match ? match.label : value;
        }
        return value;
    }

    @wire(getObjectInfo, { objectApiName: PIPELINE_REGIONAL_SPLIT_OBJECT })
    objectInfo;

    @wire(getPicklistValues, { recordTypeId: '$objectInfo.data.defaultRecordTypeId', fieldApiName: SALES_CHANNEL_FIELD })
    salesChannelPicklist;

    @wire(getPicklistValues, { recordTypeId: '$objectInfo.data.defaultRecordTypeId', fieldApiName: TERRITORY_FIELD })
    territoryPicklist;

    handleAddButtonClick() {
        this.itemList = [
            {
                id: 0
            }
        ];
        this.showModal = true;
    }

    closeModal() {
        this.showModal = false;
    }
   /* handleSuccess() {
        this.showToast('Success', 'Territory Split added successfully!', 'success');
        this.showModal = false;
        return refreshApex(this.wiredTerritorySplitResult);
    }*/
    handleRowAction(event) {
        const action = event.detail.action;
        const row = event.detail.row;

        switch (action.name) {
            case 'delete':
                this.deleteTerritorySplit(row.Id);
                break;
            default:
                break;
        }
    }

    showToast(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(evt);
    }

    deleteTerritorySplit(territorySplitIds) {
        if (territorySplitIds.length === 0) {
            this.showToast('Info', 'There are no Territory Splits to remove.', 'info');
            return;
        }

        deleteTerritorySplit({ territorySplitIds: territorySplitIds })
            .then(() => {
                this.showToast('Success', 'Territory Split deleted successfully!', 'success');
                return refreshApex(this.wiredTerritorySplitResult);
            })
            .catch(error => {
                this.showToast('Error', error.body.message, 'error');
            });
    }

    handleRemoveAllButtonClick() {
        if (this.territorySplit.length === 0) {
            this.showToast('Info', 'There are no Territory Splits to remove.', 'info');
            return;
        }

        this.modalHeader = 'Remove all territory splits?';
        this.modalBody = `You're about to remove all Territories from the Territory Split for "${this.recordId}". Are you sure you want to proceed?`;
        this.showConfirmModal = true;
    }

    handleConfirm() {
        this.showConfirmModal = false;
        const territorySplitIds = this.territorySplit.map(territory => territory.Id);
        this.removeAllTerritorySplits(territorySplitIds);
    }

    handleCancel() {
        this.showConfirmModal = false;
    }

    removeAllTerritorySplits(territorySplitIds) {
        deleteTerritorySplit({ territorySplitIds: territorySplitIds })
            .then(() => {
                this.showToast('Success', 'All Territory Splits deleted successfully!', 'success');
                this.territorySplit = [];
                return refreshApex(this.wiredTerritorySplitResult);
            })
            .catch(error => {
                this.showToast('Error', error.body.message, 'error');
            });
    }

    addRow() {
        ++this.keyIndex;
        var newItem = [{ id: this.keyIndex }];
        this.itemList = this.itemList.concat(newItem);
    }

    removeRow(event) {
        const rowId = parseInt(event.target.dataset.id, 10);
        if (this.itemList.length > 1 ) {
            this.itemList = this.itemList.filter(item => item.id !== rowId);
        } else {
            //this.showToast('Info', 'Cannot remove more rows.', 'info');
            //this.itemList.pop();
            this.showModal = false;
        }
    }
    
    insertTerritorySplit(territorySplit) {
        saveTerritorySplit({ opportunityId: this.recordId, territorySplits: territorySplit })
            .then(result => {
                this.isDuplicate = result;
                //console.log('duplicate value---',this.isDuplicate);
                if(this.isDuplicate != true){
                this.showSpinner = false;
                this.showToast('Success', 'Territory Split record was updated successfully', 'success');
                this.showModal = false;
                return refreshApex(this.wiredTerritorySplitResult);
                } else if(this.isDuplicate == true){
                   
                        this.showToast('Error', 'Duplicate Sales Channel and Territory combination found', 'error');
                        this.showModal = true;
                        this.showSpinner = false;
                    }
                
            })
            .catch(error => {
                this.showSpinner = false;
                this.showToast('Error', error.body.pageErrors[0].message, 'error');
            });
    }

    Save() {
        this.showSpinner = true;
        let territorySplitList = [];
        let uniqueRowSet = new Set();
        
        const recordEditForms = this.template.querySelectorAll('lightning-record-edit-form');
        
        recordEditForms.forEach(element => {
            const inputFields = element.querySelectorAll('lightning-input-field');
            let fieldValues = {};
            inputFields.forEach(field => {
                fieldValues[field.fieldName] = field.value;
            });
    
            let key = `${fieldValues['Sales_Channel__c']}-${fieldValues['Territory__c']}`;
            if (!uniqueRowSet.has(key)) {
                uniqueRowSet.add(key);
                territorySplitList.push(fieldValues);

                console.log('fieldValues:', fieldValues);
            }

        });
        
        // Check if all fields are filled, then proceed with saving
        let isValid = true;
        territorySplitList.forEach(territory => {
            // Check if any required field is empty
            if (!territory.Sales_Channel__c || !territory.Territory__c) {
                isValid = false;
            }
        });
        
        if (isValid) {
           // console.log('InsertTerritory',territorySplitList);
            this.insertTerritorySplit(territorySplitList);
            
        } else {
            // Show error toast message if validation fails
            this.showToast('Error creating record', 'Please enter all the required fields', 'error');
            this.showSpinner = false; 
        }
    }

}