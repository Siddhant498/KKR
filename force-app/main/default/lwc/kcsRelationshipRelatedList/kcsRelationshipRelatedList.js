import {LightningElement, api, wire, track} from 'lwc';
 
import getRelationshipRecords from '@salesforce/apex/kcsRelationshipRelatedList.getRelationshipRecords';
import { updateRecord } from 'lightning/uiRecordApi';

import { NavigationMixin } from 'lightning/navigation';

import relationship_Delete_Modal from 'c/kcsRelationshipDeleteModal';

import relationship_New_Modal from 'c/kcsRelationshipNewModal';

import relationship_Record_Modal from 'c/kcsRelationshipRecordForm';

import relationship_Notes from 'c/kcsRelationshipNotes';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class KcsRelationshipRelatedList extends NavigationMixin(LightningElement) {
    @api recordId;
    @track handleFetchData = [];
    @track sortBy;     
    @track sortDirection;
    @track draftValues = [];
    @track columns = [];
    showSpinner = false;
    totalCount = 0;
    limit = 10;
    @track kkrRelationshipData = [];


    get sobjectLabelPlural() {
        return 'KKR Relationships';
    }

    get iconName(){
        return this.recordId.startsWith('001') ? 'standard:account' : 'standard:contact';
    }
 
    get numOfRecords() {
        return `(${this.handleFetchData.length})`;
    }
 
    connectedCallback() {
        this.sortedData = [...this.kkrRelationshipData];
        this.sortData(this.sortedBy, this.sortedDirection);
        const isAccount = this.recordId?.startsWith('001');
        const isContact = this.recordId?.startsWith('003');
        this.columns = [];
        if(isAccount){
            this.columns.push(
                {
                    label: 'Client Contact',
                    fieldName: 'KCS_Client_Contact__c', //lookup API field name
                    type: 'lookupColumn',
                    typeAttributes: {
                        object: 'KKR_Relationship__c', //object name which have lookup field
                        fieldName: 'KCS_Client_Contact__c',  //lookup API field name
                        value: { fieldName: 'KCS_Client_Contact__c' },  //lookup API field name
                        context: { fieldName: 'Id' },
                        name: 'Contact',  //lookup object API Name
                        fields: ['Contact.Name'], //lookup objectAPIName.Name
                        target: '_self',
                        fieldType : true,
                        filter : {
                            criteria: [{
                                fieldPath: 'RecordType.DeveloperName',
                                operator: 'ne',
                                value: 'Mailing_Only_Contact'
                            },
                            {
                                fieldPath: 'AccountId',
                                operator: 'eq',
                                value: this.recordId?.startsWith('001') ? this.recordId : ''
                            }
                        ],
                            filterLogic: '1 AND 2'
                        },
                    },
                    sortable: true,
                    editable: false,
                }
            );
        }else if(isContact){
            this.columns.push({label: 'Client Contact', fieldName: 'clientContactName', sortable: true, editable:false});
        }
        this.columns.push({
            label: 'KKR Contact',
            fieldName: 'KKR_Contact__c', 
            type: 'lookupColumn',
            typeAttributes: {
                object: 'KKR_Relationship__c', 
                fieldName: 'KKR_Contact__c',  
                value: { fieldName: 'KKR_Contact__c' },  
                context: { fieldName: 'Id' },
                name: 'Contact',  
                fields: ['Contact.Name'], 
                target: '_self',
                fieldType : true,
                filter: {
                    criteria: [{
                        fieldPath: 'Account.Name',
                        operator: 'eq',
                        value: 'KKR'
                    },
                    {
                        fieldPath: 'Account.RecordType.DeveloperName',
                        operator: 'eq',
                        value: 'Company'
                    }
                ],
                    filterLogic: '1 AND 2'
                }
            },
            sortable: true,
            editable: false,
        });
        this.columns.push({label: 'KKR Contact Title', fieldName: 'KCS_Title__c', sortable: true});
        this.columns.push({
            label: 'Relationship Type',
            fieldName: 'KCS_Relationship_Type__c', 
            type: 'lookupColumn',
            typeAttributes: {
                object: 'KKR_Relationship__c', 
                fieldName: 'KKR_Relationship__c.KCS_Relationship_Type__c',  
                value: { fieldName: 'KCS_Relationship_Type__c' },
                context: { fieldName: 'Id' },
                name: 'Relationship Type',
                fieldType : false,
            },
            sortable: true,
            editable: false,
        });
        this.columns.push({label:'Notes', type:'button-icon', 
            typeAttributes:{iconName: {fieldName : 'notesIcon'}, alternativeText: 'View Notes', variant:'bare'}});
        this.columns.push({ 
            type: 'action', 
            typeAttributes: {
                rowActions: [
                    { label: 'Edit', name: 'edit' },
                    { label: 'Delete', name: 'delete' }
                ]
            }
        });
        this.fetchRecords();
    }
  

    async fetchRecords() {
        this.showSpinner = true;
        try {
            const relationshipRecords = await getRelationshipRecords({sobjectId: this.recordId});
            this.handleFetchData = relationshipRecords.map(relationshipRecord => ({
                ...relationshipRecord,
                clientContactName : relationshipRecord.KCS_Client_Contact__c ? `${relationshipRecord.KCS_Client_Contact__r.Name}` : '',
                KCS_Notes__c : relationshipRecord.KCS_Notes__c ? relationshipRecord.KCS_Notes__c.replace(/<[^>]+>/g, '').trim() : '',
                notesIcon : relationshipRecord.KCS_Notes__c ? 'utility:note' : ' '
            })); 
            this.totalCount = this.handleFetchData.length;
            this.kkrRelationshipData = this.handleFetchData.slice(0,5);
        } catch (error) {
            this.dispatchEvent(new ShowToastEvent({title:'Error', message: error.body.message, variant: 'error'})); 
        } finally {
            this.showSpinner = false;
        }
    }

    lookupChanged(event) {
        event.stopPropagation();
        let dataRecieved = event.detail.data;
        let contactIdValue = dataRecieved.value != undefined ? dataRecieved.value : null;
        let fieldName = dataRecieved.fieldName;      
        let updatedItem ;
        if(fieldName == 'KCS_Client_Contact__c') {
            updatedItem = { Id: dataRecieved.context, KCS_Client_Contact__c: contactIdValue  };
        } else if (fieldName == 'KKR_Contact__c') {
            updatedItem = { Id: dataRecieved.context, KKR_Contact__c: contactIdValue  };
        } else if(fieldName == 'KKR_Relationship__c.KCS_Relationship_Type__c'){
            updatedItem = { Id: dataRecieved.context, KCS_Relationship_Type__c: contactIdValue  };
        }
        
        if(updatedItem) {
            this.updateDraftValues(updatedItem);
            this.updateDataValues(updatedItem);
        }
        
    }

    updateDataValues(updateItem) {
        let copyData = JSON.parse(JSON.stringify(this.handleFetchData));
        copyData.forEach(item => {
           if (item.Id === updateItem.Id) {
                for (let field in updateItem) {
                    item[field] = updateItem[field];
                }
            }
        });
        this.handleFetchData = [...copyData];
    }

    updateDraftValues(updateItem) {
        let draftValueChanged = false;
        let copyDraftValues = [...this.draftValues];
        copyDraftValues.forEach(item => {           
            if (item.Id === updateItem.Id) {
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
        this.showSpinner = true;
        this.saveDraftValues = this.draftValues;

        const hasInvalidDraft = this.saveDraftValues.some(item => {
            const isTypeBlank = 'KCS_Relationship_Type__c' in item && (!item.KCS_Relationship_Type__c || item.KCS_Relationship_Type__c.trim() === '');
            const isContactBlank = 'KCS_Client_Contact__c' in item && !item.KCS_Client_Contact__c;
            const isIdContactBlank = 'KKR_Contact__c' in item && !item.KKR_Contact__c;
            const isAccountBlank = 'KCS_Company__c' in item && !item.KCS_Company__c;
         
            return isTypeBlank || isContactBlank || isIdContactBlank || isAccountBlank;
        });
         
        
        if(hasInvalidDraft){
            this.dispatchEvent(new ShowToastEvent({title:'Error', message: 'Missing Required fields!!', variant: 'error'}));
            this.showSpinner = false;
            return;
        }else{
            const recordInputs = this.saveDraftValues.slice().map(draft => {
                const fields = Object.assign({}, draft);
                return { fields };
            });
            const promises = recordInputs.map(recordInput => updateRecord(recordInput));
            Promise.all(promises).then(res => {
                this.dispatchEvent(new ShowToastEvent({title:'Success', message: 'Records Updated Successfully!', variant: 'success'})); 
                this.draftValues = [];
                return this.eventRefresh();
            }).catch(error => {
                this.dispatchEvent(new ShowToastEvent({title:'Error', message: 'This user does not have access to this company record', variant: 'error'})); 
            }).finally(() => {
                this.draftValues = [];
                this.showSpinner = false;
            });
        }
    }
    

    get hasRecords() {
        return this.handleFetchData.length > 0 && this.handleFetchData;
    }

    get items() {
        return  this.totalCount <= this.limit ? this.totalCount + ' items' : this.limit + '+ items';
    }

    eventRefresh(){
        this.fetchRecords();
    }
 
    handleRedirect(){
        this[ NavigationMixin.Navigate ]( {             
            type: 'standard__recordRelationshipPage',             
            attributes: {                 
                recordId: this.recordId,                 
                objectApiName: 'Account',                 
                relationshipApiName: 'KKR_Relationships__r',                 
                actionName: 'view'             
                }        
             } );
    }

    handleRowAction(event) {
        const actionName = event.detail.action.name;

        const row = event.detail.row;
       
        switch (actionName) {
            case 'edit':
                this.handleEdit(row.Id);
                break;
            case 'delete':
                this.handleDelete(row.Id);
                break;
            default:
                relationship_Notes.open({
                    size : 'small',
                    recordId : row.Id
                }).then(response => {
                    if(response === 'notesUpdated'){
                        this.dispatchEvent(new ShowToastEvent({title:'Success', message: 'KKR Relationship updated successfully!', variant: 'success'})); 
                        setTimeout(() => {
                            this.fetchRecords();
                        }, 1000);
                    }else if(response?.status == 'error'){
                        this.dispatchEvent(new ShowToastEvent({title:'Error', message: 'This user does not have access to this company record', variant: 'error'})); 
                    }
                });
                break;
        }
    }

    async handleEdit(relationshipId){

        const response = await relationship_Record_Modal.open({
            size: 'small',
            parentId : this.recordId,
            recordId : relationshipId,
            objectApiName : 'KKR_Relationship__c',
            mode : 'edit',
            filter : {
                criteria: [{
                    fieldPath: 'Account.Name',
                    operator: 'eq',
                    value: 'KKR'
                },
                {
                    fieldPath: 'Account.RecordType.DeveloperName',
                    operator: 'eq',
                    value: 'Company'
                }
            ],
                filterLogic: '1 AND 2'
            }
        });

        if(response === 'updated'){
            this.dispatchEvent(new ShowToastEvent({title:'Success', message: 'KKR Relationship updated successfully!', variant: 'success'})); 
                setTimeout(() => {
                    this.fetchRecords();
                }, 1000);
        }else if(response?.status == 'error'){
            this.dispatchEvent(new ShowToastEvent({title:'Error', message: 'This user does not have access to this company record', variant: 'error'})); 
        }
    }

    async handleDelete(relationshipId){

        const response = await relationship_Delete_Modal.open({
            size: 'small',
            relationshipId: relationshipId
        });

        if(response === 'deleted'){
            this.dispatchEvent(new ShowToastEvent({title:'Success', message: 'KKR Relationship deleted successfully!', variant: 'success'})); 
            this.fetchRecords();
        }else if(response?.status == 'error'){
            this.dispatchEvent(new ShowToastEvent({title:'Error', message: 'This user does not have access to this company record', variant: 'error'})); 
        }
    }

    async handleNew(){
        
       const isAccount = this.recordId?.startsWith('001');
       const isContact = this.recordId?.startsWith('003');

       const response = await relationship_New_Modal.open({
        size: 'small',
        recordId : null,
        companyId : isAccount ? this.recordId : null,
        clientContactId :isContact ? this.recordId : null,
        objectApiName : 'KKR_Relationship__c',
        mode : 'new',
        clientFilter : {
            criteria: [{
                fieldPath: 'RecordType.DeveloperName',
                operator: 'ne',
                value: 'Mailing_Only_Contact'
            },
            {
                fieldPath: 'AccountId',
                operator: 'eq',
                value: this.recordId?.startsWith('001') ? this.recordId : ''
            }
        ],
            filterLogic: '1 AND 2'
        },
        kkrFilter : {
            criteria: [{
                fieldPath: 'Account.Name',
                operator: 'eq',
                value: 'KKR'
            },
            {
                fieldPath: 'Account.RecordType.DeveloperName',
                operator: 'eq',
                value: 'Company'
            }
        ],
            filterLogic: '1 AND 2'
        }
    });

    if(response === 'created'){
        this.dispatchEvent(new ShowToastEvent({title:'Success', message: 'KKR Relationship created successfully!', variant: 'success'})); 
                    setTimeout(() => {
                        this.fetchRecords();
                    }, 1000);
    }else if(response?.status == 'error'){
        this.dispatchEvent(new ShowToastEvent({title:'Error', message: 'This user does not have access to this company record', variant: 'error'})); 
    }
    }

    doSorting(event) {         
        this.sortBy = event.detail.fieldName;         
        this.sortDirection = event.detail.sortDirection;         
        this.sortData(this.sortBy, this.sortDirection);     
    }     
        
    sortData(fieldname, direction) {         
        let parseData = JSON.parse(JSON.stringify(this.kkrRelationshipData));                 
        let keyValue = (a) => {             
            return a[fieldname];         
        };                  
        let isReverse = direction === 'asc' ? 1: -1;                  
        parseData.sort((x, y) => {             
            x = keyValue(x) ? keyValue(x) : '';              
            y = keyValue(y) ? keyValue(y) : '';                         
            return isReverse * ((x > y) - (y > x));         
            });         
        this.kkrRelationshipData = parseData;     
    }
}