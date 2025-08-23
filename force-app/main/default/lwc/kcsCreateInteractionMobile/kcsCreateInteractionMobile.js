import { LightningElement, api, track,wire } from 'lwc';
import getObjectName from '@salesforce/apex/KCSGenericSearchController.getObjectName';
import getAttendeeType from '@salesforce/apex/KCSGenericSearchController.getAttendeeType';
import createActivity from '@salesforce/apex/KCSMeetingNotesLWCController.createActivity';
import fetchUserDetails from '@salesforce/apex/KCSMeetingNotesLWCController.identifyAndFetchUserDetails';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord } from 'lightning/uiRecordApi';
import USER_ID from '@salesforce/user/Id';
import { NavigationMixin, CurrentPageReference  } from 'lightning/navigation';
import formFactorPropertyName from "@salesforce/client/formFactor";
import SEVERITYPDT from '@salesforce/label/c.KCS_Severity_Product';
import ERROR_MESSAGE_EVENT_DATES from '@salesforce/label/c.KCS_Event_Dates_Validation_Error_Msg';
import { publish, MessageContext } from 'lightning/messageService';
import Interaction_Refresh from '@salesforce/messageChannel/InteractionRefresh__c';
import getProducts from '@salesforce/apex/KcsClientCommunicationCtrl.getProducts';
const currentDate = new Date();
const day = currentDate.getDate();
const month = currentDate.getMonth() + 1; // Month is zero-based, so add 1 
const year = currentDate.getFullYear();
const options = { 
    year: 'numeric', 
    month: '2-digit', 
    day: '2-digit' 
};
/* KS1-4348 Changes */
export default class KcsCreateInteractionMobile extends NavigationMixin(LightningElement) {
    @track recordId;
    @track openedFrom;
    @track childPreselectedValues;
    emailSet = new Set();
    @track fieldsObject = {};
    myMap = {};
    accountId;
    primaryAccId;   // to handle coverage team population from Outlook 
    oppId;
    intContactId;
    extContactId;
    activityId;
    @track showSpinner = false;
    @track formFactorFlag = false;
    @track formFactor = formFactorPropertyName;
    @api outlookFlag = false;
    @api messageMeetingDetails;
    @api subjectOutlook;
    @api aDatesStr;
    @api aDatesStrEnd;
    @api attendees;
    @track subjectValue;
    @track primaryAccount = '';
    @track formattedDate = `${month.toString().padStart(2, '0')}/${day.toString().padStart(2, '0')}/${year}`;
    @track actType = '';
    @track totalSelectedValue = [];
    @track allSelectedRecordSet = [];
    @track totalAccSelectedValue = [];
    @track totalIntSelectedValue = [];
    @track totalExtSelectedValue = [];
    @track totalPdtSelectedValue = [];
    @track allAccSelectedRecordSet = [];
    @track allIntSelectedRecordSet = [];
    @track allExtSelectedRecordSet = [];
    @track allPdtSelectedRecordSet = [];
    @track selectedRecordsFromChild1;
    @track allRecords;
    @track isProjectLotus = false;
    @track isSeverityBlank = true;
    @track projectLotus;
    objectName;
    emailID;
    recordEditForm;
    className;
    className1;
    @track idsList = [];
    @wire(getRecord, { recordId: USER_ID, fields: ['User.Name', 'User.Email'] })
    currentUser;
    @track previousFilteredResult = [];
    @track deletedIds = [];
    @track deletedIdsInt = [];
    @track selectedAccIds = [];
    @track selectedAccountIds = [];
    @track selectedPrdtIds = [];
    @track attFromOutlook;
    @track prdtRemoved;
    @track comRemoved;
    isAccSelected = true;
    isPdtSelected = true;
    userName;
    @track _initialInputValues = {}; 
    @track hasAnyUnsavedChanges = false;
    @track showConfirmModal = false;
    @track kcsInteractionProducts = [];         
    @track externalAttendeesRequired = true;    
    @track isDataLoaded = false;               
    @track hasUnsavedChanges = false;

