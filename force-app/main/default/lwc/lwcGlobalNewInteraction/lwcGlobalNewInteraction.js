import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { reduceErrors } from 'c/lwcUtils';
import initialize from '@salesforce/apex/GlobalInteraction.initialize';
import lookupSearch from '@salesforce/apex/GlobalInteraction.lookupSearch';
import insertInteraction from '@salesforce/apex/GlobalInteraction.insertInteraction';
import useEnhancedCatching from '@salesforce/apex/GlobalInteraction.useEnhancedCatching';
import storeErrorData from '@salesforce/apex/GlobalInteraction.storeErrorData';

/**
 * @wire
 **/
import Id from '@salesforce/user/Id';
import PROFILE_NAME_FIELD from '@salesforce/schema/User.Profile.Name';

const fields = [PROFILE_NAME_FIELD];

export default class LwcGlobalNewInteraction extends NavigationMixin(LightningElement) {
    @api recordTypeName = 'Meeting';

    userId = Id;
    isLoading = false;
    isInitializing = false;
    interaction = {};
    iconMap = {};
    employeeLookup = { label: 'KKR Attendees', selectedIds: [], errors: [] };
    contactLookup = { label: 'Contacts', selectedIds: [], errors: [] };
    companyLookup = { label: 'Companies', selectedIds: [], errors: [] };
    fundLookup = { label: 'Products', selectedIds: [], errors: [] };
    oppLookup = { label: 'Pipelines', selectedIds: [], errors: [] };
    branchLookup = { label: 'Branches', selectedIds: [], errors: [] };
    startDateTime = new Date().toISOString();
    endDateTime = new Date().toISOString();
    useAutoRecovery = false;


    get isMeeting() {
        return this.recordTypeName === 'Meeting';
    }

    get isTask() {
        return this.recordTypeName === 'Task';
    }

    get saveButtonLabel() {
        return 'Save'; // this.isMeeting ? 'Save & Next' : 'Save';
    }

    get pwUser() {
        return (getFieldValue(this.user.data, PROFILE_NAME_FIELD) === 'Private Wealth') ? true : false; //if current user is a Private Wealth profile
    }

    get pwIntlUser() {
        return (getFieldValue(this.user.data, PROFILE_NAME_FIELD) === 'Private Wealth INTL') ? true : false; //if current user is a Private Wealth INTL profile
    }

    get pwRIAUser() {
        return (getFieldValue(this.user.data, PROFILE_NAME_FIELD) === 'Private Wealth RIA') ? true : false; //if current user is a Private Wealth RIA profile
    }

    get pwRIRADelUser() {
        return (getFieldValue(this.user.data, PROFILE_NAME_FIELD) === 'Private Wealth RIA - DEL') ? true : false; //if current user is a Private Wealth RIA DEL profile
    }

    get adminUser() {
        return (getFieldValue(this.user.data, PROFILE_NAME_FIELD) === 'System Administrator') ? true : false; //if current user is an admin
    }
    get isActivityTypeRequired() {
        return this.pwIntlUser;
    }

    get showProducts() {
        return this.pwUser;
    }

    get showFunds() {
        return !this.pwUser;
    }

    get showBranches() {
        return this.pwRIAUser
    }

    get showEmailBody() {
        return this.isMeeting || (this.pwRIAUser && !this.isTask);
    }

    get showDescription() {
        return !this.isMeeting || this.pwRIAUser
    }

    get showInteractionReason() {
        return !this.pwRIAUser;
    }

    get showAudience() {
        return !this.pwRIAUser;
    }

    get showCPGCInteractionFields() {
        return (this.pwRIAUser || this.pwUser || this.pwIntlUser || this.pwRIRADelUser || this.adminUser);
    }

    @wire(getRecord, { recordId: '$userId', fields })
    user

    validate() {
        let isValid = true;
        const lookupFields = this.template.querySelectorAll('c-lookup');
        if (lookupFields) {
            lookupFields.forEach((lookupElement) => {
                isValid = isValid && this.checkForErrors(lookupElement);
            });
        }
        const inputFields = this.template.querySelectorAll('lightning-input-field');
        if (inputFields) {
            inputFields.forEach((fld) => {
                isValid = isValid && fld.reportValidity();
            });
        }
        console.log(this.template.querySelector('.slds-has-error'));
        return isValid;
    }

