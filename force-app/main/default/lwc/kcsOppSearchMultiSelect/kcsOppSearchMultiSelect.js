import { LightningElement,api,track,wire } from 'lwc';
import getResults from '@salesforce/apex/KCSGenericSearchController.getResults';
import getCurrentUser from '@salesforce/apex/KCSGenericSearchController.getCurrentUser';
import getAccPrdtRelatedOpp from '@salesforce/apex/KCSGenericSearchController.getAccPrdtRelatedOpp';
import removeAccPrdtRelatedOpp from '@salesforce/apex/KCSGenericSearchController.removeAccPrdtRelatedOpp';
import getResultsOfRecords from '@salesforce/apex/KCSGenericSearchController.getResultsOfRecords';
import getRelatedOpp from '@salesforce/apex/KCSMeetingNotesLWCController.getRelatedRecords';
import SEARCHOFFSET from '@salesforce/label/c.KCS_Interaction_Search_Offset';
import EXCLUDECOMPANY from '@salesforce/label/c.KCS_Exclude_Company_For_Interaction';
const SEARCHOFFSETVAL = parseInt(SEARCHOFFSET, 10);
import Id from "@salesforce/user/Id";

export default class KcsOppSearchMultiSelect extends LightningElement {
    @api activityDetails ;
    @api actRecordId;
    @api fromOpp;
    @api recordId;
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
    @api iconName1 = 'action:new_account'
    @api LoadingText = false;
    @track txtclassname = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
    @track messageFlag = false;
    @api placeholder ; //Pass From Parent//
    @track disableSearch = true;
    _selectedAccIds = [];
    _selectedAccountIds = [];
    _selectedPrdtIds = [];
    actionType = '';
    // START KS1-4116 Changes
    @track _initialSelectedRecords = [];
    @track _hasUnsavedChanges = false;
    // End KS1-4116 Changes
    @api 
    get selectedAccountIds(){
        return this._selectedAccountIds;
    }
    set selectedAccountIds(value){
        if(value.length === 0){
            this.disableSearch = true;
        }else{
            this.disableSearch = false;   
        }
        this._selectedAccountIds = value;
    }

    @api 
    get selectedAccIds(){
        return this._selectedAccIds;
    }
    set selectedAccIds(value){
        
           console.log('SELECTACC:'+value);
            this._selectedAccIds = value;
            this.getRelatedOpportunity();
        
    }

    @api 
    get comRemoved(){
       // return this._selectedAccIds;
    }
    set comRemoved(value){
        
        if(typeof value != "undefined"){
            this.removeRelatedOpportunity(value);
        }
        
        
    }

    @api 
    get selectedPrdtIds(){
        return this._selectedPrdtIds;
    }
    set selectedPrdtIds(value){
       // if(value.length > this._selectedPrdtIds.length){
           // this.actionType = 'add';
           console.log('SELECTPDT:'+value);
            this._selectedPrdtIds = value;
            this.getRelatedOpportunity();
        /* else if(value.length < this._selectedPrdtIds.length){
            this.actionType = 'remove';
            this._selectedPrdtIds = value;
            this._selectedAccIds = [];
            this.getRelatedOpportunity();   
        } */
        
    }

    @api 
    get prdtRemoved(){
       // return this._selectedAccIds;
    }
    set prdtRemoved(value){
        
        if(typeof value != "undefined"){
            this.removeRelatedOpportunity(value);
        }
        
        
    }

