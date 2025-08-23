import { LightningElement,api,track,wire } from 'lwc';
import getResults from '@salesforce/apex/KCSGenericSearchController.getResults';
import getCurrentUser from '@salesforce/apex/KCSGenericSearchController.getCurrentUser';
import getResultsOfRecords from '@salesforce/apex/KCSGenericSearchController.getResultsOfRecords';
import getRelatedCompanies from '@salesforce/apex/KCSMeetingNotesLWCController.getRelatedRecords';
import getAttendeesAccount from '@salesforce/apex/KCSMeetingNotesLWCController.getAttendeesAccount';
import SEARCHOFFSET from '@salesforce/label/c.KCS_Interaction_Search_Offset';
const SEARCHOFFSETVAL = parseInt(SEARCHOFFSET, 10);
import Id from "@salesforce/user/Id";

export default class KcsAccSearchMultiSelect extends LightningElement {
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
    @api required = false;
    @api iconName1 = 'action:new_account';
    @api LoadingText = false;
    @track txtclassname = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
    @track messageFlag = false;
    @api placeholder ; //Pass From Parent//
    @api attFromOutlook;
    // START KS1-4116 Changes
    _initialSelectedRecords = [];
    _hasUnsavedChanges = false;
    // End KS1-4116 Changes
    connectedCallback(){
            if(typeof this.attFromOutlook !== "undefined"){
                getAttendeesAccount({ attList : this.attFromOutlook})
                .then(result => {
                    console.log('ACCoutlook:'+JSON.stringify([...result]));
                    if([...result].length > 0){
                        this.selectedRecords = [...result];
                        let selRecords = this.selectedRecords;
                        const selectedEvent = new CustomEvent('accselected', { detail: {selRecords}, });
                        this.dispatchEvent(selectedEvent);
                    }
                   
                })
                .catch(error => {
                    console.log('-------error-------------'+JSON.stringify(error));
                });
            }

            if(typeof this.actRecordId !== "undefined" ){
       getRelatedCompanies({ actId : this.actRecordId, objName : 'Account', attType : '' })
       .then(result => {
           this.selectedRecords =[...result];
           this.error = undefined;
            let selRecords = this.selectedRecords;
            const selectedEvent = new CustomEvent('accselected', { detail: {selRecords}, 'value':'Selected'});
            this.dispatchEvent(selectedEvent);
          
       })
       .catch(error => {
           console.log(JSON.stringify(error));
       });
    }
    this._initialSelectedRecords = JSON.parse(JSON.stringify(this.selectedRecords)); // KS1-4116 Changes
   
    }
    @wire (getResultsOfRecords,{recordIdFromParent: '$parentRecordId'})
    wiredResultDate({data, error}){ 
        console.log('Data:'+ data); 
		if( data && typeof this.actRecordId === "undefined") {
            this.selectedRecords =[...data];
            this.error = undefined;
            if(this.selectedRecords.length > 0){
                let selRecords = this.selectedRecords;
            const selectedEvent = new CustomEvent('accselected', { detail: {selRecords}, });
            // Dispatches the event.
            this.dispatchEvent(selectedEvent);
            }
            
		}else {
			this.error = error;
		}
	}
    
    @api   // to auto populate Company if Interaction initiated from Contact
    toAddAutoPopulateValue(Id){
        
        //console.log('Imp Value from parent'+Id);
        if(typeof this.actRecordId === "undefined" ){
        getResultsOfRecords({ recordIdFromParent : Id })
        .then(result => {
            this.selectedRecords =[...result];
             let selRecords = this.selectedRecords;
            const selectedEvent = new CustomEvent('accselected', { detail: {selRecords,'value':'Function'}, });
            // Dispatches the event.
            this.dispatchEvent(selectedEvent);
            
        })
        .catch(error => {
            console.log('-------error-------------'+error);
        });
        }
    }

    @wire (getCurrentUser,{userId: '$userId'})
    wiredResult({data, error}){
        
		if(data && typeof this.actRecordId === "undefined") {
            if(this.objectName == 'Contact' ){
                this.selectedRecords =[...data];
                                
            }   
            this.error = undefined;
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
            getResults({ ObjectName: this.objectName, fieldName: this.fieldName, value: currentText, selectedRecId : selectRecId, attType : '' })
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
        let newsObject = { 'recId' : recId ,'recName' : selectName,'recEmail' : selectEmail };
        this.selectedRecords.push(newsObject);
        this.txtclassname =  'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
        let selRecords = [];
        selRecords.push(newsObject);
		this.template.querySelectorAll('lightning-input').forEach(each => {
            each.value = '';
        });
        const selectedEvent = new CustomEvent('accselected', { detail: {selRecords,'value':'Selected'}, });
        // Dispatches the event.
        
        this.dispatchEvent(selectedEvent);
        this.handleSelectionChange(); // KS1-4116 Changes
    }

    removeRecord (event){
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
        const selectedEvent = new CustomEvent('accselected', { detail: {selRecords,'value':'Removed'}, });
        // Dispatches the event.
        this.dispatchEvent(selectedEvent);
        this.handleSelectionChange();
    }

    // START KS1-4116 Changes
    handleSelectionChange() {
        this._hasUnsavedChanges = JSON.stringify(this.selectedRecords) !== JSON.stringify(this._initialSelectedRecords);
        this.dispatchEvent(new CustomEvent('changeidentified', { detail: { hasUnsavedChanges: this._hasUnsavedChanges } }));
    }
    // END KS1-4116 Changes
}