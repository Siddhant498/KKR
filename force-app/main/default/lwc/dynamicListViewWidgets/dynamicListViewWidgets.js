import { LightningElement, api, track } from 'lwc';
import getFilteredFields from '@salesforce/apex/DynamicListViewWidgetsController.getFilteredObjectFields';
import searchReferences from '@salesforce/apex/DynamicListViewWidgetsController.searchReferences';
const DELAY = 500;

export default class DynamicListViewWidgets extends LightningElement {
    @api objectNameSelected;
    @api filterObjectName;
    @track metadataRecords = [];
    preventClosingOfSearchPanel = false;
    delayTimeout; // To store the timeout reference for debouncing
    @track previousValue = {};
    @api manageFilterSettings;
    @api widgetFilterInfo = [];
    selectedFilterValues = {}; // Store selected filter values for cache data
    @api isOwnerEnabled;

    connectedCallback() {
        this.getFieldMetaData();
    }

    @api
    callMethodFromParent() {
        this.getFieldMetaData();
    }

    //Method to apply CSS. 
    get lastFilterClass() {
        // Check if any checkbox field exists in the 'fields' array before the last field
        const checkboxExistsBeforeLastField = this.metadataRecords.some((field, index) =>
            field.isCheckbox === true && index < this.metadataRecords.length - 1
        );
        const lastField = this.metadataRecords[this.metadataRecords.length - 1];
        const lastFieldIsCheckbox = lastField && lastField.isCheckbox === true;

        // Condition 1: Checkbox exists before last field, and the last field is picklist or text
        if (checkboxExistsBeforeLastField && (lastField.type === 'picklist' || lastField.type === 'text')) {
            return 'sleek-refresh-with-checkbox slds-m-left_xx-small custom-picklist-text';
        }
        // Condition 2: Checkbox exists before last field, and the last field is reference
        if (checkboxExistsBeforeLastField && lastField.type === 'reference') {
            return 'sleek-refresh-with-checkbox slds-m-left_xx-small custom-reference';
        }
        // Condition 3: Last field is a checkbox
        if (lastFieldIsCheckbox) {
            return 'sleek-refresh-with-checkbox slds-m-left_xx-small';
        }
        // By-default condition: Apply sleek-refresh style
        return 'sleek-refresh slds-m-left_xx-small';
    }

    //Method to apply CSS. 
    get checkIfOnlyCheckFilter() {

        const allBooleanFilters = this.metadataRecords && this.metadataRecords.length > 0 && this.metadataRecords.every(field => field.isCheckbox);
        if (allBooleanFilters) {
            this.dispatchWidgetStyleEvent(undefined);
        } else if (!allBooleanFilters && this.metadataRecords.length > 0) {
            console.log('Line number 39 ' + JSON.stringify(this.metadataRecords));
            this.dispatchWidgetStyleEvent(true);
        } else {
            this.dispatchWidgetStyleEvent(false);
        }
        var marginWidth;
        if (this.isOwnerEnabled) {
             marginWidth = 'margin-top:2rem';
        } else {
             marginWidth = 'margin-top:2.75rem'; //3.5remChange
        }
        return allBooleanFilters ? 'margin-bottom:-1.5rem;' : marginWidth;
    }

    dispatchWidgetStyleEvent(widgetStyleRequired) {
        const widgetStyleEvent = new CustomEvent('widgetstylerequired', {
            detail: widgetStyleRequired
        });
        this.dispatchEvent(widgetStyleEvent);
    }

    // Fetch metadata fields to be visible on the screen from the Apex controller
    /*getFieldMetaData() {
        console.log('Line Number 33 ' + this.manageFilterSettings);
        console.log('Line Number 34 ' + JSON.stringify(this.widgetFilterInfo));
        console.log('Line Number 35 ' + this.filterObjectName);

        getFilteredFields({ recordName: this.objectNameSelected, manageFilterSettings: this.manageFilterSettings, widgetFilterInfo: this.widgetFilterInfo, filterObjectName: this.filterObjectName })
            .then(data => {
                if (data) {
                    console.log('Line number 82 ' + JSON.stringify(data));
                    this.metadataRecords = data.map((field, index) => ({
                        ...field,
                        isPicklist: field.type === 'PICKLIST',
                        isReference: field.type === 'REFERENCE',
                        isText: field.type === 'STRING',
                        isCheckbox: field.type === 'BOOLEAN',
                        searchResults: [],
                        selectedRecordName: '',
                        selectedRecordId: '',
                        value: field.type === 'BOOLEAN' ? false : '',
                        isLastFilter: index === data.length - 1 
                    }));
                } else {
                    console.log('Line number 51 ::No filter Founds ');
                    this.metadataRecords = [];
                }
                console.log('Line Number 42 ', JSON.stringify(this.metadataRecords));

                const metadataEvent = new CustomEvent('filtermetadatapassed', {
                    detail: this.metadataRecords
                });
                this.dispatchEvent(metadataEvent);
            })
            .catch(error => {
                console.error('Error fetching metadata fields:', error);
            });
    }*/

