import { api, track, wire } from 'lwc';
import LightningModal from 'lightning/modal';

import { getRecord } from 'lightning/uiRecordApi';
import { updateRecord } from 'lightning/uiRecordApi';

import NOTES_FIELD from '@salesforce/schema/KKR_Relationship__c.KCS_Notes__c';

const FIELDS = [NOTES_FIELD];

export default class KcsRelationshipNotes extends LightningModal {
    @track title = 'Notes';
    @api recordId;
    @track notesData;
    @track notesRequiredMsg = '';
    @track notesValue = '';

    @wire(getRecord, {recordId:'$recordId', fields: FIELDS})
    relationshipNotes({error, data}){
        if(data){
            this.notesData = data.fields.KCS_Notes__c.value;
            this.notesValue = data.fields.KCS_Notes__c.value;
        }
    }

    handleCancel(){
        this.close('canceled');
    }

    handleNotes(event){
        this.notesValue = event.target.value;
        this.notesRequiredMsg = '';
    }

    handleSave(){

        const notesMsg = this.notesValue?.trim();
        
        if(!notesMsg){
            this.notesRequiredMsg = 'Please add a note.';
            return;
        }
        
        updateRecord({recordId: this.recordId, fields: {KCS_Notes__c: this.notesValue}})
        .then(() => {
            this.close('notesUpdated');
        })
        .catch(error => {
            this.close({
                status : 'error',
                message : 'You don\'t have permission to update this record'
            });
        });
    }

}