    @track type = 'success';
    @track message;
    @track messageIsHtml = false;
    @track showToastBar = false;
    @track autoCloseTime = 5000;
    @track icon = '';

    @wire(CurrentPageReference) pagRef;

    // Get product Id's from custom metadata
    @wire(getProducts) kcsProducts({ data, error }) {
        if (data) {
            this.kcsInteractionProducts = data;
            this.isDataLoaded = true;
        } else if (error) {
            this.isDataLoaded = false;
        }
    }

    @wire(MessageContext)
    messageContext;

    connectedCallback() {
        this.showSpinner = true;
        this.recordId = this.pagRef?.state?.c__recordId;
        this.openedFrom = this.pagRef?.state?.c__openedFrom;

        this.className = 'slds-col slds-size_1-of-1';
        this.className1 = 'slds-grid slds-gutters slds-wrap';

        /* if (this.outlookFlag) {
            this.className = 'slds-col slds-size_1-of-1';
            this.className1 = 'slds-grid slds-wrap';
        } else {
            this.className = 'slds-col slds-size_1-of-1 slds-medium-size_1-of-1 slds-large-size_1-of-3';
            this.className1 = 'slds-grid slds-gutters slds-wrap';
        } */

        getObjectName({ recordId: this.recordId })
            .then(result => {
                this.showSpinner = false;
                this.objectName = result
                if (this.objectName === 'Account') {
                    this.accountId = this.recordId;
                    this.primaryAccId = this.recordId;
                } else if (this.objectName === 'Opportunity') {
                    this.oppId = this.recordId;
                } else if (this.objectName === 'Contact') {
                    getAttendeeType({ 
                        recordId: this.recordId 
                    }).then(result => {
                        if (result === 'Internal') {
                            this.intContactId = this.recordId;
                        } else if (result === 'External') {
                            this.extContactId = this.recordId;
                        }
                    })
                    .catch(error => {
                        console.log('-------error-------------' + JSON.stringify(error));
                    });
                }
                this.showSpinner = false;
            })
            .catch(error => {
                this.showSpinner = false;
                console.log('-------error-------------' + JSON.stringify(error));
            });
        this.extractFromAddressDetails();
    }

    extractFromAddressDetails() {
        let peopleObj;
        let fromEmail;
        if (this.attendees) {
            peopleObj = JSON.parse(this.attendees);
            if (peopleObj && peopleObj.from) {
                fromEmail = peopleObj.from.email;
            } else if (peopleObj && peopleObj.organizer) {
                fromEmail = peopleObj.organizer.email;
            }
        }
        fetchUserDetails({
            emailAddress: fromEmail
        }).then(result => {
            this.userName = result;
        }).catch(error => {
            console.log('-------error-------------' + JSON.stringify(error));
        });
    }

    get parsedStartDateTime() {
        if (this.aDatesStr) {
            return new Date(JSON.parse(this.aDatesStr)).toISOString();
        }
        return null;
    }

    get parsedEndDateTime() {
        if (this.aDatesStrEnd) {
            const dateObject = new Date(JSON.parse(this.aDatesStrEnd));
            this.formattedDate = dateObject.toLocaleDateString('en-US', options);
            return new Date(JSON.parse(this.aDatesStrEnd)).toISOString();
        }
        return null;
    }

    handleActMeetingType(event) {
        this.actType = event.target.value;
        this.subjectValue = this.primaryAccount + '-' + this.actType + '-' + this.formattedDate;
    }

    handleDateChange(event) {
        // Get the selected date and time value
        if (typeof event.target.value != "undefined") {
            const dateObject = new Date(event.target.value);
            this.formattedDate = dateObject.toLocaleDateString('en-US', options);
            this.subjectValue = this.primaryAccount + '-' + this.actType + '-' + this.formattedDate;
        }
    }

    handleUpdateIds(event) {
        const ids = event.detail;
        // Store the received IDs in idsList
        this.idsList = [...new Set([...this.idsList, ...ids])];
    }

    get idsListForChild() {
        return this.idsList;
    }