    // Method to fetch metadata fields to be visible on the screen from the Apex controller
    getFieldMetaData() {
        this.storeSelectedValues();
        console.log('Line Number 114 ' + this.manageFilterSettings);
        console.log('Line Number 115 ' + JSON.stringify(this.widgetFilterInfo));
        console.log('Line Number 116 ' + this.filterObjectName);

        getFilteredFields({
            recordName: this.objectNameSelected,
            manageFilterSettings: this.manageFilterSettings,
            widgetFilterInfo: this.widgetFilterInfo,
            filterObjectName: this.filterObjectName
        })
            .then(data => {
                if (data) {
                    this.metadataRecords = data.map((field, index) => {
                        // Retain the selected value from `selectedFilterValues`
                        let selectedValue = this.selectedFilterValues[field.apiName];
                        console.log('Line Number 129 ' + field.apiName);
                        console.log('Line Number 129-1 ' + selectedValue);

                        if (field.type === 'BOOLEAN' && selectedValue === undefined) {
                            selectedValue = false;
                        } else if (selectedValue === undefined) {
                            selectedValue = '';
                        }
                        console.log('Line Number 129-Boolean ' + selectedValue);

                        return {
                            ...field,
                            isPicklist: field.type === 'PICKLIST',
                            isReference: field.type === 'REFERENCE',
                            isText: field.type === 'STRING',
                            isCheckbox: field.type === 'BOOLEAN',
                            searchResults: [],
                            selectedRecordName:'',
                            selectedRecordId:'',
                            value: selectedValue,
                            isLastFilter: index === data.length - 1
                        };
                    });
                } else {
                    this.metadataRecords = [];
                }
                const metadataEvent = new CustomEvent('filtermetadatapassed', {
                    detail: this.metadataRecords
                });
                this.dispatchEvent(metadataEvent);
            })
            .catch(error => {
                console.error('Error fetching metadata fields:', error);
            });
        console.log('Line Number 129-debug ' + JSON.stringify(this.metadataRecords));

    }

    storeSelectedValues() {
        // Save the currently selected filter values as cache::selectedFilterValues
        this.metadataRecords.forEach(field => {
            console.log('Line Number 159 ' + field);
            console.log('Line Number 159 ' + field.value);
            if (field.value || field.selectedRecordName) {
                this.selectedFilterValues[field.apiName] = field.value || field.selectedRecordName;
            }
        });
    }

    handleResetFilters() {
        this.metadataRecords = this.metadataRecords.map(field => {
            let value = typeof field.value === 'boolean' ? false : '';
            return { ...field, value: value, selectedRecordName: '', selectedRecordId: '' };
        });

        //reset filters to blank
        this.selectedFilterValues = {};

        const resetEventDetail = {
            message: 'All filters have been reset to blank',
            resetType: 'All'
        };
        if (this.delayTimeout) {
            clearTimeout(this.delayTimeout);
        }
        this.delayTimeout = setTimeout(() => {
            this.dispatchEvent(new CustomEvent('filtersreset', { detail: resetEventDetail }));
        }, 100);
    }

    handleChangeCheckbox(event) {
        const fieldApiName = event.target.dataset.apiName;
        const newValue = event.target.checked;
        console.log('Line Number 129-2 ' + newValue);
        this.metadataRecords = this.metadataRecords.map(field => {
            if (field.apiName === fieldApiName) {
                return {
                    ...field,
                    value: newValue
                };
            }
            return field;
        });

        this.selectedFilterValues[fieldApiName] = newValue;
        console.log('Updated metadataRecords:', JSON.stringify(this.metadataRecords));
        console.log('Updated selectedFilterValues:', JSON.stringify(this.selectedFilterValues));

        const eventDetail = {
            fieldApiName: fieldApiName,
            newValue: newValue,
        };

        if (this.delayTimeout) {
            clearTimeout(this.delayTimeout);
        }
        // Dispatch the event after the 100ms delay
        this.delayTimeout = setTimeout(() => {
            this.dispatchEvent(new CustomEvent('fieldchange', { detail: eventDetail }));
        }, 100);
    }

