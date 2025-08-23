import { LightningElement, api, track,wire } from 'lwc';
import createActivity from '@salesforce/apex/KCSMeetingNotesLWCController.createActivity';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord } from 'lightning/uiRecordApi';
import HOST from '@salesforce/schema/KCS_Activity__c.KCS_Originator__c';
import priAcc from '@salesforce/schema/KCS_Activity__c.KCS_Primary_Company__c';
import SubjectPREFIX from '@salesforce/schema/KCS_Activity__c.KCS_Subject_Line_Prefix__c';
import activityDate from '@salesforce/schema/KCS_Activity__c.KCS_ActivityDate__c';
import meetingType from '@salesforce/schema/KCS_Activity__c.KCS_Meeting_Type__c';
import severity from '@salesforce/schema/KCS_Activity__c.KCS_Severity__c';
import gwsId from '@salesforce/schema/KCS_Activity__c.GWS_Interaction_ID__c';
import { NavigationMixin } from 'lightning/navigation';
import SEVERITYPDT from '@salesforce/label/c.KCS_Severity_Product';
import hasKCSAdmin from '@salesforce/customPermission/KCS_Admin';
import ProfileName from '@salesforce/schema/User.Profile.Name';
import LightningConfirm from 'lightning/confirm';
import getinteractiondetails from '@salesforce/apex/KcsClientCommunicationCtrl.getinteractiondetails';
import kcsdeleteinteraction from '@salesforce/apex/KcsClientCommunicationCtrl.kcsdeleteinteraction';
import getProducts from '@salesforce/apex/KcsClientCommunicationCtrl.getProducts';
import Interaction_Refresh from '@salesforce/messageChannel/InteractionRefresh__c';
import { publish, MessageContext } from 'lightning/messageService'; // KS1-4145 Changes
import uId from '@salesforce/user/Id';

const options = { 
    year: 'numeric', 
    month: '2-digit', 
    day: '2-digit' 
};

/* KS1-4348 Changes */
export default class KcsEditInteractionMobile extends NavigationMixin(LightningElement) {
    
    @api recordId;
    @track dynamicRecordId; 
    @track childPreselectedValues ;
    emailSet = new Set();
    @track fieldsObject = {};
    myMap = {};
    accountId;
    oppId;
    contactId;
    activityId;
    @track showSpinner = false;
    @track subjectValue;
    @track primaryAccount = '';
    @track formattedDate = '';
    @track actType = '';
    @track totalSelectedValue = [];
    @track allSelectedRecordSet = [];
    totalAccSelectedValue = [];
    @track totalIntSelectedValue = [];
    @track totalExtSelectedValue = [];
    @track totalPdtSelectedValue = [];
    @track allAccSelectedRecordSet = [];
    @track allIntSelectedRecordSet = [];
    @track allExtSelectedRecordSet = [];
    @track allPdtSelectedRecordSet = [];
    @track deleteRecordSet = new Set();
    @track selectedAccIds = new Set();
    @track selectedAccountIds = new Set();  // to enable search in Related Ext Attendee and Related Pipeline
    @track selectedAccIdsFinal;
    @track selectedPrdtIds = [];
    @track allRecords;
    @track tab1Visible = true;
    objectName;
    emailID;
    @track idsList = [];
    
    @track resultApexFromChild = []; @track previousFilteredResult = [];
    @track deletedIds = [];
    @api outlookFlag = false;
    @track isProjectLotus = false;
    @track isSeverityBlank = true;
    @track projectLotus;
    @track prdtRemoved;
    @track comRemoved;
    className;
    className1;
    isInitialised = false;
    isGWSIdExist = false;
    isAccSelected = false;
    isPdtSelected = false;
    userId = uId;
    kcsinterOriginator;
    kcsinterCreatedById;
    kcsinterOwnerId;
    userdeletevalue = true; //by defalut should not delete
    interactiondelId; //interactionId for delete
    accid;
    userProfileName;
    _inputListenersInitialized = false;
    @track _initialInputValues = {}; // To store initial values of input fields

    @track kcsInteractionProducts = [];         
    @track externalAttendeesRequired = true;  
    @track isDataLoaded = false;                
    @track isRemoveProduct = false;             

    @track hasUnsavedChanges = false;
    @track showConfirmModal = false;
    // @track userName;