    handleFilteredResultUpdate(event) {
        const newFilteredResult = event.detail;
        // Compare new values with previous values to identify deleted IDs
        this.deletedIds = this.previousFilteredResult.filter(item =>
            !newFilteredResult.some(newItem => newItem.Id === item.Id)
        ).map(item => item.Id);
        // Update previousFilteredResult
        this.previousFilteredResult = newFilteredResult;
    }

    handleId(event) {
        const idFromChild = event.detail.id;
        this.accountId = event.detail.id;
        const childComponent = this.template.querySelector('c-kcs-acc-search-multi-select');
        if (childComponent) {
            childComponent.toAddAutoPopulateValue(idFromChild);
        } else {
            console.error('Child Compoennt not find')
        }
    }

    // for opportunity
    handleRecords(event) {
        if (this.totalSelectedValue.length === 0) {
            this.totalSelectedValue = event.detail.selRecords;
        } else {
            if (event.detail.value == 'Selected') {
                this.totalSelectedValue = [...this.totalSelectedValue, ...event.detail.selRecords];
            } else if (event.detail.value == 'Removed') {
                let selectRec = [];
                selectRec = [...event.detail.selRecords];
                const idsToRemove = new Set(selectRec.map(item => item.recId));
                this.totalSelectedValue = this.totalSelectedValue.filter(itemA => !idsToRemove.has(itemA.recId));
            } else if (event.detail.value == 'Function') {
                this.totalSelectedValue.push(...event.detail.selRecords);
            }
        }
        this.allSelectedRecordSet = [...this.totalSelectedValue];
    }

    // for Internal Attendees
    handleIntRecords(event) {
        if (this.totalIntSelectedValue.length === 0) {
            this.totalIntSelectedValue = event.detail.selRecords;
        } else {
            if (event.detail.value == 'Selected') {
                this.totalIntSelectedValue = [...this.totalIntSelectedValue, ...event.detail.selRecords];
            } else if (event.detail.value == 'Removed') {
                let selectRec = []
                const RemovedIdValue = event.detail.selRecords[0].recId;
                this.deletedIdsInt = RemovedIdValue;

                for (let i = 0; i < this.totalIntSelectedValue.length; i++) {
                    if (event.detail.selRecords[0].recId != this.totalIntSelectedValue[i].recId) {
                        selectRec.push(this.totalIntSelectedValue[i]);
                    }
                }
                this.totalIntSelectedValue = [...selectRec];
            } else if (event.detail.value == 'Function') {
                this.totalIntSelectedValue.push(...event.detail.selRecords);
            }
        }
        this.allIntSelectedRecordSet = [...this.totalIntSelectedValue];
    }

    //For External Attendees
    handleExtRecords(event) {
        if (this.totalExtSelectedValue.length === 0) {
            this.totalExtSelectedValue = event.detail.selRecords;
        } else {
            if (event.detail.value == 'Selected') {
                this.totalExtSelectedValue = [...this.totalExtSelectedValue, ...event.detail.selRecords];
            } else if (event.detail.value == 'Removed') {
                let selectRec = [];
                const RemovedIdValue = event.detail.selRecords[0].recId;

                for (let i = 0; i < this.totalExtSelectedValue.length; i++) {
                    if (event.detail.selRecords[0].recId != this.totalExtSelectedValue[i].recId) {
                        selectRec.push(this.totalExtSelectedValue[i]);
                    }
                }
                this.totalExtSelectedValue = [...selectRec];

            } else if (event.detail.value == 'Function') {
                this.totalExtSelectedValue.push(...event.detail.selRecords);
            }
        }
        this.allExtSelectedRecordSet = [...this.totalExtSelectedValue];
    }

