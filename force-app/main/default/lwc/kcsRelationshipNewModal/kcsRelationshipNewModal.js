import { api, track, wire } from 'lwc';
import LightningModal from 'lightning/modal';

import { getRecord } from 'lightning/uiRecordApi';
import COMPANY_FIELD from '@salesforce/schema/Contact.AccountId';

const FIELDS = [COMPANY_FIELD];

export default class KcsRelationshipNewModal extends LightningModal {

    @track title = 'New : KKR Relationship';
    @api companyId;
    @api clientContactId;
    @api recordId
    @api mode;
    @api clientFilter;
    @api kkrFilter;
    @api objectApiName;
    @track kkrCompany;
    @track contactFlag = false;
    @track kkrCompanyFlag = false;
    @track content = '';
    @track notesValue;
    showTooltip = false;

    @wire(getRecord, { recordId: '$clientContactId', fields: FIELDS })
    contactRecord({error, data}){
        if(data){
            this.kkrCompany = data.fields.AccountId?.value;
            this.kkrCompanyFlag = true;
        }
    }

    connectedCallback(){
        if(this.companyId?.startsWith('001')){
            this.kkrCompany = this.companyId;
        }

        if(this.clientContactId?.startsWith('003')){
            this.clientContactLookupValue = this.clientContactId;
            this.contactFlag = this.clientContactId.startsWith('003') ? true : false;
        }
        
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

    handleClientContact(event){
        this.clientContactLookupValue = event.detail.recordId;
    }

    handleLookupChange(event){
        this.kkrContactLookupValue = event.detail.recordId;
    }

    handlePicklist(event){
        const relationshipType = event.target.value;
    }

    handleCancel(){
        this.close('canceled');
    }

    handleNotes(event){
        this.notesValue = event.target.value;
    }

    handleCompany(event){

        this.kkrCompany = event.target.value;

        this.clientFilter = {
            criteria: [{
                fieldPath: 'RecordType.DeveloperName',
                operator: 'ne',
                value: 'Mailing_Only_Contact'
            },
            {
                fieldPath: 'AccountId',
                operator: 'eq',
                value: this.kkrCompany
            }
        ],
            filterLogic: '1 AND 2'
        }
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

        if(this.kkrCompany){
            fields['KCS_Company__c'] = this.kkrCompany;
        }
        
        const recordPickers = this.template.querySelectorAll('lightning-record-picker');
        if(!this.clientContactLookupValue){
            recordPickers[0].setCustomValidity('Complete this field.');
            recordPickers[0].reportValidity();
            isValid = false;
        }else{
            recordPickers[0].setCustomValidity('');
            recordPickers[0].reportValidity();
            fields.KCS_Client_Contact__c = this.clientContactLookupValue;
        }

        if(!this.kkrContactLookupValue){
            recordPickers[1].setCustomValidity('Complete this field.');
            recordPickers[1].reportValidity();
            isValid = false;
        }else{
            recordPickers[1].setCustomValidity('');
            recordPickers[1].reportValidity();
            fields.KKR_Contact__c = this.kkrContactLookupValue;
        }
        
        if (isValid) {
            this.template.querySelector('lightning-record-edit-form').submit(fields);
        }
    }

    handleSuccess(event){
        this.close('created');
    }

    handleError(event){
        this.close({
            status : 'error',
            message : 'You don\'t have permission to create this record'
          });
    }

}