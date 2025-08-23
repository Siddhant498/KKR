import { LightningElement,api,track,wire } from 'lwc';
import getResults from '@salesforce/apex/KCSGenericSearchController.getResults';
import getCurrentUser from '@salesforce/apex/KCSGenericSearchController.getCurrentUser';
import getResultsOfRecords from '@salesforce/apex/KCSGenericSearchController.getResultsOfRecords';
import getRelatedIntAtt from '@salesforce/apex/KCSMeetingNotesLWCController.getRelatedRecords';
import getAttendees from '@salesforce/apex/KCSGenericSearchController.getAttendees';
import SEARCHOFFSET from '@salesforce/label/c.KCS_Interaction_Search_Offset';
import EXCLUDECOMPANY from '@salesforce/label/c.KCS_Exclude_Company_For_Interaction';
const SEARCHOFFSETVAL = parseInt(SEARCHOFFSET, 10);
import Id from "@salesforce/user/Id";

export default class KcsIntAttSearchMultiSelect extends LightningElement {
    @api recordId;
    @api actRecordId;
    @api objectName ; //Pass From Parent
    @api parentRecordId ;
    @api fieldName = 'Name';
    @api label ; //Pass From Parent
    @api userId = Id;
    @api error ; 
    @track searchRecords = [];
    @track selectedRecords = [];
    @track selectedEmailList = [];
    @api iconName1 = 'action:new_account'
    @api LoadingText = false;
    @track txtclassname = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
    @track messageFlag = false;
    @api placeholder ; //Pass From Parent//
    @api attFromOutlook;
    // KS1-4116 Changes
    _initialSelectedRecords = [];
    _hasUnsavedChanges = false;
    // KS1-4116 Changes

    connectedCallback(){
        if(typeof this.attFromOutlook !== "undefined"){
        getAttendees({ attList : this.attFromOutlook, type: 'Internal'})
        .then(result => {
            console.log('INToutlook:'+JSON.stringify([...result]));
            if([...result].length > 0){
                this.selectedRecords = [...result];            
                let selRecords = this.selectedRecords;
                const selectedEvent = new CustomEvent('intselected',  { detail: {selRecords,'value':'Selected'}, });
                this.dispatchEvent(selectedEvent);
               }
        })
        .catch(error => {
            console.log('-------error-------------'+JSON.stringify(error));
        });
        }

        if(typeof this.actRecordId !== "undefined"){
       getRelatedIntAtt({ actId : this.actRecordId, objName : 'Contact', attType : 'Internal' })
       .then(result => {
        
           this.selectedRecords =[...result];
           this.error = undefined;
           if(this.selectedRecords.length > 0){
            let selRecords=[];// = this.selectedRecords;
            console.log('selectedRecords:'+JSON.stringify(this.selectedRecords));
            for(let i = 0; i < this.selectedRecords.length; i++){
                let newsObject = { 'recId' : this.selectedRecords[i].recId ,'recName' : this.selectedRecords[i].recName,'recEmail' : this.selectedRecords[i].recEmail,'recType' : 'Internal' };
                selRecords.push(newsObject);
                console.log('selRecords:'+JSON.stringify(selRecords));
            }
            const selectedEvent = new CustomEvent('intselected',  { detail: {selRecords,'value':'Selected'}, });
            this.dispatchEvent(selectedEvent);
           }
          
       })
       .catch(error => {
           console.log(JSON.stringify(error));
       }); 
    }
    this._initialSelectedRecords = JSON.parse(JSON.stringify(this.selectedRecords)); // // KS1-4116 Changes
    }
     @wire (getResultsOfRecords,{recordIdFromParent: '$parentRecordId'})
    wiredResultDate({data, error}){    
		if(data && typeof this.actRecordId === "undefined") {
            if(this.objectName == 'Contact' ){            
            this.selectedRecords.push(...data);
            if(!EXCLUDECOMPANY.includes(data[0].objId)){  // prevent autoselection of excluded company          
                this.passidToParent(data[0].objId);
            }
			this.error = undefined;
            let selRecords = this.selectedRecords;
            const selectedEvent = new CustomEvent('intselected', { detail: {selRecords,'value':'Selected'},});
            // Dispatches the event.
            this.dispatchEvent(selectedEvent);
            }
		}else {
			this.error = error;
		}
	} 