    handlePdtRecords(event) {
        if (this.totalPdtSelectedValue.length === 0) {
            this.totalPdtSelectedValue = event.detail.selRecords;
        } else {
            if (event.detail.value == 'Selected') {
                this.totalPdtSelectedValue = [...this.totalPdtSelectedValue, ...event.detail.selRecords];
                this.isPdtSelected = true;
            } else if (event.detail.value == 'Removed') {
                let selectRec = [];
                this.prdtRemoved = event.detail.selRecords[0].recId;
                for (let i = 0; i < this.totalPdtSelectedValue.length; i++) {
                    if (event.detail.selRecords[0].recId != this.totalPdtSelectedValue[i].recId) {
                        selectRec.push(this.totalPdtSelectedValue[i]);
                    }
                }
                this.totalPdtSelectedValue = [...selectRec];
            } else if (event.detail.value == 'Function') {
                this.totalPdtSelectedValue.push(...event.detail.selRecords);
            }
        }

        if ((event.detail.value == 'Function' || event.detail.value == 'Selected') && SEVERITYPDT.includes(event.detail.selRecords[0].recName)) {
            this.isProjectLotus = true;
            this.projectLotus = 'add';
        } else if (event.detail.value == 'Removed' && SEVERITYPDT.includes(event.detail.selRecords[0].recName)) {
            this.isProjectLotus = false;
            this.projectLotus = 'remove';
        } else {
            this.projectLotus = '';
        }

        this.allPdtSelectedRecordSet = [...this.totalPdtSelectedValue];
        this.selectedPrdtIds = [];
        this.selectedAccIds = [];

        if (this.allPdtSelectedRecordSet.length > 0) {
            this.handleProductRequired(this.allPdtSelectedRecordSet);
        } else {
            this.externalAttendeesRequired = true; // Reset to true if no products are selected
        }

        if (this.isPdtSelected && this.allPdtSelectedRecordSet.length > 0) {
            this.selectedPrdtIds.push(this.allPdtSelectedRecordSet[this.allPdtSelectedRecordSet.length - 1].recId);
            for (let i = 0; i < this.allAccSelectedRecordSet.length; i++) {
                this.selectedAccIds.push(this.allAccSelectedRecordSet[i].recId);
            }
        } else {
            this.selectedAccIds = [];
            this.selectedPrdtIds = [];
        }
    }

    handleProductRequired(pdtSelectedRecordSet) {
        const productIds = [...new Set(pdtSelectedRecordSet.map(item => item.recId))];
        const metadataProductIds = this.kcsInteractionProducts;
        const customMetadataProductIds = productIds.every(id => metadataProductIds.includes(id));

        this.externalAttendeesRequired = !customMetadataProductIds;
    }

    handleInitialProduct(event) {
        const initialProducts = event.detail.initialProducts;
        this.handleProductRequired(initialProducts);
    }
    
    handleAccRecords(event) {
        if (this.totalAccSelectedValue.length === 0) {
            this.totalAccSelectedValue = event.detail.selRecords;
            this.primaryAccount = event.detail.selRecords[0].recName;
            this.primaryAccId = event.detail.selRecords[0].recId;
        } else {
            if (event.detail.value == 'Selected') {
                this.totalAccSelectedValue = [...this.totalAccSelectedValue, ...event.detail.selRecords];
                this.isAccSelected = true;
            } else if (event.detail.value == 'Removed') {
                let selectRec = []
                this.comRemoved = event.detail.selRecords[0].recId;
                const RemovedIdValue = event.detail.selRecords[0].recId;

                for (let i = 0; i < this.totalAccSelectedValue.length; i++) {
                    if (event.detail.selRecords[0].recId != this.totalAccSelectedValue[i].recId) {
                        selectRec.push(this.totalAccSelectedValue[i]);
                    } else if (event.detail.selRecords[0].recId === this.totalAccSelectedValue[0].recId && this.totalAccSelectedValue.length > 1) {
                        this.primaryAccount = this.totalAccSelectedValue[1].recName;
                        this.primaryAccId = this.totalAccSelectedValue[1].recId;
                    } else if (event.detail.selRecords[0].recId === this.totalAccSelectedValue[0].recId && this.totalAccSelectedValue.length == 1) {
                        this.primaryAccount = '';
                        this.primaryAccId = '';
                    }
                }
                this.totalAccSelectedValue = [...selectRec];
            } else if (event.detail.value == 'Function') {
                this.totalAccSelectedValue.push(...event.detail.selRecords);
            }

        }
        this.subjectValue = this.primaryAccount + '-' + this.actType + '-' + this.formattedDate;
        this.allAccSelectedRecordSet = [...this.totalAccSelectedValue];
        this.selectedAccountIds = [];
        for (let i = 0; i < this.allAccSelectedRecordSet.length; i++) {
            this.selectedAccountIds.push(this.allAccSelectedRecordSet[i].recId);
        }

        this.selectedAccIds = [];
        this.selectedPrdtIds = [];
        if (this.isAccSelected && this.allAccSelectedRecordSet.length > 0) {
            this.selectedAccIds.push(this.allAccSelectedRecordSet[this.allAccSelectedRecordSet.length - 1].recId);
            for (let i = 0; i < this.allPdtSelectedRecordSet.length; i++) {
                this.selectedPrdtIds.push(this.allPdtSelectedRecordSet[i].recId);
            }
        } else {
            this.selectedAccIds = [];
            this.selectedPrdtIds = [];
        }
    }

