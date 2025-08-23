import { LightningElement, api, track } from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';
import CustomDataTableResource from '@salesforce/resourceUrl/CustomDataTable';
import searchReferences from '@salesforce/apex/DynamicListViewWidgetsController.searchReferences';
import getObjectName from '@salesforce/apex/DynamicListViewWidgetsController.findObjectNameFromRecordIdPrefix';

export default class DatatableLookupColumn extends LightningElement {
    @api placeholder;
    @api object;
    @api fieldName;
    @api value;
    @api context;
    @api editable;
    @api recordLink;
    @track showLookup;
    @track showLink = true;
    @api rowIndex;
    @api columnName;
    @track searchResults = [];
    @track showColor;
    eventClicked = false;
    eventClickedNull = false;

    get computedStyle() {
        return this.editable ? 'margin-top: 20px;' : 'margin-top: -20px';
    }

    renderedCallback() {
        Promise.all([
            loadStyle(this, CustomDataTableResource),
        ]).then(() => { });
        if (!this.guid) {
            this.guid = this.template.querySelector('.lookupBlock').getAttribute('id');
            this.dispatchEvent(
                new CustomEvent('itemregister', {
                    bubbles: true,
                    composed: true,
                    detail: {
                        callbacks: {
                            reset: this.reset,
                        },
                        template: this.template,
                        guid: this.guid,
                        name: 'c-datatable-lookup-column'
                    }
                })
            );
        }
    }

    handleEditClick(event) {
        console.log('Edit icon clicked ' + this.editable);
        this.showLookup = true;
        this.showLink = false;
    }

    handleBlur(event) {
        console.log('Line Number 30 ' + event.target.value);
        if (this.eventClicked) {
            this.showLookup = false;
            this.showLink = true;
        } else if (this.eventClickedNull) {
            this.showLookup = false;
            this.showLink = true;

        }
    }

    handleLookupChange(event) {
        console.log('Line number 23 ' + event.target.value);
        var checkValue = event.target.value;
        this.value = checkValue;
        if (checkValue == null || checkValue == '') {
            this.showLookup = true;
            this.showLink = false;
            this.eventClickedNull = true;

            const selectedValueEvent = new CustomEvent('valuechange', {
                composed: true,
                bubbles: true,
                cancelable: true,
                detail: {
                    data: {
                        eventFired: "lookup",
                        context: this.context,
                        value: '',
                        field: this.fieldName
                    }
                }
            });
            console.log('Line Number 112 ' + JSON.stringify(selectedValueEvent.detail));
            this.dispatchEvent(selectedValueEvent);
        }
    
    }

    handleSearch(event) {
        this.eventClickedNull = false;
        const searchString = event.target.value;
        const fieldApiName = event.target.dataset.apiName;
        const objectApiName = event.target.dataset.objectApiName;
        console.log('Line number 71 ' + searchString);
        console.log('Line number 72 ' + fieldApiName);
        console.log('Line number 73 ' + objectApiName);
        if (searchString) {
            searchReferences({ inputWrapper: { searchString, fieldApiName, objectApiName } })
                .then(results => {
                    console.log('Line number 77 ' + JSON.stringify(results));
                    this.searchResults = results;
                })
                .catch(error => {
                    console.error('Error calling Apex method:', error);
                });
        } else {
            this.searchResults = [];
        }
    }

    handleSelect(event) {
        //Get the selected record's data from the clicked list item
        const selectedRecordId = event.currentTarget.dataset.id;
        const selectedRecordMainField = event.currentTarget.dataset.mainfield;
        console.log('Line Number 117 ' + selectedRecordId);
        console.log('Line Number 119 ' + selectedRecordMainField);
        console.log('Line Number 118 ' + this.fieldName);
        this.value = selectedRecordMainField;

        // Dispatch an event to pass the selected value back to the parent component
        const selectedValueEvent = new CustomEvent('valuechange', {
            composed: true,
            bubbles: true,
            cancelable: true,
            detail: {
                data: {
                    eventFired: "lookup",
                    context: this.context,
                    value: selectedRecordId,
                    field: this.fieldName
                }
            }
        });
        console.log('Line Number 137 ' + JSON.stringify(selectedValueEvent.detail));
        //Dispatch the event to the parent component
        this.dispatchEvent(selectedValueEvent);
        this.showLookup = true;
        this.showLink = false;
        this.showColor = true;
        //close the search results dropdown (if you want to hide it after selection)
        this.searchResults = [];

        var objectName;
        if (this.recordLink != null && typeof this.recordLink === 'string') {
            this.recordLink = this.recordLink.replace(/\/\w{15,18}(?=\/view)/, '/' + selectedRecordId);
        } else {
            getObjectName({ recordIdOrPrefix: selectedRecordId })
                .then(results => {
                    console.log('Line number 151 ' + results);
                    objectName = results;
                })
                .catch(error => {
                    console.error('Error calling Apex method:', error);
                });
            this.recordLink = `https://kkr--partial.sandbox.lightning.force.com/lightning/r/${objectName}/${selectedRecordId}/view`;
        }
        this.eventClicked = true;
    }

    reset = (context) => {
        if (this.context !== context) {
            this.showLookup = false;
        }
    }

}