    passidToParent(objId){
        const event = new CustomEvent('sendid', {
            detail: { id: objId }
        });
        this.dispatchEvent(event);
    }
    

    @wire (getCurrentUser,{userId: Id})
    wiredResult({data, error}){
        
		if(data && typeof this.actRecordId === "undefined") {
            if(typeof this.actRecordId === "undefined" && data.length > 0 && typeof this.attFromOutlook === "undefined"){
                if(this.selectedRecords.length > 0){
                    this.selectedRecords = [...this.selectedRecords, ...data];
                }else{
                    this.selectedRecords =[...data];
                }
            
            let selRecords = this.selectedRecords;
            const selectedEvent = new CustomEvent('intselected', { detail: {selRecords,'value':'Selected'}, });
            // Dispatches the event.
            this.dispatchEvent(selectedEvent);  
			this.error = undefined;
            }
		}else {
			this.error = error;
		}
	}


 
    searchField(event) {

        var currentText = event.target.value;
        var selectRecId = [];
        if(currentText.length >= SEARCHOFFSETVAL)
            {
            for(let i = 0; i <  this.selectedRecords.length; i++){
                selectRecId.push( this.selectedRecords[i].recId);
            }
            
            this.LoadingText = true;
            getResults({ ObjectName: this.objectName, fieldName: this.fieldName, value: currentText, selectedRecId : selectRecId, attType : 'Internal' })
            .then(result => {
                this.searchRecords= result;
                this.LoadingText = false;
                
                this.txtclassname =  result.length > 0 ? 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-is-open' 
                                                    : 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
                if(currentText.length > 0 && result.length == 0) {
                    this.messageFlag = true;
                }
                else {
                    this.messageFlag = false;
                }

                if(this.selectRecordId != null && this.selectRecordId.length > 0) {
                    this.iconFlag = false;
                    this.clearIconFlag = true;
                }
                else {
                    this.iconFlag = true;
                    this.clearIconFlag = false;
                }
            })
            .catch(error => {
                console.log('-------error-------------'+error);
            });
        }else{
            this.searchRecords= [];
            this.txtclassname = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
        }
        
    }
    
   setSelectedRecord(event) {
        var recId = event.currentTarget.dataset.id;
        var selectName = event.currentTarget.dataset.name;
        var selectEmail = event.currentTarget.dataset.email;
        let newsObject = { 'recId' : recId ,'recName' : selectName,'recEmail' : selectEmail,'recType' : 'Internal' };
        this.selectedRecords.push(newsObject);
        this.txtclassname =  'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
        let selRecords = [];
        selRecords.push(newsObject);
		this.template.querySelectorAll('lightning-input').forEach(each => {
            each.value = '';
        });
        const selectedEvent = new CustomEvent('intselected', { detail: {selRecords,'value':'Selected'}, });
        // Dispatches the event.
        
        this.dispatchEvent(selectedEvent);
        this.handleSelectionChange(); // KS1-4116 Changes
    }

   
    

    removeRecord (event){
        console.log('Sandesh 7nd Funcation');
        let selectRecId = [];
        let removedId = [];
        for(let i = 0; i < this.selectedRecords.length; i++){
            if(event.detail.name !== this.selectedRecords[i].recId){
                selectRecId.push(this.selectedRecords[i]);
            }else{
                removedId.push(this.selectedRecords[i]);
            }
                
        }
        this.selectedRecords = [...selectRecId];
        let selRecords = [...removedId];
        const selectedEvent = new CustomEvent('intselected', { detail: {selRecords,'value':'Removed'}, });
        // Dispatches the event.
        this.dispatchEvent(selectedEvent);
        this.handleSelectionChange(); // KS1-4116 Changes
    }
    // START : KS1-4116 Changes
    handleSelectionChange() {
        this._hasUnsavedChanges = JSON.stringify(this.selectedRecords) !== JSON.stringify(this._initialSelectedRecords);
        this.dispatchEvent(new CustomEvent('changeidentified', { detail: { hasUnsavedChanges: this._hasUnsavedChanges } }));
    }
    // END : KS1-4116 Changes

}