    onCancel() {
        this.dispatchEvent(new CustomEvent('dismiss'));
    }

    onSave() {
        this.template.querySelector('button[data-id="btnSubmitForm"]').click();
    }

    onRecordEditFormSubmit(event) {
        event.preventDefault();
        if (!this.validate()) return;

        const fields = event.detail.fields;
        Object.keys(fields).forEach((fldName) => {
            this.interaction[fldName] = fields[fldName];
        });
        // console.log(this.interaction);
        let interactionLinkList = [];
        for (let lookupField of ['employeeLookup', 'contactLookup', 'companyLookup', 'fundLookup', 'oppLookup', 'branchLookup']) {
            this[lookupField].selectedIds.forEach((lookup) => {
                let interactionLink = {};
                interactionLink[this[lookupField].widget.CT_UI__AutoComplete_Target_Field__c] = lookup.id;
                interactionLinkList.push(interactionLink);
            });
        }
        console.log(interactionLinkList);

        this.isLoading = true;
        insertInteraction({ interaction: this.interaction, interactionLinkList: interactionLinkList })
            .then((result) => {
                this.interaction = result;
                this.dispatchEvent(new CustomEvent('dismiss'));
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success!',
                        variant: 'success',
                        message: 'Record {0} created successfully.',
                        messageData: [
                            {
                                url: '/' + this.interaction.Id,
                                label: this.interaction.Name
                            }
                        ]
                    })
                );
                // if (this.isMeeting) {
                //     this[NavigationMixin.Navigate]({
                //         type: 'standard__component',
                //         attributes: {
                //             componentName: 'CT_PE__Enhanced_Meeting_Note'
                //         },
                //         state: {
                //             CT_PE__recordId: this.interaction.Id
                //         }
                //     });
                // }
                // else {
                //     this[NavigationMixin.Navigate]({
                //         type: 'standard__recordPage',
                //         attributes: {
                //             recordId: this.interaction.Id,
                //             actionName: 'view'
                //         }
                //     });
                // }
            })
            //use autorecovery if relationships did not save
            .catch((error) => {
                console.error(error);
                if(error.dmlException === 'UNABLE_TO_LOCK_ROW' && useEnhancedCatching === true) {
                    storeErrorData(JSON.serialize(interactionLinkList))
                        .then(() => {
                            this.isLoading = false;
                            this.dispatchEvent(
                                new ShowToastEvent({
                                    title: 'Alert!',
                                    message: 'Your Interaction was saved successfully, however there was an error when saving your selected Relationships. Please wait while the system backs up your inputs.',
                                    variant: 'warning'
                                })
                            );
                        })
                } else {
                    this.isLoading = false;
                    console.error('error on insert:', JSON.stringify(error));
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error!',
                            variant: 'error',
                            message: reduceErrors(error).join('\n')
                        })
                    );
                }
            });
    }

    /**
     * Handles the lookup search event.
     * Calls the server to perform the search and returns the resuls to the lookup.
     * @param {event} event `search` event emmitted by the lookup
     */
    handleLookupSearch(event) {
        const lookupElement = event.target;
        // Call Apex endpoint to search for records and pass name and results to the lookup
        lookupSearch({ widgetName: this[lookupElement.name].widget.Name, ...event.detail })
            .then((results) => {
                lookupElement.setSearchResults(results);
            })
            .catch((error) => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Lookup Error',
                        variant: 'error',
                        message: 'An error occurred while searching with the lookup field.'
                    })
                );
                // eslint-disable-next-line no-console
                console.error('Lookup error', JSON.stringify(error));
                this.errors = [error];
            });
    }

    /**
     * Handles the lookup selection change
     * @param {event} event `selectionchange` event emmitted by the lookup.
     * The event contains the list of selected ids.
     */
    // eslint-disable-next-line no-unused-vars
    handleLookupSelectionChange(event) {
        const lookupElement = event.target;
        const selection = event.target.getSelection();
        // const previouslySelectedIds = this[lookupElement.name].selectedIds.map((lookup) => {
        //     return lookup.id;
        // });
        // const newlySelectedIds = selection.filter((lookup) => {
        //     return !previouslySelectedIds.includes(lookup.id);
        // });
        this[lookupElement.name].selectedIds = selection;
        if (lookupElement.name === 'contactLookup') {
            this.handleContactLookupChange();
        }
        if (lookupElement.name === 'companyLookup' || lookupElement.name === 'fundLookup') {
            // this.loadFundOpp();
        }
        this.checkForErrors(lookupElement);
    }

    handleContactLookupChange() {
        if (this.isInitializing) return;
        let selectedCompanyIds = this.companyLookup.selectedIds.map((lookup) => {
            return lookup.id;
        });
        let selectedBranchIds = this.branchLookup.selectedIds.map((lookup) => {
            return lookup.id;
        })
        let isChanged = false;
        this.contactLookup.selectedIds.forEach((lookup) => {
            let company = {
                icon: this.iconMap.Account,
                id: lookup.data.Account.Id,
                sObjectType: this.companyLookup.widget.CT_UI__AutoComplete_Search_Object__c,
                title: lookup.data.Account.Name
            };
            if (!selectedCompanyIds.includes(company.id)) {
                this.companyLookup.selectedIds.push(company);
                isChanged = true;
            }
            if(lookup.data.CT_PE__Office__r && lookup.data.CT_PE__Office__r.Id) {
                let branch = {
                    icon: this.iconMap.default,
                    id: lookup.data.CT_PE__Office__r.Id,
                    sObjectType: this.branchLookup.widget.CT_UI__AutoComplete_Search_Object__c,
                    title: lookup.data.CT_PE__Office__r.Name
                };
                if (!selectedBranchIds.includes(branch.id)) {
                    this.branchLookup.selectedIds.push(branch);
                    isChanged = true;
                }
            }
        });
        if (isChanged) {
            this.companyLookup = JSON.parse(JSON.stringify(this.companyLookup));
            this.branchLookup = JSON.parse(JSON.stringify(this.branchLookup));
        }
    }

    checkForErrors(lookupElement) {
        this[lookupElement.name].errors = [];
        const selection = lookupElement.getSelection();
        let hasErrors = false;
        // Enforcing required field
        if (selection.length === 0 && lookupElement.isRequired()) {
            this[lookupElement.name].errors.push({ message: 'Please make a selection.' });
            hasErrors = true;
        }
        this[lookupElement.name] = JSON.parse(JSON.stringify(this[lookupElement.name]));
        return !hasErrors;
    }

    connectedCallback() {
        this.isLoading = true;
        this.isInitializing = true;
        initialize()
            .then((result) => {
                this.interaction = { RecordTypeId: result.recordTypeMap[this.recordTypeName], CT_PE__Type__c: 'Meeting' };
                this.iconMap = result.iconMap;
                this.employeeLookup.widget = result.swEmployees;
                this.employeeLookup.selectedIds.push({
                    icon: this.iconMap.Contact,
                    id: result.contactList[0].Id,
                    title: result.contactList[0].Name,
                    sObjectType: this.employeeLookup.widget.CT_UI__AutoComplete_Search_Object__c
                });
                this.contactLookup.widget = result.swContacts;
                this.companyLookup.widget = result.swCompanies;
                this.fundLookup.widget = result.swFunds;
                this.oppLookup.widget = result.swOpps;
                this.branchLookup.widget = result.swBranches;

                // Deep clone lookup object to force re-render with selections
                this.employeeLookup = JSON.parse(JSON.stringify(this.employeeLookup));
                this.contactLookup = JSON.parse(JSON.stringify(this.contactLookup));
                this.companyLookup = JSON.parse(JSON.stringify(this.companyLookup));
                this.fundLookup = JSON.parse(JSON.stringify(this.fundLookup));
                this.oppLookup = JSON.parse(JSON.stringify(this.oppLookup));
                this.branchLookup = JSON.parse(JSON.stringify(this.branchLookup));
                // this.handleContactLookupChange();

                this.isInitializing = false;
                this.isLoading = false;
            })
            .catch((error) => {
                    this.isInitializing = false;
                    this.isLoading = false;
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error!',
                            variant: 'error',
                            message: reduceErrors(error).join('\n')
                        })
                    );
                }
            );
        useEnhancedCatching()
            .then((result) => {
                    this.useAutoRecovery = result;
                }
            )
            .catch((error) => {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error!',
                            variant: 'error',
                            message: reduceErrors(error).join('\n')
                        })
                    )
                }
            );
    }
}