import { LightningElement,api,wire,track } from 'lwc';
import fetchLookupData from '@salesforce/apex/RIO_CstIntakeFormController.fetchLookUpData';
import fetchAdditionalWatchers from '@salesforce/apex/RIO_CstIntakeFormController.fetchAdditionalWatchers';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
const DELAY =300;
export default class MultiCustomLookup extends LightningElement {
    searchKey;
    searchWatcherKey;
    @api objectApiName;
    @api watcherObjectApiName;
    @api label;
    @api placeHolder;
    @api watcherFlag;
    @api contactFlag;
    @api isDisabled=false
    @api additionalWatchers;
    @api distributionList;
    hasRecords = false;
    lstOfRecords = [];
    selectedRecords = [];
    delayTimeout;
    @api iconName;

    lstOfWatchers = [];
    selectedWatcherRecords = [];
    hasWatcherRecords = false;

    recordIds = [];
    contactRecordIds = [];

    lessThanSymbol = '<';
    graterThanSymbo = '>';
   
    @wire(fetchLookupData, { searchKey: '$searchKey',
        objectApiName : '$objectApiName'
    })
    searchResults({ error, data }) {
        if (data) {
            this.hasRecords = data.length > 0? true:false;
            this.lstOfRecords = data;
        } else if (error) {
             console.error('Error:', error);
        }
    }

    @wire(fetchAdditionalWatchers, { 
        searchKey: '$searchWatcherKey',
        objectApiName : '$watcherObjectApiName' 
    })
    getAdditionalWatchers({ error, data }) {
        if (data) {
            this.hasWatcherRecords = data.length > 0 ? true : false;
            this.lstOfWatchers = data;
        }else if (error) {
            console.error('Error:', error);
        }
    }

      renderedCallback() {
        if (this.isDisabled) {
            const inputAligncenter = document.createElement('style');
            inputAligncenter.innerText = '.FlagClass .slds-input__icon_right {display : none !important}';
            document.body.appendChild(inputAligncenter);
        }
        else{
            const inputAligncenter = document.createElement('style');
            inputAligncenter.innerText = '.FlagClass .slds-input__icon_right {display : block !important}';
            document.body.appendChild(inputAligncenter);
        }
    }   
    handleChange(event){
        clearTimeout(this.delayTimeout)
        let value = event.target.value;
       // this.delayTimeout = setTimeout(() => {
            this.searchKey = value;
       // }, DELAY);
    }
    changeHandler(event){
        clearTimeout(this.delayTimeout)
        let value = event.target.value;
        this.delayTimeout = setTimeout(() => {
            this.searchWatcherKey = value;
        }, DELAY);

    }
    clickHandler(event){
        let recId = event.target.getAttribute("data-recid");
        console.log('@@@recId:'+recId);
        if(recId !== null){
            if(this.validateDuplicate(recId)){
                let selectedRecord = this.lstOfRecords.find(
                    (currItem) => currItem.Id === recId
                );
                let pill = 
                {
                    type: 'icon',
                    label: selectedRecord.Name + '<'+selectedRecord.Email+'>',
                    name: recId,
                    iconName: this.iconName,
                    alternativeText: selectedRecord.Name,
                };
                this.selectedRecords = [...this.selectedRecords,pill];
                this.contactRecordIds.push(recId);
                this.dispatchEvent(
                    new CustomEvent("sendcontacts", {
                        detail :{
                            selectedContacts : this.contactRecordIds 
                        } 
                }));
            }
        }
    }
    
    clickWatcherHandler(event){
        
        let recId = event.target.getAttribute("data-recordid");
        console.log('@@@recId:'+recId);
        if(recId !== null){
            if(this.validateWatcherDuplicate(recId)){
                let selectedRecord = this.lstOfWatchers.find(
                    (currItem) => currItem.Id === recId
                );
                let pill = 
                {
                    type: 'icon',
                    label: selectedRecord.Name + '<'+selectedRecord.Email__c+'>',
                    name: recId,
                    iconName: this.iconName,
                    alternativeText: selectedRecord.Name,
                };
                this.selectedWatcherRecords = [...this.selectedWatcherRecords,pill];
                this.recordIds.push(recId);
                console.log('@@@recordIds:'+this.recordIds);
                this.dispatchEvent(
                    new CustomEvent("sendwatchers", {
                        detail :{
                            selectedWatchers : this.recordIds
                        } 
                }));
            }
        }
    }
    get showPillContainer(){
        return this.selectedRecords.length > 0 ? true : false;
    }
    get showGroupPillContainer(){
        return this.selectedWatcherRecords.length > 0 ? true : false;
    }
    
     @api toDisableSeMultipicklistValues(){
        const inputAligncenter = document.createElement('style');
        inputAligncenter.innerText = '.pillerClass .slds-pill__remove {display: none !important;}';           
        document.body.appendChild(inputAligncenter);
   }


    handleItemRemove(event) {
        const index = event.detail.index;
        this.selectedRecords.splice(index, 1);
        this.contactRecordIds.splice(index,1);
        this.dispatchEvent(
            new CustomEvent("sendcontacts", {
                detail :{
                    selectedContacts : this.contactRecordIds
                } 
        }));
    }
    handleGroupItemRemove(event) {
        const index = event.detail.index;
        this.selectedWatcherRecords.splice(index, 1);
        this.recordIds.splice(index,1);
        console.log('@@@recordIds:'+this.recordIds);
        this.dispatchEvent(
            new CustomEvent("sendwatchers", {
                detail :{
                    selectedWatchers : this.recordIds
                } 
        }));
    }
    validateDuplicate(selectedRecord){
        console.log('@@@selectedRecord:'+selectedRecord);
        let isValid = true;
        let isRecordAlreadySelected = this.selectedRecords.find(currItem => currItem.name === selectedRecord);
        if(isRecordAlreadySelected){
            isValid = false;
            this.handleToastMessage('Error!','Contact Already Added','error');
        }else{
            isValid = true;
        }
        return isValid;
    }
    validateWatcherDuplicate(selectedRecord){
        console.log('@@@selectedRecord:'+selectedRecord);
        let isValid = true;
        let isRecordAlreadySelected = this.selectedWatcherRecords.find(currItem => currItem.name === selectedRecord);
        if(isRecordAlreadySelected){
            isValid = false;
            this.handleToastMessage('Error!','Additional Watcher Already Added','error');
        }else{
            isValid = true;
        }
        return isValid;
    }
    handleToastMessage(title,messageText,variantText){
        this.dispatchEvent(
            new ShowToastEvent({
                title : title,
                message :messageText,
                variant : variantText
            })
        );
    }
}