import { api, track, wire } from 'lwc';
import LightningModal from 'lightning/modal';
import { getRecord } from 'lightning/uiRecordApi';
import KKR_CONTACT_FIELD from '@salesforce/schema/KKR_Relationship__c.KKR_Contact__c';
import RELATIONSHIP_TYPE_FIELD from '@salesforce/schema/KKR_Relationship__c.KCS_Relationship_Type__c';


const FIELDS = [KKR_CONTACT_FIELD, RELATIONSHIP_TYPE_FIELD];

export default class KcsRelationshipRecordForm extends LightningModal {
    @api parentId;
    @api recordId
    @api mode;
    @api objectApiName;
    @track title ='Edit : KKR Relationship';
    clientContactFlag;
    @track notesValue;
    @track kkrContactLookupValue;
    @api filter;
    @track content = '';
    @track rShipType;
    showTooltip = false;
    
    @wire (getRecord, {recordId:'$recordId', fields: FIELDS})
    kkrRelationshipRecord({data, error}){
        if(data){
            this.kkrContactLookupValue = data.fields.KKR_Contact__c?.value;
            this.rShipType = data.fields.KCS_Relationship_Type__c?.value;
        }
    }

    connectedCallback(){
        this.clientContactFlag = this.parentId.startsWith('001') ? false : true ;
        this.content = 'Critical: This contact must be engaged to establish, maintain, or advance the client contact relationship.\n\nDirect: These two contacts know each other directly.\n\nIndirect: These contacts don’t know each other directly, but a mutual connection (e.g., a friend of one of the contacts) knows the other. For indirect relationships, use the Notes section to indicate any relevant context about their connection.';
    }

    get formattedContent() {
        return this.content.replace(/\n/g, '<br/>');
    }
     
    handleMouseEnter() {
        this.showTooltip = true;
    }
     
    handleMouseLeave() {
        this.showTooltip = false;
    }

    handleCancel(){
        this.close('canceled');
    }

    handleNotes(event){
        this.notesValue = event.target.value;
    }

    handleLookupChange(event){
        this.kkrContactLookupValue = event.detail.recordId;
    }

    handlePicklist(event){
        const relationshipType = event.target.value;
    }

    handleSubmit(event) {
        event.preventDefault();
        
        let isValid = true;
        const fields = {};
     
        const inputFields = this.template.querySelectorAll('lightning-input-field');
        inputFields.forEach(field => {
            if (!field.disabled) {
                const valid = field.reportValidity();
                if (!valid) {
                    isValid = false;
                }
                fields[field.fieldName] = field.value;
            }
        });
    
        const recordPicker = this.template.querySelector('lightning-record-picker');
        if (!this.kkrContactLookupValue) {
            recordPicker.setCustomValidity('Complete this field.');
            recordPicker.reportValidity();
            isValid = false;
        } else {
            recordPicker.setCustomValidity('');
            recordPicker.reportValidity();
            fields.KKR_Contact__c = this.kkrContactLookupValue;
        }
        
        if (isValid) {
            this.template.querySelector('lightning-record-edit-form').submit(fields);
        }
    }

    handleSuccess(event){
        this.close('updated');
    }

    handleError(event){
        this.close({
            status : 'error',
            message : 'You don\'t have permission to update this record'
          });
    }
 
}