    handleDataFromChild(event) {
        const childData = event.detail.childData;
        this.emailID = childData;
    }

    handleSubmit(event) {
        var acnType = 'Save_As_Draft'; // Default action type
        if (event && event.target.name) {
            acnType = event.target.name;
            event.preventDefault(); // Prevent default submit
        }

        // KCS_Originator__c

        const originatorRecordPickerElement = this.template.querySelector('lightning-record-picker');
        if (originatorRecordPickerElement) {
            this.myMap['KCS_Originator__c'] = originatorRecordPickerElement.value;
        }

        const inputFields = this.template.querySelectorAll('lightning-input-field');
        inputFields.forEach(field => {
            this.myMap[field.fieldName] = field.value;
        });

        let day1 = new Date(this.myMap['KCS_ActivityDate__c']);
        let numberOfDays;
        if (this.myMap['KCS_End_Date_Time__c']) {
            let day2 = new Date(this.myMap['KCS_End_Date_Time__c']);
            numberOfDays = Math.floor((day2.getTime() - day1.getTime()) / (24 * 60 * 60 * 1000));
        }
        
        let originatorValue = this.myMap['KCS_Originator__c'];

        if (originatorValue == undefined || originatorValue == '' || this.allAccSelectedRecordSet.length === 0 || this.allIntSelectedRecordSet.length === 0 || (this.allExtSelectedRecordSet.length === 0 && this.externalAttendeesRequired) || this.allPdtSelectedRecordSet.length === 0 || (this.isSeverityBlank && this.isProjectLotus)) {
            // this.showCustomToast('error','Please select all required fields!!','utility:error',10000);
            this.showToastMessage('Error','Please select all required fields!!.','error');
        } else if (numberOfDays && numberOfDays > 14) {
            // this.showCustomToast('error',ERROR_MESSAGE_EVENT_DATES,'utility:error',10000);
            this.showToastMessage('Error','ERROR_MESSAGE_EVENT_DATES','error');
        } else {
            this.showConfirmModal = false;
            this.showSpinner = true;
            this.emailID = Array.from(this.emailSet);
            this.allRecords = [...this.allSelectedRecordSet, ...this.allAccSelectedRecordSet, ...this.allIntSelectedRecordSet, ...this.allExtSelectedRecordSet, ...this.allPdtSelectedRecordSet];

            // Calling apex method to craete Activity
            createActivity({
                objList: JSON.stringify(this.allRecords),
                actDetail: JSON.stringify(this.myMap),
                emailIds: this.emailID,
                notificationList: JSON.stringify(this.childPreselectedValues),
                actionType: acnType
            }).then(result => {
                this.activityId = result;
                this.showSpinner = false;
                console.log('result###' + result);
                if (result != null && result.includes('REQUIRED_FIELD_MISSING')) {
                    // this.showCustomToast('error', 'Please select all required fields!!.', 'utility:error', 10000);
                    this.showToastMessage('Error','Please select all required fields!!.','error');
                } else if (result != null && result.includes('error')) {
                    this.showToastMessage('Error','An error has occurred, please contact system administrator.','error');
                    // this.showCustomToast('error', 'An error has occurred, please contact system administrator.','utility:error',10000);
                } else if (result != null && !result.includes('error')) {
                    if (acnType === 'Save_As_Draft') {
                        this.showToastMessage('Success','Interaction Notes Saved As Draft successfully.','success');
                        // this.showCustomToast('success', 'Interaction Notes Saved As Draft successfully.','utility:success',10000);
                    } else if (acnType === 'Publish') {
                        this.showToastMessage('Success','Interaction Notes Published successfully.','success');
                        // this.showCustomToast('success', 'Interaction Notes Published successfully.','utility:success',10000);
                    }

                    if (result) {                        
                        this[NavigationMixin.Navigate]({
                            type: 'standard__recordPage',
                            attributes: {
                                recordId: result,
                                objectApiName: 'KCS_Activity__c',
                                actionName: 'view'
                            }
                        });
                    }
                }
            }).catch(error => {
                this.showSpinner = false;
                this.showToastMessage('Error','Interaction Notes Save As Draft / Publish failed.','error');
                // this.showCustomToast('error', 'Interaction Notes Save As Draft / Publish failed.','utility:error',10000);
            });
        }
    }

