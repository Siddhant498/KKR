import { LightningElement,api,wire} from 'lwc';
import fetchLookupData from '@salesforce/apex/KCSCoinvestmentDealController.fetchLookupData';
import fetchDefaultRecord from '@salesforce/apex/KCSCoinvestmentDealController.fetchDefaultRecord';
import updateRecordField from '@salesforce/apex/KCSCoinvestmentDealController.updateRecordField';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';


const DELAY = 300; // dealy apex callout timing in miliseconds  

export default class KcsCoinvestmentDeal extends LightningElement {
    // public properties with initial default values 
    @api label = 'Co-Investment Deal';
    @api placeholder = 'search...'; 
    @api iconName = 'standard:account';
    @api defaultRecordId = '';
    @api recordId;
    showSaveButton = false;
    @api runningfromFlow = false;
    @api objectApiName = 'Opportunity';
    @api readOnly = false;

    // private properties 
    lstResult = []; // to store list of returned records   
    hasRecords = true; 
    searchKey=''; // to store input field value    
    isSearchLoading = false; // to control loading spinner  
    delayTimeout;
    @api selectedRecord = {}; // to store selected lookup record in object formate 
    @api coinvesmentid;
   // initial function to populate default selected lookup record if defaultRecordId provided  
    connectedCallback(){
         if(this.recordId != '' && this.objectApiName){
            console.log('connected call back');
            fetchDefaultRecord({ recordId: this.recordId, objectApiName: this.objectApiName  })
            .then((result) => {
                
                if(result != null){
                    this.selectedRecord = result;
                    this.coinvesmentid = this.selectedRecord.Id;
                    console.log('selected record is--->'+JSON.stringify(this.selectedRecord));
                    console.log('coinvestmentId is :',this.coinvesmentid);
                    this.handelSelectRecordHelper(); // helper function to show/hide lookup result container on UI
                }
            })
            .catch((error) => {
                this.error = error;
                this.selectedRecord = {};
            });
         }
         if(this.objectApiName == 'Sales__c'){
            this.readOnly = true;
         }
    }

    // wire function property to fetch search record based on user input
    @wire(fetchLookupData, { searchKey: '$searchKey' })
     searchResult(value) {
        const { data, error } = value; // destructure the provisioned value
        this.isSearchLoading = false;
        if (data) {
             this.hasRecords = data.length == 0 ? false : true; 
             this.lstResult = JSON.parse(JSON.stringify(data)); 
         }
        else if (error) {
            console.log('(error---> ' + JSON.stringify(error));
         }
    };
       
  // update searchKey property on input field change  
    handleKeyChange(event) {
        // Debouncing this method: Do not update the reactive property as long as this function is
        // being called within a delay of DELAY. This is to avoid a very large number of Apex method calls.
        this.isSearchLoading = true;
        window.clearTimeout(this.delayTimeout);
        const searchKey = event.target.value;
        this.delayTimeout = setTimeout(() => {
        this.searchKey = searchKey;
        }, DELAY);
    }


    // method to toggle lookup result section on UI 
    toggleResult(event){
        const lookupInputContainer = this.template.querySelector('.lookupInputContainer');
        const clsList = lookupInputContainer.classList;
        const whichEvent = event.target.getAttribute('data-source');
        switch(whichEvent) {
            case 'searchInputField':
                clsList.add('slds-is-open');
               break;
            case 'lookupContainer':
                clsList.remove('slds-is-open');    
            break;                    
           }
    }

   // method to clear selected lookup record  
   handleRemove(){
    this.searchKey = '';    
    this.selectedRecord = {};
    this.lookupUpdatehandler(undefined); // update value on parent component as well from helper function 
    
    // remove selected pill and display input field again 
    const searchBoxWrapper = this.template.querySelector('.searchBoxWrapper');
     searchBoxWrapper.classList.remove('slds-hide');
     searchBoxWrapper.classList.add('slds-show');

     const pillDiv = this.template.querySelector('.pillDiv');
     pillDiv.classList.remove('slds-show');
     pillDiv.classList.add('slds-hide');
  }

  // method to update selected record from search result 
handelSelectedRecord(event){   
     var objId = event.target.getAttribute('data-recid'); // get selected record Id 
     this.selectedRecord = this.lstResult.find(data => data.Id === objId); // find selected record from list 
     this.coinvesmentid = this.selectedRecord.Id;
     this.lookupUpdatehandler(this.selectedRecord); // update value on parent component as well from helper function 
     this.handelSelectRecordHelper(); // helper function to show/hide lookup result container on UI
}

/*COMMON HELPER METHOD STARTED*/

handelSelectRecordHelper(){
    this.template.querySelector('.lookupInputContainer').classList.remove('slds-is-open');

     const searchBoxWrapper = this.template.querySelector('.searchBoxWrapper');
     searchBoxWrapper.classList.remove('slds-show');
     searchBoxWrapper.classList.add('slds-hide');

     const pillDiv = this.template.querySelector('.pillDiv');
     pillDiv.classList.remove('slds-hide');
     pillDiv.classList.add('slds-show');     
}

    // send selected lookup record to parent component using custom event
    lookupUpdatehandler(value){    
        const oEvent = new CustomEvent('lookupupdate',{
            'detail': {selectedRecord: value}
        });
        this.dispatchEvent(oEvent);
    }
    enableButton(){
        if(this.runningfromFlow === true){
            this.showSaveButton = false;
        }else{
            this.showSaveButton = true;
        }  
    }
    handleInputChange(event){
        console.log('Sandesh Checking',event.target.value);
        this.showSaveButton = event.target.value === null ? true : false;
    }

    handleClick(){
        updateRecordField({ recordId: this.recordId, SelectedRecordId: this.selectedRecord.Id })
            .then(() => {
                // Handle success (e.g., show a success message)
                
                this.showSaveButton = false;
                
                this.showToast('Success', 'Record updated successfully', 'success');
                // Refresh the page
                //eval("$A.get('e.force:refreshView').fire();");
                return refreshApex(this.wiredData);
            })
            .catch(error => {
                // Handle error (e.g., show an error message)
                this.showToast('Error', 'Error updating record: ' + error.body.message, 'error');
            });

    }
    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(event);
    }


}