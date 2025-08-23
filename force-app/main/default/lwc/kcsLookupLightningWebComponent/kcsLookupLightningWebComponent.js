import { LightningElement, api, track, wire } from 'lwc';
import getRelatedRecords from '@salesforce/apex/kcsLookupLWCController.getRelatedRecords';
// import getRelatedContacts from '@salesforce/apex/kcsLookupLWCController.getRelatedContacts';
import getRecordById from '@salesforce/apex/kcsLookupLWCController.getRecordById';
import getSolutionEnabledProducts from '@salesforce/apex/kcsLookupLWCController.getSolutionEnabledProducts'; //KS!-3992
import { FlowAttributeChangeEvent } from 'lightning/flowSupport';
const DELAY = 300; // Delay for debouncing

export default class CustomLookupLwc extends LightningElement {
    @api label = '';
    @api placeholder = 'Search Contacts...'; 
    @api selectedContactId = '';
    @api iconName = ''; // Change as needed
    @api accountId;
    @api selectedAccountId;
    _recordId; // Internal variable to store recordId
    @api selectedRecordId = '';  // ID of the selected record
    @api consultantRecordId = '';
    @track lstResult = []; // To store list of returned records   
    @track hasRecords = true; 
    @track searchKey = ''; // To store input field value    
    @track isSearchLoading = false; // To control loading spinner  
    delayTimeout;
    @track selectedRecord = {}; // To store selected lookup record in object format 
    @api objectType;
    @api isRequired;
    isAccountObject ;
    isProductObject ;
    isConsultantAccount;
    @track kcsSolutionEnabledProducts = []; //KS1-3992
    @api solutionEnabled = false; //KS1-3992
    // @api recordId
    
    @api // Watch the recordId property for changes
    set recordId(value) {
        this._recordId = value;
        if(value == null || value == ''){
            this.handleRemove();
        }
    }

    get recordId() {
        return this._recordId;
    }

    connectedCallback() {
        this.handleObject();
        this.loadDefaultRecord();
    }

    //KS1-3992 Fetch solution enabled product Ids
    @wire(getSolutionEnabledProducts)
    wiredSolutionEnabledProducts({error, data}){
        if(data){
            this.kcsSolutionEnabledProducts = data;
        }
    }

    // Fetch contacts when searchKey changes
    @wire(getRelatedRecords, { objectType: '$objectType', recordId: '$recordId', searchKey: '$searchKey', consultantRecordId: '$consultantRecordId' })
    searchResult({ data, error }) {
        this.isSearchLoading = false;
        if (data) {
            this.hasRecords = data.length > 0;
            this.lstResult = data.slice(0, 4); // Limit results
        } else if (error) {
            console.error('Error fetching records:', error);
        }
    }

    handleObject(){
        if(this.objectType == 'Account'){
            this.iconName = 'standard:account';
            this.isAccountObject = true;
            this.placeholder = 'Search Companies...';
            this.label = 'Company Name';
            this.isRequired = true;
        }
        else if(this.objectType == 'Contact'){
            this.iconName = 'standard:contact';
            this.placeholder = 'Search Contacts...';
            this.label = 'Key Contact';
        }else if(this.objectType == 'Product'){
            this.isProductObject = true;
            this.iconName = 'custom:custom87';
            this.placeholder = 'Search KCS Products...';
            this.label = 'Product';
            this.isRequired = true;
        }
        else if(this.objectType == 'KCS Product Close Date'){
            this.iconName = 'custom:custom25';
            this.placeholder = 'Search KCS Product Close Date...';
            this.label = 'KCS Sales Close Date';
            this.isRequired = true;
       } else{
            this.isConsultantAccount = true;
            this.iconName = 'standard:account';
            this.placeholder = 'Search Companies...';
            this.label = 'Consultant/Third Party';
        }
    }