    get isDetailBlankgetter() {
        return (this.messageMeetingDetails.length < 1);
    }

    showToastMessage(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(event);
    }

    handleSeverity(event) {
        if (event.target.value != '') {
            this.isSeverityBlank = false;
        } else {
            this.isSeverityBlank = true;
        }
    }

    renderedCallback() {
        // Store initial values of all input fields on first render
        if (!this._initialInputValues) {
            this._initialInputValues = {};
            const inputFields = this.template.querySelectorAll('lightning-input-field');
            inputFields.forEach(field => {
                this._initialInputValues[field.fieldName] = field.value;
            });
        }
        // Add change listeners to input fields only once
        if (!this._inputListenersInitialized) {
            const inputFields = this.template.querySelectorAll('lightning-input-field');
            inputFields.forEach(field => {
                if (!field._changeListenerAdded) {
                    field.addEventListener('change', () => {
                        this.changesIdentified();
                    });
                    field._changeListenerAdded = true;
                }
            });
            this._inputListenersInitialized = true;
        }
    }

    changesIdentified() {
        this.hasUnsavedChanges = true;
    }

    // showCustomToast(type, message, icon, time) {
    //     this.type = type;
    //     this.message = message;
    //     this.icon = icon;
    //     this.autoCloseTime = time;
    //     this.showToastBar = true;
    //     setTimeout(() => {
    //         this.closeModel();
    //     }, this.autoCloseTime);
    // }

    // closeModel() {
    //     this.showToastBar = false;
    //     this.type = '';
    //     this.message = '';
    // }

    handleClose(event){
        if(this.hasUnsavedChanges){
            this.showConfirmModal = true;
        }else{
            this.handleCloseWithoutSaving();
        }
    }

    handleGoBack(event){
        this.showConfirmModal = false;
    }

    handleCloseWithoutSaving(event){
        sessionStorage.clear();
        this.showConfirmModal = false;
        // if(this.openedFrom == 'ActivityListView'){
            this[NavigationMixin.Navigate]({
                type: 'standard__objectPage',
                attributes: {
                    objectApiName: 'KCS_Activity__c',
                    actionName: 'list'
                },
                state: {
                    filterName: 'Recent'
                }
            });
        /* }else if(this.recordId){
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: this.recordId,
                    actionName: 'view'
                }
            });
        }else{
            window.history.back();
        } */
    }

    handleSaveAndClose(){
        this.handleSubmit();
    }

    // get getIconName() {
    //     if(this.icon)
    //     {
    //         return this.icon;
    //     }
    //     return 'utility:' + this.type;
    // }
 
    // get innerClass() {
    //     return 'slds-icon_container slds-icon-utility-' + this.type + ' slds-m-right_small slds-no-flex slds-align-top';
    // }
 
    // get outerClass() {
    //     return 'slds-notify slds-notify_toast slds-theme_' + this.type;
    // }
}