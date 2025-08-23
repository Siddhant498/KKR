import { LightningElement,api,wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import queryRecords from '@salesforce/apex/InteractionMeetingNoteHelper.queryRecords';

// const fieldsToSearch = [AUTHOR_NAME_FIELD,AUTHOR_EMAIL_FIELD,NOTE_FIELD,NOTE_PLAIN_FIELD,EMAIL_BODY_FIELD,INTERACTION_FIELD,CREATED_BY_FIELD,CREATED_DATE_FIELD,LAST_MODIFIED_BY_FIELD,LAST_MODIFIED_DATE_FIELD];

// const fields = [AUTHOR_NAME_FIELD,AUTHOR_EMAIL_FIELD,NOTE_FIELD,NOTE_PLAIN_FIELD,EMAIL_BODY_FIELD,INTERACTION_FIELD,CREATED_BY_FIELD,CREATED_DATE_FIELD,LAST_MODIFIED_BY_FIELD,LAST_MODIFIED_DATE_FIELD,INTERACTION_NAME_FIELD];

export default class LightningExampleAccordionMultiple extends LightningElement {
    activeSections = ['A', 'B'];
    @api recordId;

    authorName;
    authorEmail;
    note;
    notePlain;
    emailBody;
    interaction;
    interactionName;
    createdBy;
    createdDate;
    lastModifiedBy;
    lastModifiedDate;
    emailFound;
    // recordType;

    renderedCallback(){
        console.log('Entered here')
        queryRecords({recordId: this.recordId}).then(result=>{
            console.log('result: ' + JSON.stringify(result));
            this.authorName = result.Author_Name_c__c;
            this.authorEmail = result.Author_Email__c;
            this.note = result.Note__c;
            this.emailFound = result.CT_PE_Original_Email_Body_c__c?true:false;
            // this.recordType = result.CT_PE_Original_Email_Body_c__c?'Email':'Meeting';
            this.notePlain = result.CT_PE_Plaintext_c__c;
            this.emailBody = result.CT_PE_Original_Email_Body_c__c;
            this.interactionName = result.CT_PE_Activity_c__r.Name__c;
            this.interaction = window.location.origin + '/' + result.CT_PE_Activity_c__r.Id;
            this.createdBy = result.Created_By__c;
            this.createdDate = result.CreatedDate__c;
            this.lastModifiedBy = result.Last_Modified_By__c;
            this.lastModifiedDate = result.LastModifiedDate__c;
        }).catch(error=>{
            console.log('Error: '+ JSON.stringify(error));
        })
    }

}