    loadDefaultRecord(){
        if (this.selectedRecordId) {
            getRecordById({ sObjectId: this.selectedRecordId , objType:this.objectType})
                .then(result => {
                    this.selectedRecord = result;
                    this.solutionEnabled = this.kcsSolutionEnabledProducts.includes(this.selectedRecord.Id); //KS1-3992
                    this.handleSelectedRecordID(this.selectedRecordId, this.selectedRecord);
                })
                .catch(error => {
                    console.error('Error fetching records:', error);
                });
        }
    }

    // Update searchKey property on input field change  
    handleKeyChange(event) {
        this.isSearchLoading = true;
        window.clearTimeout(this.delayTimeout);
        const searchKey = event.target.value;
        this.delayTimeout = setTimeout(() => {
            this.searchKey = searchKey;
        }, DELAY);
        const lookupInputContainer = this.template.querySelector('.lookupInputContainer');
        const clsList = lookupInputContainer.classList;
        const whichEvent = event.target.getAttribute('data-source');
        if(searchKey != ''){
            if (whichEvent === 'searchInputField') {
                clsList.add('slds-is-open');
            }
        }else{
            clsList.remove('slds-is-open');
        }
    }

    // Toggle lookup result section on UI 
    toggleResult(event) {
        const lookupInputContainer = this.template.querySelector('.lookupInputContainer');
        const clsList = lookupInputContainer.classList;
        const whichEvent = event.target.getAttribute('data-source');
        if (whichEvent === 'searchInputField') {
            clsList.add('slds-is-open');
        } else if (whichEvent === 'lookupContainer') {
            clsList.remove('slds-is-open');
        }
    }

    // Clear selected lookup record  
    handleRemove() {
        this.searchKey = '';    
        this.selectedRecord = {};
        this.selectedRecordId = '';
        this.solutionEnabled = false; //KS1-3992
        this.lookupUpdateHandler(undefined); // Update value on parent component
        this.dispatchEvent(new FlowAttributeChangeEvent('selectedRecordId', this.selectedRecordId));
        // Show input field again
        const searchBoxWrapper = this.template.querySelector('.searchBoxWrapper');
        searchBoxWrapper.classList.remove('slds-hide');
        searchBoxWrapper.classList.add('slds-show');
        const pillDiv = this.template.querySelector('.pillDiv');
        pillDiv.classList.remove('slds-show');
        pillDiv.classList.add('slds-hide');
    }

    // Update selected record from search result 
    handleSelectedRecord(event) {
        const objId = event.currentTarget.dataset.recid; // get selected record Id 
        this.selectedRecord = this.lstResult.find(data => data.Id === objId); // find selected record from list 
        this.selectedRecordId = objId;
        this.solutionEnabled = this.kcsSolutionEnabledProducts.includes(this.selectedRecordId); //KS1-3992
        this.dispatchEvent(new FlowAttributeChangeEvent('selectedRecordId', this.selectedRecordId));
        this.lookupUpdateHandler(this.selectedRecord); // update value on parent component
        this.handleSelectRecordHelper(); // Helper to show/hide lookup result container on UI
    }

    handleSelectedRecordID(value, selectedRecord) {
        const objId = value; // get selected record Id 
        this.selectedRecord = selectedRecord; // find selected record from list 
        this.selectedRecordId = objId;
        this.lookupUpdateHandler(this.selectedRecord); // update value on parent component
        this.handleSelectRecordHelper(); // Helper to show/hide lookup result container on UI
    }

    // Helper method to show/hide lookup result container
    handleSelectRecordHelper() {
        this.template.querySelector('.lookupInputContainer').classList.remove('slds-is-open');

        const searchBoxWrapper = this.template.querySelector('.searchBoxWrapper');
        searchBoxWrapper.classList.remove('slds-show');
        searchBoxWrapper.classList.add('slds-hide');

        const pillDiv = this.template.querySelector('.pillDiv');
        pillDiv.classList.remove('slds-hide');
        pillDiv.classList.add('slds-show');
    }

    //Send selected lookup record to parent component using custom event
    lookupUpdateHandler(value) {
        const oEvent = new CustomEvent('lookupupdate', {
            detail: { selectedRecord: value}
        });
        this.dispatchEvent(oEvent);
    }
}