    handleChange(event) {
        const fieldApiName = event.target.dataset.apiName;
        const newValue = event.target.value;
        const dataType = event.target.dataset.type;

        this.metadataRecords = this.metadataRecords.map(field => {
            if (field.apiName === fieldApiName) {
                return {
                    ...field,
                    value: newValue
                };
            }
            return field;
        });

        // update selectedFilterValues
        this.selectedFilterValues[fieldApiName] = newValue;
        console.log('Updated metadataRecords:', JSON.stringify(this.metadataRecords));
        console.log('Updated selectedFilterValues:', JSON.stringify(this.selectedFilterValues));

        const eventDetail = {
            fieldApiName: fieldApiName,
            newValue: newValue,
        };

        if (dataType === 'STRING') {
            if (this.delayTimeout) {
                clearTimeout(this.delayTimeout);
            }

            this.delayTimeout = setTimeout(() => {
                console.log('String Data - Line Number 99 ' + JSON.stringify(eventDetail));
                // for string type, apply a delay of (1000ms)
                this.dispatchEvent(new CustomEvent('fieldchange', { detail: eventDetail }));
            }, 1000);
        } else {
            if (this.delayTimeout) {
                clearTimeout(this.delayTimeout);
            }

            this.delayTimeout = setTimeout(() => {
                console.log('Non-String Data - Line Number 99 ' + JSON.stringify(eventDetail));
                this.dispatchEvent(new CustomEvent('fieldchange', { detail: eventDetail }));
            }, 100);
        }
    }

    // handle the search input for reference fields
    handleSearch(event) {
        const searchString = event.target.value;
        const fieldApiName = event.target.dataset.apiName;
        const objectApiName = event.target.dataset.objectApiName;

        if (searchString) {
            searchReferences({ inputWrapper: { searchString, fieldApiName, objectApiName } })
                .then(results => {
                    this.updateFieldSearchResults(fieldApiName, results);
                })
                .catch(error => {
                    console.error('Error calling Apex method:', error);
                });
        } else {
            this.updateFieldSearchResults(fieldApiName, []);
        }
    }

    // update the search results for the relevant field
    updateFieldSearchResults(apiName, results) {
        this.metadataRecords = this.metadataRecords.map(field => {
            if (field.apiName === apiName) {
                return { ...field, searchResults: results };
            }
            return field;
        });
    }

    // debounce blur to prevent unnecessary search result clearing
    handleInputBlur(event) {
        const fieldApiName = event.target.dataset.apiName;
        window.clearTimeout(this.delayTimeout);
        this.delayTimeout = setTimeout(() => {
            if (!this.preventClosingOfSearchPanel) {
                this.updateFieldSearchResults(fieldApiName, []);
            }
            this.preventClosingOfSearchPanel = false;
        }, DELAY);
    }

    handleSelect(event) {
        const fieldApiName = event.currentTarget.dataset.apiName;
        const selectedRecord = {
            fieldApiName: fieldApiName,
            newValue: event.currentTarget.dataset.id,
            mainField: event.currentTarget.dataset.mainfield,
        };

        if (selectedRecord.newValue == null || selectedRecord.newValue === '') {
            selectedRecord.newValue = '';
            selectedRecord.mainField = '';
        }
        // check if the value has changed from something to null (deselecting)
        const previousSelectedValue = this.previousValue[fieldApiName];
        console.log('Line Number 258 ' + previousSelectedValue);

        if (previousSelectedValue !== selectedRecord.mainField) {
            this.metadataRecords = this.metadataRecords.map(field => {
                if (field.apiName === fieldApiName) {
                    return {
                        ...field,
                        selectedRecordName: selectedRecord.mainField,
                        selectedRecordId: selectedRecord.newValue,
                        value: selectedRecord.mainField
                    };
                }
                return field;
            });
            console.log('Line Number 181 ' + JSON.stringify(selectedRecord));
            if (previousSelectedValue != undefined) {
                this.dispatchEvent(new CustomEvent('fieldchange', { detail: selectedRecord }));
            }
            // update previous value after selection/deselection
            this.previousValue[fieldApiName] = selectedRecord.mainField;
            // also update selectedFilterValues to track the selected field value
            this.selectedFilterValues[fieldApiName] = selectedRecord.mainField;
            console.log('Updated metadataRecords:', JSON.stringify(this.metadataRecords));
            console.log('Updated selectedFilterValues:', JSON.stringify(this.selectedFilterValues));
        } else {
            return;
        }
    }
}