    connectedCallback(){
       
        if(typeof this.actRecordId !== "undefined"){
        getRelatedOpp({ actId : this.actRecordId, objName : 'Opportunity', attType : '' })
        .then(result => {
            this.selectedRecords =[...result];
            this.error = undefined;
             let selRecords = this.selectedRecords;
             const selectedEvent = new CustomEvent('selected', { detail: {selRecords}, });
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
		if(data) {
            this.selectedRecords =[...data];
            if(!EXCLUDECOMPANY.includes(data[0].objId)){
                this.passidToParent(data[0].objId);
            }
            
			this.error = undefined;
            let selRecords = this.selectedRecords;
            const selectedEvent = new CustomEvent('selected', { detail: {selRecords,'value':'Selected'}, });
            // Dispatches the event.
            this.dispatchEvent(selectedEvent);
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
    @api
    toAddAutoPopulateValue(Id){
        getResultsOfRecords({ recordIdFromParent : Id })
        .then(result => {
            this.selectedRecords =[...result];
            
            let selRecords = this.selectedRecords;
            const selectedEvent = new CustomEvent('selected', { detail: {selRecords,'value':'Function'}, });
            // Dispatches the event.
            this.dispatchEvent(selectedEvent);
            
        })
        .catch(error => {
            console.log('-------error-------------'+error);
        });
    }

    @wire (getCurrentUser,{userId: '$userId'})
    wiredResult({data, error}){
        
		if(data) {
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
            getResults({ ObjectName: this.objectName, fieldName: this.fieldName, value: currentText, selectedRecId : selectRecId,attType : '', selectedAccId : this._selectedAccountIds})
            .then(result => {
                this.searchRecords= result;
                this.LoadingText = false;
                
                this.txtclassname =  result.length > 0 ? 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-is-open' 
                                                    : 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
                if(currentText.length > 3 && result.length == 0) {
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
            this.messageFlag = false;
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
        selRecords.push(newsObject)
       
		this.template.querySelectorAll('lightning-input').forEach(each => {
            each.value = '';
        });
        const selectedEvent = new CustomEvent('selected', { detail: {selRecords,'value':'Selected'}, });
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
        const selectedEvent = new CustomEvent('selected', { detail: {selRecords,'value':'Removed'}, });
        // Dispatches the event.
        this.dispatchEvent(selectedEvent);
        this.handleSelectionChange(); // KS1-4116 Changes
    }

    getRelatedOpportunity(event){
        if(typeof  this._selectedAccIds !== "undefined" && typeof  this._selectedPrdtIds !== "undefined"){
            var selectRecId = [];
            for(let i = 0; i <  this.selectedRecords.length; i++){
                selectRecId.push( this.selectedRecords[i].recId);
            }
            console.log('this._selectedAccIds'+this._selectedAccIds);
            console.log('this._selectedPrdtIds'+this._selectedPrdtIds);
            console.log('selectRecId'+selectRecId);
            getAccPrdtRelatedOpp({ selectedAccId : this._selectedAccIds, selectedPrdtId : this._selectedPrdtIds, selectedRecId : selectRecId})
            .then(result => {
               /*  if(this.actionType === 'remove'){
                    let selRecords = [];
                    selRecords= [...result];
                    const idsToRemove = new Set(selRecords.map(item => item.recId));
                    this.selectedRecords = this.selectedRecords.filter(itemA => !idsToRemove.has(itemA.recId));
                   
                    const selectedEvent = new CustomEvent('selected', { detail: {selRecords,'value':'Removed'}, });
                    // Dispatches the event.
                    
                    this.dispatchEvent(selectedEvent);
                } else if(this.actionType === 'add'){ */
                    this.selectedRecords =[...this.selectedRecords,...result];
                    let selRecords = [];
                    selRecords= [...result];
                    const selectedEvent = new CustomEvent('selected', { detail: {selRecords,'value':'Selected'}, });
                    // Dispatches the event.
                    
                    this.dispatchEvent(selectedEvent);
               // }
                
                
                this.error = undefined;
            })
            .catch(error => {
                console.log('-------error-------------'+error);
            });
        }
    }

    removeRelatedOpportunity(removeId){
        
            var selectRecId = [];
            for(let i = 0; i <  this.selectedRecords.length; i++){
                selectRecId.push( this.selectedRecords[i].recId);
            }
            removeAccPrdtRelatedOpp({ removeId : removeId, selectedRecId : selectRecId})
            .then(result => {
                if(typeof result != "undefined"){
                    let selRecords = [];
                    selRecords= [...result];
                    const idsToRemove = new Set(selRecords.map(item => item.recId));
                    this.selectedRecords = this.selectedRecords.filter(itemA => !idsToRemove.has(itemA.recId));
                   
                    const selectedEvent = new CustomEvent('selected', { detail: {selRecords,'value':'Removed'}, });
                    // Dispatches the event.
                    
                    this.dispatchEvent(selectedEvent);
                }
                
                
                this.error = undefined;
            })
            .catch(error => {
                console.log('-------error-------------'+error);
            });
        
    }

    // START KS1-4116 Changes
    handleSelectionChange() {
        this._hasUnsavedChanges = JSON.stringify(this.selectedRecords) !== JSON.stringify(this._initialSelectedRecords);
        this.dispatchEvent(new CustomEvent('changeidentified', { detail: { hasUnsavedChanges: this._hasUnsavedChanges } }));
    }
    // End KS1-4116 Changes
   
}