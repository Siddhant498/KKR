import { LightningElement, track, api } from 'lwc';
import FORM_FACTOR from "@salesforce/client/formFactor";//KS1-4250
import getExpandedInteractions from '@salesforce/apex/KcsClientCommunicationCtrl.getExpandedInteractions';
import { NavigationMixin } from "lightning/navigation";
const desktopColumns = [
    {
        label: 'Subject',
        fieldName: 'SubjectUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'Subject' }, 
            target: '_blank' 
        },
        editable: true
    },

    { label: 'Meeting Notes', fieldName: 'meetingNotes', type: 'Text', editable:true},
    { label: 'Interaction Date', fieldName: 'interactionDate', type: 'date-local', editable:true}

];

const mobileColumns = [

    {
        label: 'Subject',
        fieldName: 'SubjectUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'Subject' }, 
            target: '_blank' 
        },
        editable: true,
         initialWidth:200,
    wrapText: true
    },

    { label: 'Meeting Notes', fieldName: 'meetingNotes', type: 'text', editable:true,
         initialWidth:200,
    wrapText: true
    },
    { label: 'Interaction Date', fieldName: 'interactionDate', type: 'date', editable:true,
         initialWidth:200,
    wrapText: true
    }
];

export default class KcsExpandedInteractions extends NavigationMixin(LightningElement) {

    get columns(){
        return FORM_FACTOR == 'Small' ? mobileColumns : desktopColumns;
    }

    @track data = [];
    bComponentSpinner = false;

    connectedCallback(){
        this.getExpandedInteractionList();
    }

    // currentEventId = ''
    handleTaskOnClick(event){
        const currentEventId = event.currentTarget.dataset.id;
        console.log('currentEventId: ' + currentEventId);
        // this.currentEventId = currentEventId; 

         this[NavigationMixin.Navigate]({
        type: "standard__recordPage",
        attributes: {
            recordId: currentEventId,
            objectApiName: "Event", // objectApiName is optional
            actionName: "view",
        },
        }, true);
    }

    getExpandedInteractionList(){
        this.bComponentSpinner = true;
        getExpandedInteractions({sContactId: this.recordId})
        .then(result => {
            this.data = result.map((item, index) => {
                let notes = item?.Activity_Extension__r?.KCS_Notes__c ?? '';
                notes = notes.replace(/<p>(.*?)<\/p>/g, "$1");
                return {
                    displayLine : (index == 0 || index == result.length) ? false : true,
                    TskId: item.Id,
                    Subject: item.Subject,
                    SubjectUrl: '/' + item.Id,
                    meetingNotes: notes,
                    interactionDate: item.ActivityDate
                }
            })
            this.bComponentSpinner = false;
        })
        .catch(error => {
            console.log('getExpandedInteractions error: ' + JSON.stringify(error) );
            this.bComponentSpinner = false;
        })

    }
   


}