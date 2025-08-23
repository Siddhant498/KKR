import { LightningElement, api } from 'lwc';
import fetchRecords from '@salesforce/apex/CustomLookupController.fetchRecords';
/** The delay used when debouncing event handlers before invoking Apex. */
const DELAY = 500;

export default class CustomLookup extends LightningElement {
    @api helpText = "custom search lookup";
    @api label = "Owner";
    @api required;
    @api selectedIconName = "standard:user";
    @api objectLabel = "Owner";
    recordsList = [];
    selectedRecordName;

    @api objectApiName = "User";
    @api fieldApiName = "Name";
    @api otherFieldApiName = "Email";
    @api searchString = "";
    @api selectedRecordId = "";
    @api parentRecordId;
    @api parentFieldApiName;
    @api checkDisableManageAs; ////FECS-11027: Variable Added:checkDisableManageAs.
    @api 
    set defaultId(value){
        console.log('==>selectedRecordId value::',value);
        this.defaultIdCopy = value;
        this.selectedRecordId = value;
    }
    get defaultId(){
        return this.defaultIdCopy;
    }

    @api 
    set defaultName(value){
        console.log('==>selectedRecordName::',value);
        this.defaultNameCopy = value;
        this.selectedRecordName = value;
    }
    get defaultName(){
        return this.defaultNameCopy;
    }

    preventClosingOfSerachPanel = false;

    get methodInput() {
        return {
            objectApiName: this.objectApiName,
            fieldApiName: this.fieldApiName,
            otherFieldApiName: this.otherFieldApiName,
            searchString: this.searchString,
            selectedRecordId: this.selectedRecordId,
            parentRecordId: this.parentRecordId,
            parentFieldApiName: this.parentFieldApiName
        };
    }

    get showRecentRecords() {
        if (!this.recordsList) {
            return false;
        }
        return this.recordsList.length > 0;
    }

    //getting the default selected record
    connectedCallback() {
        if (this.selectedRecordId) {
            this.fetchSobjectRecords(true);
        }
    }

    //call the apex method
    fetchSobjectRecords(loadEvent) {
        console.log('Line number 74 '+ JSON.stringify(this.methodInput));
        fetchRecords({
            inputWrapper: this.methodInput
        }).then(result => {
            if (loadEvent && result) {
                this.selectedRecordName = result[0].mainField;
            } else if (result) {
                this.recordsList = result;
                console.log('Line number 82 '+ JSON.stringify(this.recordsList));
            } else {
                this.recordsList = [];
            }
        }).catch(error => {
            console.log(error);
        })
    }

    get isValueSelected() {
        return this.selectedRecordId;
    }

    //handler for calling apex when user change the value in lookup
    handleChange(event) {
        this.searchString = event.target.value;
        console.log('Line number 95 '+this.searchString);
        this.fetchSobjectRecords(false);
    }

    //handler for clicking outside the selection panel
   /* handleBlur() {
        this.recordsList = [];
        this.preventClosingOfSerachPanel = false;
    }

    //handle the click inside the search panel to prevent it getting closed
    handleDivClick() {
        this.preventClosingOfSerachPanel = true;
    }*/

    //handler for deselection of the selected item
    handleCommit() {
        this.selectedRecordId = "";
        this.selectedRecordName = "";
        const selectedEvent = new CustomEvent('valueselected', {
            detail: ''
        });
        //dispatching the custom event
        this.dispatchEvent(selectedEvent);
    }

    //handler for selection of records from lookup result list
    handleSelect(event) {
        console.log('Line number testing 125');
        let selectedRecord = {
            mainField: event.currentTarget.dataset.mainfield,
            subField: event.currentTarget.dataset.subfield,
            id: event.currentTarget.dataset.id
        };
        console.log('Line number testing 131 '+JSON.stringify(selectedRecord));

        this.selectedRecordId = selectedRecord.id;
        this.selectedRecordName = selectedRecord.mainField;
        this.recordsList = [];
        // Creates the event
        const selectedEvent = new CustomEvent('valueselected', {
            detail: selectedRecord
        });
        //dispatching the custom event
        this.dispatchEvent(selectedEvent);
    }
    
    //to close the search panel when clicked outside of search input
    handleInputBlur(event) {
        // Debouncing this method: Do not actually invoke the Apex call as long as this function is
        // being called within a delay of DELAY. This is to avoid a very large number of Apex method calls.
        window.clearTimeout(this.delayTimeout);
        // eslint-disable-next-line @lwc/lwc/no-async-operation
        this.delayTimeout = setTimeout(() => {
            if (!this.preventClosingOfSerachPanel) {
                this.recordsList = [];
            }
            this.preventClosingOfSerachPanel = false;
        }, DELAY);
    }
}