    get userName() {
        console.log('testing 2'+this.currentRecord.data);

        // Start Initialising other variables as well in same method 
        this.accountId =  this.currentRecord.data ? this.currentRecord.data.fields.KCS_Primary_Company__c.value : '';
        
        if(!this.isInitialised && this.currentRecord.data){  // to run below code just for once on load time
            this.isInitialised = true;
            this.actType =  this.currentRecord.data ? this.currentRecord.data.fields.KCS_Meeting_Type__c.value : '';
            this.isSeverityBlank = this.currentRecord.data ? (this.currentRecord.data.fields.KCS_Severity__c.value != null ? false:true):true;
            const dateObject =  this.currentRecord.data ? new Date(this.currentRecord.data.fields.KCS_ActivityDate__c.value) : '';     
            this.formattedDate = dateObject !='' ? dateObject.toLocaleDateString('en-US', options) : '';
            //this.isNotesBlank = this.currentRecord.data ? (this.currentRecord.data.fields.KCS_Notes__c.value != null ? false:true):true;
           // this.isDetailBlank = this.currentRecord.data ? (this.currentRecord.data.fields.KCS_Meeting_Details__c.value != null ? false:true):true;    
            this.isGWSIdExist =  this.currentRecord.data ? (this.currentRecord.data.fields.GWS_Interaction_ID__c.value != null ? true:false): false;
        }
        // End Initialising other variables as well in same method 

       return this.currentRecord.data ? this.currentRecord.data.fields.KCS_Originator__c.value : '';
    }

    @wire(getProducts) kcsProducts({ data, error }) {
        if (data) {
            this.kcsInteractionProducts = data;
            this.isDataLoaded = true;
        } else if (error) {
            this.isDataLoaded = false;
        }
    }

    @wire(getRecord, { recordId: uId, fields: [ProfileName] })
    userDetails({ error, data }) {
        if (error) {
            this.error = error;
        } else if (data) {

            if (data.fields.Profile.value != null) {
                this.userProfileName = data.fields.Profile.value.fields.Name.value;
            }
        }
    }

    @wire(getRecord, { recordId: '$recordId', fields: [HOST, SubjectPREFIX, priAcc, activityDate, meetingType, gwsId, severity] })
    currentRecord;

    @wire(MessageContext) messageContext;

    connectedCallback() {
        this.showSpinner = true;

        this.className = 'slds-col slds-size_1-of-1';
        this.className1 = 'slds-grid slds-gutters slds-wrap';

        /* if (this.outlookFlag) {
            this.className = 'slds-col slds-size_1-of-1';
            this.className1 = 'slds-grid slds-wrap';
        } else {
            this.className = 'slds-col slds-size_1-of-1 slds-medium-size_1-of-1 slds-large-size_1-of-3';
            this.className1 = 'slds-grid slds-gutters slds-wrap';
        } */

        this.accountId = this.currentRecord.data ? this.currentRecord.data.fields.KCS_Primary_Company__c.value : '';

        if (!this.isInitialised && this.currentRecord.data) {  // to run below code just for once on load time
            this.isInitialised = true;
            this.actType = this.currentRecord.data ? this.currentRecord.data.fields.KCS_Meeting_Type__c.value : '';
            this.isSeverityBlank = this.currentRecord.data ? (this.currentRecord.data.fields.KCS_Severity__c.value != null ? false : true) : true;
            const dateObject = this.currentRecord.data ? new Date(this.currentRecord.data.fields.KCS_ActivityDate__c.value) : '';
            this.formattedDate = dateObject != '' ? dateObject.toLocaleDateString('en-US', options) : '';   
            this.isGWSIdExist = this.currentRecord.data ? (this.currentRecord.data.fields.GWS_Interaction_ID__c.value != null ? true : false) : false;
        }

        this.showSpinner = false;
    }

    get hasKCSAdmin() {
        return hasKCSAdmin;
    }

    get subjectValue() {
        return this.currentRecord.data ? this.currentRecord.data.fields.KCS_Subject_Line_Prefix__c.value : '';
    }

    handleUpdateIds(event) {
        const ids = event.detail;
        // Store the received IDs in idsList
        this.idsList = [...new Set([...this.idsList, ...ids])];
    }

    get idsListForChild() {
        return this.idsList;
    }

    handleResultUpdated(event) {
        this.resultApexFromChild = event.detail;
    }

