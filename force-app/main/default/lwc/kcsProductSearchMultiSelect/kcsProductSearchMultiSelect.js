import { LightningElement,api,track,wire } from 'lwc';
import getResults from '@salesforce/apex/KCSGenericSearchController.getResults';
import getCurrentUser from '@salesforce/apex/KCSGenericSearchController.getCurrentUser';
import getResultsOfRecords from '@salesforce/apex/KCSGenericSearchController.getResultsOfRecords';
import getRelatedProduct from '@salesforce/apex/KCSGenericSearchController.getRelatedProduct';
import getRelatedPrdt from '@salesforce/apex/KCSMeetingNotesLWCController.getRelatedRecords';
import SEARCHOFFSET from '@salesforce/label/c.KCS_Interaction_Search_Offset';
const SEARCHOFFSETVAL = parseInt(SEARCHOFFSET, 10);
import Id from "@salesforce/user/Id";

export default class KcsProductSearchMultiSelect extends LightningElement {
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
    @api iconName1 = 'action:new_account'
    @api LoadingText = false;
    @track txtclassname = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
    @track messageFlag = false;
    @api placeholder ; //Pass From Parent//
    @track _prdtFromPipeline;
    // START KS1-4116 Changes
    @track _initialSelectedRecords = [];
    @track _hasUnsavedChanges = false;
    // End KS1-4116 Changes

    connectedCallback(){
        if(typeof this.actRecordId !== "undefined" ){
         getRelatedPrdt({ actId : this.actRecordId, objName : 'Product', attType : '' })
        .then(result => {
            this.selectedRecords =[...result];
           
            this.dispatchEvent(new CustomEvent('initialproductrequired', { detail: { initialProducts: this.selectedRecords } }));

            this.error = undefined;
             let selRecords = this.selectedRecords;
             const selectedEvent = new CustomEvent('pdtselected', { detail: {selRecords}, });
             this.dispatchEvent(selectedEvent);
           
        })
        .catch(error => {
            console.log(JSON.stringify(error));
        }); 
     }
     this._initialSelectedRecords = JSON.parse(JSON.stringify(this.selectedRecords)); // KS1-4116 Changes
    }

    @api
    get prdtFromPipeline() {
        return this._prdtFromPipeline;
    }

    set prdtFromPipeline(value) {
            this._prdtFromPipeline = value;
            if(typeof value !== "undefined" && value.detail.selRecords.length > 0){
                this.handlePrdtFromPipeline(value);
            }     
    }

    
    @wire (getResultsOfRecords,{recordIdFromParent: '$parentRecordId'})
    wiredResultDate({data, error}){    
		if(data) {
            this.selectedRecords =[...data];
			this.error = undefined;
            let selRecords = this.selectedRecords;
            const selectedEvent = new CustomEvent('pdtselected', { detail: {selRecords}, });
            // Dispatches the event.
            this.dispatchEvent(selectedEvent);
		}else {
			this.error = error;
		}
	}
   
    @api
    toAddAutoPopulateValue(Id){
        
        //console.log('Imp Value from parent'+Id);
        getResultsOfRecords({ recordIdFromParent : Id })
        .then(result => {
            this.selectedRecords =[...result];
            let selRecords = this.selectedRecords;
            const selectedEvent = new CustomEvent('pdtselected', { detail: {selRecords,'value':'Function'}, });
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
            let selRecords = this.selectedRecords;
            const selectedEvent = new CustomEvent('extselected', { detail: {selRecords,'value':'Function'}, });
            // Dispatches the event.
            this.dispatchEvent(selectedEvent);  
            //console.log('Data from wire for Selected Record = '+JSON.stringify(this.selectedRecords))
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
                console.log(error);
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
        const selectedEvent = new CustomEvent('pdtselected', { detail: {selRecords,'value':'Selected'}, });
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
        const selectedEvent = new CustomEvent('pdtselected', { detail: {selRecords,'value':'Removed'}, });
        // Dispatches the event.
        this.dispatchEvent(selectedEvent);
        this.handleSelectionChange(); // KS1-4116 Changes
    }

    handlePrdtFromPipeline(event){
        let oppId = event.detail.selRecords[0].recId;
        let selectedPrdtId = [];
        for(let i = 0; i < this.selectedRecords.length; i++){
            selectedPrdtId.push(this.selectedRecords[i].recId);
        }
        getRelatedProduct({opptyId: oppId})
        .then(result => {
            console.log('selectedPrdtId:'+selectedPrdtId);
            if(event.detail.value == 'Selected' && result.length > 0 && (this.selectedRecords.length ==  0 || !selectedPrdtId.includes(result[0].recId))){
                
                
                this.selectedRecords.push(result[0]);
                this.txtclassname =  'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
                let selRecords = [];
                selRecords.push(result[0]);
                this.template.querySelectorAll('lightning-input').forEach(each => {
                    each.value = '';
                });
                const selectedEvent = new CustomEvent('pdtselected', { detail: {selRecords,'value':'Selected'}, });
                // Dispatches the event.
                
                this.dispatchEvent(selectedEvent);
            }else if(typeof this.actRecordId == "undefined" && event.detail.value == 'Removed' && result.length > 0 && this.selectedRecords.length >  0 && selectedPrdtId.includes(result[0].recId)){
                this.removePrdtRecord(result[0]);
            }
        })
        .catch(error => {
            console.log('-------error-------------'+error);
        });
    }

    removePrdtRecord (prdt){
        let selectRecId = [];
        let removedId = [];
        for(let i = 0; i < this.selectedRecords.length; i++){
            if(prdt.recId !== this.selectedRecords[i].recId){
                selectRecId.push(this.selectedRecords[i]);
            }else{
                removedId.push(this.selectedRecords[i]);
            }
                
        }
        this.selectedRecords = [...selectRecId];
        let selRecords = [...removedId];
        const selectedEvent = new CustomEvent('pdtselected', { detail: {selRecords,'value':'Removed'}, });
        // Dispatches the event.
        this.dispatchEvent(selectedEvent);
    }
    // START KS1-4116 Changes
    handleSelectionChange() {
        this._hasUnsavedChanges = JSON.stringify(this.selectedRecords) !== JSON.stringify(this._initialSelectedRecords);
        this.dispatchEvent(new CustomEvent('changeidentified', { detail: { hasUnsavedChanges: this._hasUnsavedChanges } }));
    }
    // End KS1-4116 Changes
}