    get handleResultUpdatedApex() {
        return this.resultApexFromChild;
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
            // Call the method in the child component
            childComponent.toAddAutoPopulateValue(idFromChild);
        } else {
            console.error('Child Compoennt not find')
        }
    }

    handleActMeetingType(event) {
        this.actType = event.target.value;
        if (!this.isGWSIdExist) {
            this.subjectValue = this.primaryAccount + '-' + this.actType + '-' + this.formattedDate;
        }
    }

    handleDateChange(event) {
        // Get the selected date and time value
        if (typeof event.target.value != "undefined" && !this.isGWSIdExist) {
            const dateObject = new Date(event.target.value);
            this.formattedDate = dateObject.toLocaleDateString('en-US', options);
            this.subjectValue = this.primaryAccount + '-' + this.actType + '-' + this.formattedDate;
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

                for (let item of idsToRemove) {
                    this.deleteRecordSet.add(item);
                }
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
                let selectRec = [];
                const RemovedIdValue = event.detail.selRecords[0].recId;
                for (let i = 0; i < this.totalIntSelectedValue.length; i++) {
                    if (event.detail.selRecords[0].recId != this.totalIntSelectedValue[i].recId) {
                        selectRec.push(this.totalIntSelectedValue[i]);
                    } else {
                        this.deleteRecordSet.add(event.detail.selRecords[0].recId);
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
                let selectRec = []
                const RemovedIdValue = event.detail.selRecords[0].recId;
                for (let i = 0; i < this.totalExtSelectedValue.length; i++) {
                    if (event.detail.selRecords[0].recId != this.totalExtSelectedValue[i].recId) {
                        selectRec.push(this.totalExtSelectedValue[i]);
                    } else {
                        this.deleteRecordSet.add(event.detail.selRecords[0].recId);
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
        if (this.isRemoveProduct) {
            this.isPdtSelected = true;
        }
        if (this.totalPdtSelectedValue.length === 0) {
            this.totalPdtSelectedValue = event.detail.selRecords;
            console.log('this.totalPdtSelectedValue: ' + JSON.stringify(this.totalPdtSelectedValue));
            console.log('SEVERITYPDT: ' + SEVERITYPDT);
            for (let i = 0; i < this.totalPdtSelectedValue.length; i++) {
                if (SEVERITYPDT.includes(this.totalPdtSelectedValue[i].recName)) {
                    this.isProjectLotus = true;
                    if (event.detail.value == 'Selected') {
                        this.projectLotus = 'add';
                    }
                    break;
                } else {
                    this.isProjectLotus = false;
                }
            }
            console.log('this.isProjectLotus 1: ' + this.isProjectLotus);
        } else {
            if (event.detail.value == 'Selected') {
                this.totalPdtSelectedValue = [...this.totalPdtSelectedValue, ...event.detail.selRecords];
                this.isPdtSelected = true;
            } else if (event.detail.value == 'Removed') {
                let selectRec = []
                this.prdtRemoved = event.detail.selRecords[0].recId;
                const RemovedIdValue = event.detail.selRecords[0].recId;

                for (let i = 0; i < this.totalPdtSelectedValue.length; i++) {
                    if (event.detail.selRecords[0].recId != this.totalPdtSelectedValue[i].recId) {
                        selectRec.push(this.totalPdtSelectedValue[i]);
                    } else {
                        this.deleteRecordSet.add(event.detail.selRecords[0].recId);
                    }
                    this.isPdtSelected = false;
                }
                this.isRemoveProduct = true;
                this.totalPdtSelectedValue = [...selectRec];
            } else if (event.detail.value == 'Function') {
                this.totalPdtSelectedValue.push(...event.detail.selRecords);
            }

            if ((event.detail.value == 'Function' || event.detail.value == 'Selected') && SEVERITYPDT.includes(event.detail.selRecords[0].recName)) {
                this.isProjectLotus = true;
                console.log('this.isProjectLotus 2: ' + this.isProjectLotus);
                this.projectLotus = 'add';
            } else if (event.detail.value == 'Removed' && SEVERITYPDT.includes(event.detail.selRecords[0].recName)) {
                this.isProjectLotus = false;
                this.projectLotus = 'remove';
            }
        }

        this.allPdtSelectedRecordSet = [...this.totalPdtSelectedValue];
        this.selectedPrdtIds = [];
        this.selectedAccIds = [];

        if (this.allPdtSelectedRecordSet.length > 0) {
            this.handleProductRequired(this.allPdtSelectedRecordSet);
        } else {
            this.externalAttendeesRequired = true; // Reset to true if no products are selected
        }

        if (this.isPdtSelected) {
            this.selectedPrdtIds.push(this.allPdtSelectedRecordSet[this.allPdtSelectedRecordSet.length - 1].recId);
            for (let i = 0; i < this.allAccSelectedRecordSet.length; i++) {
                this.selectedAccIds.push(this.allAccSelectedRecordSet[i].recId);
            }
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

    // For Account
    handleAccRecords(event) {
        if (this.totalAccSelectedValue.length === 0) {
            this.totalAccSelectedValue = [...event.detail.selRecords];
            if (event.detail.selRecords.length > 0) {
                this.primaryAccount = event.detail.selRecords[0].recName;
            }
        } else {
            if (event.detail.value == 'Selected') {
                this.totalAccSelectedValue = [...this.totalAccSelectedValue, ...event.detail.selRecords];
                this.isAccSelected = true;
            } else if (event.detail.value == 'Removed') {
                let selectRec = []
                this.comRemoved = event.detail.selRecords[0].recId;
                for (let i = 0; i < this.totalAccSelectedValue.length; i++) {
                    if (event.detail.selRecords[0].recId != this.totalAccSelectedValue[i].recId) {
                        selectRec.push(this.totalAccSelectedValue[i]);
                    } else {
                        if (event.detail.selRecords[0].recId === this.totalAccSelectedValue[0].recId && this.totalAccSelectedValue.length > 1) {
                            this.primaryAccount = this.totalAccSelectedValue[1].recName;
                        }
                        if (event.detail.selRecords[0].recId === this.totalAccSelectedValue[0].recId && this.totalAccSelectedValue.length == 1) {
                            this.primaryAccount = '';
                        }
                        this.deleteRecordSet.add(event.detail.selRecords[0].recId);
                    }
                }
                this.totalAccSelectedValue = [...selectRec];

            } else if (event.detail.value == 'Function') {
                this.totalAccSelectedValue.push(...event.detail.selRecords);
            }
        }

        if (!this.isGWSIdExist) {
            this.subjectValue = this.primaryAccount + '-' + this.actType + '-' + this.formattedDate;
        }

        this.allAccSelectedRecordSet = [...this.totalAccSelectedValue];
        this.selectedAccountIds = [];
        for (let i = 0; i < this.allAccSelectedRecordSet.length; i++) {
            this.selectedAccountIds.push(this.allAccSelectedRecordSet[i].recId);
        }

        this.selectedAccIds = [];
        this.selectedPrdtIds = [];
        if (this.isAccSelected) {
            this.selectedAccIds.push(this.allAccSelectedRecordSet[this.allAccSelectedRecordSet.length - 1].recId);
            for (let i = 0; i < this.allPdtSelectedRecordSet.length; i++) {
                this.selectedPrdtIds.push(this.allPdtSelectedRecordSet[i].recId);
            }
        }
    }

    handleDataFromChild(event) {
        const childData = event.detail.childData;
        this.emailID = childData;
    }
    
    handledelete(event) {
        getinteractiondetails({
            interactionId: this.recordId
        }).then(result => {
            this.kcsinteraction = result;
            this.userdeletevalue = true;

            //You can only delete meetings where you are the created by, owner, and/or host of the interaction.
            this.kcsinterOriginator = this.kcsinteraction.KCS_Originator__c;
            this.kcsinterCreatedById = this.kcsinteraction.CreatedById;
            this.kcsinterOwnerId = this.kcsinteraction.OwnerId;
            this.interactiondelId = this.recordId;
            this.accid = this.kcsinteraction.KCS_Primary_Company__c;

            //showdeletevalidation();
            if (this.userId == this.kcsinterCreatedById) {
                this.userdeletevalue = false;
            }
            if (this.userId == this.kcsinterOwnerId) {
                this.userdeletevalue = false;
            }
            if (this.userId == this.kcsinterOriginator) {
                this.userdeletevalue = false;
            }
            //for admin user and KCS Admin permissionset
            if (this.hasKCSAdmin || this.userProfileName == "System Administrator") {
                this.userdeletevalue = false;
            }

            if (this.userdeletevalue) {
                this.showdeletevalidation();
            } else {
                this.openDeleteConfirmNew();
            }
        }).catch(error => {
            console.error(error);
        });
    }

    showdeletevalidation() {
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Error',
                variant: 'Error',
                mode: 'dismissible',
                message:
                    'You can only delete meetings where you are the created by, owner, and/or host of the interaction.'
            })
        )
    }

    async openDeleteConfirmNew() {
        await this.openDeleteConfirmModal();
    }

    async openDeleteConfirmModal() {
        const result = await LightningConfirm.open({
            message: 'Are you sure you want to delete this Interaction?',
            theme: 'error'
        });

        // Confirm modal has been closed, user clicked either 'OK' or 'Cancel'
        // If user clicked 'Cancel' promise returns false
        if (result) {
            await kcsdeleteinteraction({ interactionId: this.interactiondelId });

            this.showModal = false;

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

           /*  this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: this.accid,
                    objectApiName: 'Account',
                    actionName: 'view'
                }
            }); */
        }
    }

    handleSubmit(event) {
        var acnType = 'Save_As_Draft';
        if (event && event.target.name) {
            acnType = event.target.name;
            event.preventDefault(); 
        }

        const originatorRecordPickerElement = this.template.querySelector('lightning-record-picker');
        if (originatorRecordPickerElement) {
            this.myMap['KCS_Originator__c'] = originatorRecordPickerElement.value;
        }
        
        const inputFields = this.template.querySelectorAll('lightning-input-field');
        inputFields.forEach(field => {
            this.myMap[field.fieldName] = field.value;
        });
        
        let originatorValue = this.myMap['KCS_Originator__c'];
        if (originatorValue == undefined || originatorValue == '' || this.allAccSelectedRecordSet.length === 0 || this.allIntSelectedRecordSet.length === 0 || (this.allExtSelectedRecordSet.length === 0 && this.externalAttendeesRequired) || this.allPdtSelectedRecordSet.length === 0 || (this.isSeverityBlank && this.isProjectLotus)) {
            console.log('originatorValue: ' + originatorValue);
            console.log('allAccSelectedRecordSet: ' + JSON.stringify(this.allAccSelectedRecordSet));
            console.log('allIntSelectedRecordSet: ' + JSON.stringify(this.allIntSelectedRecordSet));
            console.log('allExtSelectedRecordSet: ' + JSON.stringify(this.allExtSelectedRecordSet));
            console.log('externalAttendeesRequired: ' + JSON.stringify(this.externalAttendeesRequired));
            console.log('allPdtSelectedRecordSet: ' + JSON.stringify(this.allPdtSelectedRecordSet));
            console.log('isSeverityBlank: ' + this.isSeverityBlank);
            console.log('isProjectLotus: ' + this.isProjectLotus);

            this.showToastMessage('Error', 'Please complete all required fields!!', 'error');
        } else {
            this.showSpinner = true;
            this.emailID = Array.from(this.emailSet);
            this.allRecords = [...this.allSelectedRecordSet, ...this.allAccSelectedRecordSet, ...this.allIntSelectedRecordSet, ...this.allExtSelectedRecordSet, ...this.allPdtSelectedRecordSet];

            // Calling apex method to craete Activity
            createActivity({
                actId: this.recordId,
                deleteIdSet: Array.from(this.deleteRecordSet),
                objList: JSON.stringify(this.allRecords),
                actDetail: JSON.stringify(this.myMap),
                emailIds: this.emailID,
                notificationList: JSON.stringify(this.childPreselectedValues),
                actionType: acnType
            }).then(result => {
                this.activityId = result;
                this.showSpinner = false;
                this.showConfirmModal = false;

                if (result != null && result.includes('REQUIRED_FIELD_MISSING')) {
                    this.showToastMessage('Error', 'Please select all required fields!!', 'error');
                } else if (result != null && result.includes('error')) {
                    this.showToastMessage('Error', 'An error has occurred, please contact system administrator.', 'error');
                } else if (result != null && !result.includes('error')) {
                    if (acnType === 'Save_As_Draft') {
                        this.showToastMessage('Success', 'Interaction Notes Saved As Draft successfully.', 'success');
                    } else if (acnType === 'Publish') {
                        this.showToastMessage('Success', 'Interaction Notes Published successfully.', 'success');
                    }

                    if (this.recordId) {   
                        publish(this.messageContext, Interaction_Refresh, {
                            recordId: this.recordId
                        });                     
                        this[NavigationMixin.Navigate]({
                            type: 'standard__recordPage',
                            attributes: {
                                recordId: this.recordId,
                                objectApiName: 'KCS_Activity__c',
                                actionName: 'view'
                            }
                        });
                    }
                }
            }).catch(error => {
                this.showSpinner = false;
                this.showToastMessage('Error', 'Interaction Notes Save As Draft / Publish failed.', 'error');
                console.error('Error calling Apex method:', error);
            });
        }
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
        this.showConfirmModal = false;
        if(this.recordId){
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: this.recordId,
                    actionName: 'view'
                }
            });
        }else{
            window.history.back();
        }
    }

    handleSaveAndClose(){
        this.handleSubmit();
    }
}