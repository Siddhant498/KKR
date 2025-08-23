/********************************************************************************
 * @author          : Duy Tran (duy.tran@investorflow.com)
 * @createdDate     : 05-09-2022
 * @lastModified     : 03-30-2023 (duy.tran@investorflow.com)
 * @description     : controller for the Aura component attributesManager
 ********************************************************************************/
import {LightningElement, api, track, wire} from 'lwc';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
import getAttributes_Contact from '@salesforce/apex/AttributesManager_Ctrl.getAttributes_Contact';
import getAttributeGroups from '@salesforce/apex/AttributesManager_Ctrl.getAttributeGroups';
import getAttributeApproval from '@salesforce/apex/KcsApprovalProcessController.approvalProc';
import saveContactAttributes from '@salesforce/apex/AttributesManager_Ctrl.saveContactAttributes';
import saveNewUserDefinedAttribute from '@salesforce/apex/AttributesManager_Ctrl.saveNewUserDefinedAttribute';
import updateUserDefinedAttribute from '@salesforce/apex/AttributesManager_Ctrl.updateUserDefinedAttribute';
import ppmAttributeGroups from '@salesforce/apex/KcsBulkTagUnTagAttributesCtrl.getPPMAttributes';
import isPpmAttribute from '@salesforce/apex/KcsBulkTagUnTagAttributesCtrl.isPpmAttribute';
import validateCountry from '@salesforce/label/c.KCS_Valid_Country';
import {getPicklistValues} from 'lightning/uiObjectInfoApi';
import {getFieldValue, updateRecord} from 'lightning/uiRecordApi';
import CONTACT_OBJECT from '@salesforce/schema/Contact';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import COUNTRY_FIELD from '@salesforce/schema/Contact.Country__c';
import ACCOUNT_RECORDTYPE_NAME from '@salesforce/schema/Contact.Account.RecordType.Name';
import hasPermission from '@salesforce/customPermission/KCS_CanDeactivateOverride';
import { getRecord } from 'lightning/uiRecordApi';
import Id from '@salesforce/user/Id';
import RoleName from '@salesforce/schema/User.UserRole.Name';
const USER_DEFINED_LABEL = 'User Defined Campaign';

export default class AttributesManager extends LightningElement {
    @api recordId; //contactId
    @api contactRecord;
    @api recordTypeId;
    @track attributesTree; //
    @track checkoutList;
    @track overrideList;
    @track showSpinner;
    @track currentSelectionDetailJSON;
    @track showPopup = false;
    @track recordsAttrTypeOverride = [];
    @track booleanFlag = false; 
    @track contactRecord = {};
    @track selectedCountry ='';
    @track countryOptions = [];
    @track recordInput = {};
    @track cannotDeactivate = !hasPermission;
    @track userId = Id;
    @track userRoleName;
    @track hideCountryFields = false;
    @track hideEmailField = false;
    @track accountRecordTypeName;               //KS1-3924
    @track ppmAttributesTypes = [];             //KS1-3924
    @track hasSelectedAttribute = false;        //KS1-3924
    disableRPI = true;                          //KS1-4343
    showAnnualMeetingAttributes = false;        //KS1-4343
    @track annualMeetingAttributeTypes = [];    //KS1-4343
    @track selectedRecords = [];                //KS1-4343
    changeSet;
    attributesContent;
    contactRecord;
    previousItem;
    isReady;
    originalCountry = '';
    countryValidationMessage = validateCountry;

    get disableSaveButton() {
        return !this.checkoutList || this.checkoutList.length <= 0;
    }

    get disableUserDefinedSave() {

    }

    get noFilterResultLabel() {
        return this._filterResultFound === false ? 'No matches found...' : null;
    }

    get showConfirmationModal() {
        return this._showConfirmation;
    }

    get showLockConfirmationModal() {
        return this._showLockConfirmation;
    }

    get showUserDefinedModal() {
        return this._showUDCModal;
    }

    get overrideEnabled() {
        return this._hasOverrideAccess;
    }
    
    connectedCallback() {
        this.showSpinner = true;
        this.initialize();
    }
    // wire to get user info    
    @wire(getRecord, { recordId: Id, fields: [RoleName] })
    userDetails({ error, data }) {
        if (error) {
            this.error = error;
            console.log('Error while getting user info inside Wire: ', this.error);
        } else if (data) {
            if (data.fields.UserRole.value != null) {
                this.userRoleName = data.fields.UserRole.value.fields.Name.value;
                console.log('User Role: ', this.userRoleName);
                if(this.userRoleName.includes('Investment Team') || this.userRoleName.includes('Office of the CEO')){
                    this.hideCountryFields = true;
                    this.hideEmailField = true;
                }
            }
        }
    }
    // KS1-609
    //Featching the picklist values.
    @wire(getObjectInfo, {objectApiName: CONTACT_OBJECT})
    objectInfo;

    //KS1-3924 To get Account Record type Name
    @wire(getRecord,{recordId:'$recordId', fields:[ACCOUNT_RECORDTYPE_NAME]})
    contactInfo({data, error}){
        if(data){
            this.accountRecordTypeName = getFieldValue(data, ACCOUNT_RECORDTYPE_NAME);
        }else if(error){
            this.accountRecordTypeName = undefined;
        }
    }

    //KS1-3924 to get all PPM attributes
    @wire(ppmAttributeGroups)
    ppmAttributes({data}){
        if(data){
            this.ppmAttributesTypes = data;
        }
    }

    @wire(getPicklistValues,
        {recordTypeId: '$objectInfo.data.defaultRecordTypeId', fieldApiName : COUNTRY_FIELD})
        wiredCountryValues({data, error}){
            if(data){
                this.countryOptions = data.values.map(item => ({ label: item.label, value: item.value}));
            }
            else if(error){
                console.error('Error', error);
            }
        }
    

    /*******************************************************************
     * INITIALIZE
     *******************************************************************/
    initialize() {
        this.isReady = false;
        this.changeSet = {};
        this.attributesTree = null;
        this.checkoutTableColumns = [
            {label : 'Attribute Name', fieldName : 'title', type : 'text'},
            {label : 'Is Active', fieldName : 'selected', type : 'boolean', editable : false, fixedWidth : 100}
        ];

        getAttributes_Contact({
            params : {
                recordId : this.recordId
            }
        }).then(data1=> {
            getAttributeGroups({
                params : {
                    recordIdsJSON : data1.attrGroupIdsJSON
                }
            }).then(data2=>{
                this.initializeAttributesTree(data1, data2);
                this._hasOverrideAccess = !!data2.hasOverrideAccess;
                if (this.overrideEnabled) {
                    this.checkoutTableColumns.push({label : 'Override', fieldName : 'overrideValue', type : 'boolean', fixedWidth : 100});
                }
                /*if(this.firstRun) {
                    this.findFirstAvailableGroup(this.attributesTree, []);
                }*/
                if (!!this.currentSelectionDetailJSON) {
                    this.handleItemInteraction({
                        detail : JSON.parse(this.currentSelectionDetailJSON),
                        stopPropagation : ()=>{}
                    });
                }
                this.isReady = true;
                this.showSpinner = false;
            }).catch(error=>{
                console.log(error);
                if (error.body) {
                    this.fireCallbackErrorToast(error.body, 'Error occurred while retrieving Attribute Groups!');
                }
                this.showSpinner = false;
            });
        }).catch(error=>{
            console.log(error);
            if (error.body) {
                this.fireCallbackErrorToast(error.body, 'Error occurred while retrieving Attributes!');
            }
            this.showSpinner = false;
        });
    }

    /*
    * @description : On Init. Populates groupings for menu (attrGroupMap), and individual selections
    * by Contact Attribute Type__c (parent, displayed) and Contact Attributes (children, not displayed in component).
    * Making changes to a Type in the UI makes changes to the children (attributes), but the activation/inactivations are
    * reflected in the UI as the parent (Type).
    */
    initializeAttributesTree(data1, data2) {
       
        const attrGroupMap = JSON.parse(data2.attrGroupMapJSON);
        const attrList = JSON.parse(data1.attrListJSON); //Contact_Attribute__Type__c (Parent)
        //this.recordsAttrTypeOverride = attrList;
        //let clearEnableList = false;
        let investorAttrMap = {}; //Contact_Attribute_Type__c - Usage__c == 'Fund - Investor'
        let prospectAttrMap = {}; //Contact_Attribute_Type__c - Usage__c == 'Fund - Prospect'
        let existingConAttrMap = {}; //Contact attribute map (Child)
        let existingActiveConAttrMap = {};// to store active contact attribute map
        let fundContactAttrTypesMap = {};
        let conAttrTypeMap = {};
        let fundProspectContactAttrTypes = {}; 
        //this.typeToAttrMap = {};
        if (data1.contactJSON) {
            this.contactRecord = JSON.parse(data1.contactJSON);
            investorAttrMap = JSON.parse(data1.fundInvestorAttributesJSON);
            prospectAttrMap = JSON.parse(data1.fundProspectAttributesJSON);
            existingConAttrMap = JSON.parse(data1.existingConAttrMapJSON); //Key is Attribute's Id, Value is Contact Attribute record
            existingActiveConAttrMap = JSON.parse(data1.existingActiveConAttrMapJSON);
            fundContactAttrTypesMap = JSON.parse(data1.fundContactAttrTypesJSON); //ks1-604
            conAttrTypeMap = JSON.parse(data1.conAttrTypeMap);
            fundProspectContactAttrTypes = JSON.parse(data1.fundProspectContactAttrTypesJSon);
        }

        const tempMap = {};
        for (const [key,record] of Object.entries(attrGroupMap)) {
            tempMap[key] = this.newAttrGroup(record);
        }
        //let typeToAttrMap = new Map();

        //contact attribute type loop
        attrList.forEach(record=>{
            const attrItem = this.newAttrItem(record);
            /*if (record.Usage__c === 'Fund - Investor' || record.Usage__c === 'Fund - Prospect'){
                attrItem.disabled = !(investorAttrMap[record.Id] || prospectAttrMap[record.Id]);// when attr usage= Fund investor or fund prospect and not present in any map then it will be disabled.
            }else if(record.Name.endsWith('Invitee') && !fundContactAttrTypesMap[record.Id] && conAttrTypeMap[record.Id]){// Ks1-604
                 attrItem.disabled = true; 
                 this.recordsAttrTypeOverride.push(record);
                 console.log('Grayed Out Attr: ', record.Name);
                 
            } 
            else {
                attrItem.disabled = false;
                console.log('Not Grayed Out: ', record.Name);
            }*/
            if(record.Usage__c === 'Fund - Investor' && !fundContactAttrTypesMap[record.Id] && conAttrTypeMap[record.Id]){
                attrItem.disabled = true;
                console.log(' @@@@ record ::::: '+record);
                this.recordsAttrTypeOverride.push(record);
                
            }else if(fundProspectContactAttrTypes[record.Id] && conAttrTypeMap[record.Id]){
                attrItem.disabled = true;
                
            }
            else{
                attrItem.disabled = false;
            }
            attrItem.override = attrItem.disabled;

            /*disable subscriptions if unsubscription is active
            if(
                attrItem.title.includes("SUBSCRIBE") &&
                record.Unsubscribed_Contact_Attribute_Type__c !== undefined &&
                (existingConAttrMap[record.Id] !== undefined || false && !existingConAttrMap[record.Id].Active__c)
            ) {
                attrItem.disabled = true;
            }

             */

            //contact attribute loop
            if (existingConAttrMap[record.Id]) {
                const conAttr = existingConAttrMap[record.Id];
                /*re-enable greyed out items
                this.enableList.forEach(recordId=>{
                    if(attrItem.recordId === recordId) {
                        console.log('148, enabled');
                        attrItem.disabled = false;
                        clearEnableList = true;
                    }
                });

                 */

                attrItem.contactAttrId = conAttr.Id;
                attrItem.oldValue = attrItem.selected = conAttr.Active__c;
               
                /*if (conAttr.Override__c || conAttr.Active__c ) {
                    
                    const indexToRemove = this.recordsAttrTypeOverride.findIndex(item => item.Id === record.Id);
                    //console.log('Index to remove', indexToRemove);
                    //console.log('contact attri name', record.Name);
                    if (indexToRemove !== -1) {
                        this.recordsAttrTypeOverride.splice(indexToRemove, 1);
                    }
                    attrItem.override = true;
                    attrItem.disabled = false;
                }*/
            }
            if(existingActiveConAttrMap[record.Id]){
                const conAttr = existingActiveConAttrMap[record.Id];
                if (conAttr.Active__c ) {
                    console.log(' !!!! conAttr :::: '+JSON.stringify(conAttr));
                    const indexToRemove = this.recordsAttrTypeOverride.findIndex(item => item.Id === record.Id);
                    //console.log('Index to remove', indexToRemove);
                    //console.log('contact attri name', record.Name);
                    if (indexToRemove !== -1) {
                        this.recordsAttrTypeOverride.splice(indexToRemove, 1);
                    }
                    attrItem.override = true;
                    attrItem.disabled = false;
                }
            }

            // START : KS1-4343 Changes
            if (record.Attribute_Group__r.Parent__c && record.Attribute_Group__r.Parent__r.Name === 'KKR Annual Meeting Prospects') {
                this.annualMeetingAttributeTypes.push(record);
                attrItem.disabled = true;
            }
            // END : KS1-4343 Changes

            if(existingActiveConAttrMap[record.Id]){
                const conAttr = existingActiveConAttrMap[record.Id];
                if (conAttr.Active__c ) {
                    console.log(' !!!! conAttr :::: '+JSON.stringify(conAttr));
                    const indexToRemove = this.annualMeetingAttributeTypes.findIndex(item => item.Id === record.Id);
                    //console.log('Index to remove', indexToRemove);
                    //console.log('contact attri name', record.Name);
                    if (indexToRemove !== -1) {
                        this.annualMeetingAttributeTypes.splice(indexToRemove, 1);
                    }
                    attrItem.override = true;
                    // attrItem.disabled = false;
                }
            }

            if (record.Attribute_Group__c) {
                if (tempMap[record.Attribute_Group__c].title === USER_DEFINED_LABEL) {
                    attrItem.disabled = !record.Active__c;
                    attrItem.override = false;
                    attrItem.isUserDefined = true;
                }
                tempMap[record.Attribute_Group__c].attrItems.push(attrItem);
                tempMap[record.Attribute_Group__c].hasItems = true;
            }
        });
        console.log(' !!! recordsAttrTypeOverride ::::: '+JSON.stringify(this.recordsAttrTypeOverride));
        this.attributesTree = [];
        JSON.parse(data2.orderedGroupsJSON).forEach(agId=>{
            const record = attrGroupMap[agId];
            if (record.Parent__c) {
                tempMap[record.Parent__c].children.push(tempMap[agId]);
                tempMap[record.Parent__c].hasChildren = true;
            } else {
                this.attributesTree.push(tempMap[agId]);
            }
            if (record.Name === USER_DEFINED_LABEL) {
                tempMap[agId].userDefined = true;
            }
        });
    }

    /*findFirstAvailableGroup(attrGroups, indexTrail) {
        return attrGroups.some((ag, gIndex)=>{
            console.log(gIndex, indexTrail);
            if (ag.hasChildren) {
                return this.findFirstAvailableGroup(ag.children, [gIndex, ...indexTrail]);
            } else if (ag.hasItems) {
                console.log(indexTrail, gIndex);
                const fakeEvent = {
                    stopPropagation : function() {},
                    detail : {
                        indexTrail : indexTrail,
                        targetIndex : gIndex,
                        typeOfAction : 'selected'
                    }
                };
                this.handleItemInteraction(fakeEvent);
                return true;
            }
        });
    }*/

    /*
    * called by initializeAttributesTree to create a JS object of Attribute Groups from JSON received via APEX
    */
    newAttrGroup(record) {
        //Attribute Group
        return {
            recordId : record.Id,
            title : record.Name,
            description : record.Description__c,
            iconName : record.Icon__c,
            leftLabel : record.Name,
            searchLabel : '',
            rightLabel : '',
            children : [], //Attribute Group
            attrItems : [], //Contact Attribute Type
            hasChildren : false,
            hasItems : false,
            expanded : true,
            selected : false,
            show : true,
            parentAttrGroupName : record.Parent__c ? record.Parent__r.Name : '' // KS1-4343 changes
        };
    }

    /*
    * called by initializeAttributesTree to create a JS object of Attribute Groups from JSON received via APEX
    */
    newAttrItem(record) {
        //Contact Attribute Type
        return {
            recordId : record.Id,
            title : record.Name,
            description : record.Description__c,
            leftLabel : record.Name,
            attributeId : record.Attribute_Id__c,
            searchLabel : '',
            rightLabel : '',
            selected : false,
            oldValue : false,
            disabled : true,
            show : true,
            unsubscribedContactAttr : record.Unsubscribed_Contact_Attribute_Type__c,
            parentAttrGroupName : record.Attribute_Group__c && record.Attribute_Group__r.Parent__r ? record.Attribute_Group__r.Parent__r.Name : '' // KS1-4343 changes
        };
    }

    /********************************************************************
     * FILTER FEATURE
     * ******************************************************************/
    _filterTimeout;
    _filterResultFound;
    handlerFilterAttributes(event) {
        if (this._filterTimeout) {
            clearTimeout(this._filterTimeout);
        }
        this._filterTimeout = setTimeout(()=>{
            this.attributesContent = [];
            const searchKey = event.detail.value;
            if (searchKey) {
                this._filterResultFound = this.filterAttributes(searchKey.toLowerCase(), this.attributesTree, false);
            } else {
                this.resetAttributesTree(this.attributesTree);
                this._filterResultFound = null;
            }
        },500);
    }

    filterAttributes(searchKey, attrGroups, found) {
        let matched = false;
        attrGroups.forEach(ag=>{
            ag.show = found;
            ag.selected = false;
            let groupMatched = this.matchSearchItem(searchKey, ag);
            if (ag.hasItems) {
                ag.attrItems.forEach(attr=>{
                    if (this.matchSearchItem(searchKey, attr)) {
                        ag.show = true;
                        attr.show = true;
                    } else {
                        attr.show = groupMatched;
                    }
                });
                if (ag.show) {
                    this.attributesContent.push(ag);
                }
            }
            if (ag.hasChildren) {
                if (this.filterAttributes(searchKey, ag.children, ag.show)) {
                    ag.show = true;
                }
                ag.expanded = ag.show;
            }
            matched = matched || ag.show;
        });
        return matched;
    }

    matchSearchItem(searchKey, item) {
        let matched = false;
        const index = item.title.toLowerCase().indexOf(searchKey);
        if (index >= 0) {
            item.show = true;
            item.leftLabel = index > 0 ? item.title.substring(0, index) : '';
            item.searchLabel = item.title.substring(index, index + searchKey.length);
            item.rightLabel = item.title.substring(index + searchKey.length, item.title.length);
            matched = true;
        } else {
            item.leftLabel = item.title;
            item.searchLabel = '';
            item.rightLabel = '';
        }
        return matched;
    }

    resetAttributesTree(attrGroups) {
        attrGroups.forEach(ag=>{
            ag.show = true;
            ag.expanded = true;
            ag.selected = false;
            ag.leftLabel = ag.title;
            ag.searchLabel = '';
            ag.rightLabel = '';
            if (ag.hasItems) {
                ag.attrItems.forEach(attr=>{
                    attr.leftLabel = attr.title;
                    attr.searchLabel = '';
                    attr.rightLabel = '';
                    attr.show = true;
                });
            }
            if (ag.hasChildren) {
                this.resetAttributesTree(ag.children);
            }
        });
    }

    /********************************************************************
     * OVERRIDE FEATURE
     *********************************************************************/
    _hasOverrideAccess;
    unlockAttributeItem(event) {
        const groupIndex = event.target.name;
        const itemIndex = event.target.value;
        this.setOverrideValue(this.attributesContent[groupIndex].attrItems[itemIndex], true);
    }

    lockAttributeItem(event) {
        const groupIndex = event.target.name;
        const itemIndex = event.target.value;
        this.setOverrideValue(this.attributesContent[groupIndex].attrItems[itemIndex], false);
    }

    setOverrideValue(attr, val) {
        attr.overrideValue = val;
        attr.disabled = !val;
        if (attr.oldOverrideValue === undefined) {
            attr.oldOverrideValue = !val;
        }
    }

    _showLockConfirmation;
    _lockGroupIndex;
    _lockItemIndex;
    openLockConfirmationModal(event) {
        this._lockGroupIndex = event.target.name;
        this._lockItemIndex = event.target.value;
        this._showLockConfirmation = true;
    }

    closeLockConfirmationModal(event) {
        this._showLockConfirmation = false;
    }
    lockUserDefinedAttribute(event) {
        const groupIndex = this._lockGroupIndex;
        const itemIndex = this._lockItemIndex;
        const attr = this.attributesContent[groupIndex].attrItems[itemIndex];
        this.showSpinner = true;
        updateUserDefinedAttribute({
            recordId : attr.recordId,
            isActive : false
        }).then(data=>{
            attr.disabled = true;
            const infoToast = new ShowToastEvent({
                title: attr.title + ' is now inactive!'
            });
            this.dispatchEvent(infoToast);
            this.attributesContent[groupIndex].attrItems.splice(itemIndex, 1);
            this.showSpinner = false;
        }).catch(error=>{
            console.log(error);
            if (error.body) {x
                this.fireCallbackErrorToast(error.body, 'Error occurred while saving Contact Attributes!');
            }
            this.showSpinner = false;
        });
        this._showLockConfirmation = false;
        this._lockGroupIndex = undefined;
        this._lockItemIndex = undefined;
    }

    /********************************************************************
     * USER DEFINED CREATION
     ********************************************************************/
    @track udAttrName;
    @track udAttrDescription;
    _showUDCModal;
    openUserDefinedCreationModal(event) {
        this._showUDCModal = true;
    }

    closeUserDefinedCreationModal(event) {
        this._showUDCModal = false;
    }

    saveNewUserDefinedAttribute(event) {
        const attrName = this.template.querySelector('lightning-input.ud-attr-name');
        const attrDescription = this.template.querySelector('lightning-textarea.ud-attr-description');
        if (attrName && attrDescription) {
            attrName.checkValidity();
            attrDescription.checkValidity();
            if (attrName.reportValidity() && attrDescription.reportValidity()) {
                this.showSpinner = true;
                const attrGroup = this.attributesTree[this.attributesTree.length - 1];

                saveNewUserDefinedAttribute({
                    params : {
                        attrName : attrName.value,
                        attrDescription : attrDescription.value,
                        attrGroupId : attrGroup.recordId
                    }
                }).then(data=>{
                    const newItem = this.newAttrItem(JSON.parse(data.recordJSON));
                    newItem.disabled = false;
                    newItem.override = false;
                    attrGroup.attrItems.push(newItem);
                    const fakeEvent = {
                        stopPropagation : ()=>{},
                        detail : {
                            indexTrail : [],
                            targetIndex : this.attributesTree.length - 1,
                            typeOfAction : 'selected'
                        }
                    };
                    this.handleItemInteraction(fakeEvent);
                    const successToast = new ShowToastEvent({
                        title: 'Success!',
                        message: 'Successfully created new User Defined Attributes.',
                        variant: 'success',
                    });
                    this.dispatchEvent(successToast);
                    this.showSpinner = false;
                    this._showUDCModal = false;
                }).catch(error=>{
                    console.log(error);
                    if (error.body) {
                        this.fireCallbackErrorToast(error.body, 'Error occurred while creating new User Defined Attribute!');
                    }
                    this.showSpinner = false;
                });
            }
        }
    }

    /********************************************************************
     * SAVE
     ********************************************************************/
    @track checkoutTableColumns;
    _showConfirmation;
    @api openSaveConfirmationModal(event) {
        this.checkoutList = [];
        this.populateCheckoutList(this.attributesTree);
        this._showConfirmation = true;

    }

    closeSaveConfirmationModal(event) {
        this._showConfirmation = false;
        this.selectedCountry = this.originalCountry;
    }

    handleCountryChange(event){
        this.selectedCountry = event.detail.value;
        const fields = {};
        fields.Id = this.recordId;
        //fields.KCS_Contact_Country__c = this.selectedCountry;   //Commented as per KS1-1292
        fields.Country__c = this.selectedCountry;                 //Added as per KS1-1292
        
        this.recordInput = { fields };
          
    }

    populateCheckoutList(attrGroups) {
        attrGroups.forEach(ag=>{
            if (ag.hasItems) {
                ag.attrItems.forEach(attr=>{
                    if (attr.selected !== attr.oldValue || attr.oldOverrideValue !== attr.overrideValue) {
                        this.checkoutList.push(attr);
                    }
                });
            }
            if (ag.hasChildren) {
                this.populateCheckoutList(ag.children);
            }
        });

        //KS1-3924 Checking PPM attribute is selected
        const selectedAttributeIds = this.checkoutList.filter(item => item.selected === true).map(item => item.recordId);
        if(selectedAttributeIds != null)
        {
            isPpmAttribute({ recordIds: selectedAttributeIds})
            .then((result) => {
                this.hasSelectedAttribute = result;
            })
            .catch((error) => {
                this.hasSelectedAttribute = false; // Default to false in case of error
            });
        }else{
            this.hasSelectedAttribute = false;
        }
        
    }

    handleCheckoutItemChange(event) {
        const draftObj = event.detail.draftValues[0];
        this.checkoutList.some(attr=>{
            if (attr.recordId === draftObj.recordId) {
                attr.selected = draftObj.selected;
                return true;
            }
        });
    }

    saveChanges(event) {
        this.showSpinner = true;
        //KS1-3924 Add new condition when below conditions are met as per our requirement
        if(this.hasSelectedAttribute && !this.contactRecord.Portal_Email__c && this.accountRecordTypeName === 'CKA'){
            const errorToast = new ShowToastEvent({
                title: 'Error',
                message: 'The Contact is missing a required Portal Email',
                variant: 'error'
            });
            this.dispatchEvent(errorToast);
            this.showSpinner = false;
            return;
        }

        //Changed from KCS_Country__c to Country__c below as per KS1-1292
        if(!this.selectedCountry && !this.contactRecord.Country__c /*!this.contactRecord.KCS_Contact_Country__c*/ && !(this.userRoleName.includes('Office of the CEO') || this.userRoleName.includes('Investment Team'))){
            const errorToast = new ShowToastEvent({
                title: 'Error',
                message: 'Please select a country before saving.',
                variant: 'error'
            });
            this.dispatchEvent(errorToast);
            this.showSpinner = false;
            return;
        }
        //Changed from KCS_Country__c to Country__c below as per KS1-1292
        if((this.selectedCountry && this.contactRecord.Country__c /*this.contactRecord.KCS_Contact_Country__c*/) ||(!this.contactRecord.Country__c && this.selectedCountry)||(this.contactRecord.MailingCountry && !this.contactRecord.Country__c && this.selectedCountry)){
            updateRecord(this.recordInput)
            this._showConfirmation = false;
            this.selectedCountry = this.originalCountry;
            
            }
        const caList1 = []; // save this first
        const caList2 = []; // save this after
        const unsubMap = {};
        const subMap = {};
        this.checkoutList.forEach(attr=>{
            if (attr.unsubscribedContactAttr) {
                // detect unsubscribed records
                unsubMap[attr.unsubscribedContactAttr] = true;
            }
        });
        this.checkoutList.forEach(attr=>{
            const ca = {Active__c : attr.selected, Override__c : attr.overrideValue};
            if (attr.contactAttrId) {
                ca.Id = attr.contactAttrId;
            }

            ca.Contact_Attribute_Type__c = attr.recordId;
            if (this.contactRecord) {
                ca.Contact__c = this.contactRecord.Id;
                if (attr.attributeId) {
                    ca.CompositeKey__c = this.contactRecord.Contact_Id__c + '_' + attr.attributeId;
                } else {
                    ca.CompositeKey__c = this.contactRecord.Contact_Id__c + '_' + attr.recordId;
                }
                attr.compositeKey = ca.CompositeKey__c;
            }

            if (unsubMap[attr.recordId]) {
                unsubMap[attr.recordId] = ca;
            } else {
                subMap[attr.recordId] = ca;
            }
        });
        // Organize subscribed and unsubscribed to be saved
        this.checkoutList.forEach(attr=>{
            if (unsubMap[attr.unsubscribedContactAttr] && typeof unsubMap[attr.unsubscribedContactAttr] !== 'boolean') {
                const unsubCa = unsubMap[attr.unsubscribedContactAttr];
                if (unsubCa.Active__c) {
                    caList1.push(subMap[attr.recordId]);
                    caList2.push(unsubCa);
                } else {
                    caList1.push(unsubCa);
                    caList2.push(subMap[attr.recordId]);
                }
            } else if (subMap[attr.recordId]) {
                caList1.push(subMap[attr.recordId]);
            }
        });
        

        saveContactAttributes({
            params : {
                caList1JSON : JSON.stringify(caList1),
                caList2JSON : JSON.stringify(caList2)
            }
        }).then(data=>{
            this.changeSet = {};
            let newIdMap = {};
            if (data.newIdMapJSON) {
                newIdMap = JSON.parse(data.newIdMapJSON);
            }
            this.checkoutList.forEach(attr=>{
                attr.oldValue = attr.selected;
                if (newIdMap[attr.compositeKey]) {
                    attr.contactAttrId = newIdMap[attr.compositeKey];
                }
                attr.compositeKey = undefined;
            });
            this.checkoutList = [];
            const successToast = new ShowToastEvent({
                title: 'Success!',
                message: 'Successfully saved Contact Attributes.',
                variant: 'success',
            });
            this.dispatchEvent(successToast);
            this.dispatchEvent(new CustomEvent('change', {detail : {changesCount : 0}}));
            this.initialize();
        }).catch(error=>{
            console.log(error);
            if (error.body) {
                //this.fireCallbackErrorToast(error.body, 'Error occurred while saving Contact Attributes!');
                this.fireCallbackErrorToast(error.body, error.body.message);
            }
            this.showSpinner = false;
        });
        this._showConfirmation = false;
        
    }

    /******************************************************************
     * EVENT HANDLERS
     *******************************************************************/
    fireCallbackErrorToast(errorBody, errorTitle) {
        let message = '';
        if (errorBody.pageErrors && errorBody.pageErrors[0]) {
            message = `${errorBody.pageErrors[0].message}`;
        } else if (errorBody.exceptionType && errorBody.message) {
            message = `${errorBody.exceptionType}: ${errorBody.message}`;
        } else {
            message = JSON.stringify(errorBody);
        }
        const errorToast = new ShowToastEvent({
            title: errorTitle,
            message: message,
            variant: 'error',
            duration: 10000
        });
        this.dispatchEvent(errorToast);
    }

    /*
    * handles a custom event fired by child component to handle menu selections.
    * Index trail (array), indicates grouping selections.
    * TargetIndex indicates lowest level menu selection.
    * calls processSelectedAttrGroup
    */
    handleItemInteraction(event) {
        event.stopPropagation();
        this.currentSelectionDetailJSON = JSON.stringify(event.detail); //storing most recent interaction with the tree

        let tempItems = this.attributesTree;
        event.detail.indexTrail.reverse().forEach(index=>{
            if (tempItems[index].children) {
                tempItems = tempItems[index].children;
            }
        });

        const targetIndex = event.detail.targetIndex;
        const typeOfAction = event.detail.typeOfAction;
        // START : KS1-4343 Changes
        const selectedAttrGroup = event.detail.selectedAttGroup;
        const recName = event.detail.recordName;
        if (selectedAttrGroup === 'KKR Annual Meeting Prospects' || recName === 'KKR Annual Meeting Prospects') {
            this.disableRPI = false;
        } else {
            this.disableRPI = true;
        }
        // END : KS1-4343 Changes
        if (typeOfAction === 'expanded') {
            tempItems[targetIndex].expanded = !tempItems[targetIndex].expanded;
        } else if (typeOfAction === 'selected') {
            if (this.previousItem) {
                this.previousItem.selected = false;
            }
            tempItems[targetIndex].selected = true;
            this.previousItem = tempItems[targetIndex];

            this.attributesContent = [];
            this.processSelectedAttrGroup(tempItems[targetIndex]);
        }
    }

    /*
    * called by handleItemInteraction
    */
    processSelectedAttrGroup(attrGroup) {
        if (attrGroup.hasItems) {
            this.attributesContent.push(attrGroup);
        }
        if (attrGroup.children) {
            attrGroup.children.forEach(ag=>{
                if (ag.show) {
                    this.processSelectedAttrGroup(ag);
                }
            });
        }
    }

    handleContentSelection(event) {
        event.stopPropagation();
        const dataset = event.currentTarget.dataset;
        if (dataset) {
            const groupIndex = parseInt(dataset.groupIndex);
            const itemIndex = parseInt(dataset.itemIndex);
            const attrItem = this.attributesContent[groupIndex].attrItems[itemIndex];
            if (!attrItem.disabled) {
                attrItem.selected = !attrItem.selected;
                this.populateChangeSet(attrItem);
            }
        }
    }
    ignoreEvent(event) {
        event.preventDefault();
    }

    selectAllContents(event) {
        event.stopPropagation();
        const index = parseInt(event.target.dataset.index);
        this.attributesContent[index].attrItems.forEach(item=>{
            if (!item.disabled) {
                item.selected = true;
                this.populateChangeSet(item);
            }
        });
    }

    unselectAllContents(event) {
        event.stopPropagation();
        const index = parseInt(event.target.dataset.index);
        this.attributesContent[index].attrItems.forEach(item=>{
            if (!item.disabled) {
                item.selected = false;
                this.populateChangeSet(item);
            }
        });
    }
    
    openAttrTypes(){
        this.showPopup = true;
        
    }
    openAttrTypesClose(){
        this.showPopup = false;
        console.log('Closed')
    }
    @track reason = '';
    handleReceiveData(event) {
        const childData = event.detail.childData;
        this.reason = event.detail.childNote;
        this.showPopup = false;
        this.selectedRecordAttrType = Array.from(childData);
        //this.selectedRecordAttrType = [...childData]
        this.handleAttributeApproval(this.selectedRecordAttrType);
    }
    // START : KS1-4343 Changes
    handleRecordSelect(event) {
        const recId = event.target.dataset.id;
        if (this.selectedRecords.includes(recId)) {
            this.selectedRecords = this.selectedRecords.filter(id => id !== recId);
        } else {
            this.selectedRecords = [...this.selectedRecords, recId];
        }
    }

    handleSave() {
        const arrayData = Array.from(this.selectedRecords);
        if(arrayData.length > 0 && this.reason && this.reason.trim() !== ''){
            this.handleAttributeApproval(this.selectedRecords);
        }else{
            const event = new ShowToastEvent({
                title: 'Error',
                message: 'You Need to Select checkbox & Provide your input in Reason',
                variant: 'error',
            });
            this.dispatchEvent(event);
        }
    }

    handleReasonChange(event) {
        this.reason = event.target.value;
    }
    // END : KS1-4343 Changes
    handleAttributeApproval(selectedRecordAttrType) {
        this.showAnnualMeetingAttributes = false;
        this.showSpinner = true;
        getAttributeApproval({ recordId:this.recordId, reason:this.reason, selectedRecId:selectedRecordAttrType })
        .then(result => {
            // Handle successful response
            this.booleanFlag = result;
            if(this.booleanFlag == false){
                this.approvalprocessSuccess();
            }
            console.log('Records processed successfully'+this.booleanFlag);
        })
        .catch(error => {
            // Handle error
            this.showSpinner = false;
            console.error('Error occurred:', error);
        });
        
    }

    approvalprocessSuccess(){
        this.reason = '';
        const event = new ShowToastEvent({
            title: 'Success',
            message: 'Your request was sent for approval.', // KS1-4343 Changes - Updated generic message
            variant: 'success',
            mode: 'dismissable'
        });
        this.dispatchEvent(event);
        this.showSpinner = false;
    }

    _changeDetectionTimeout;
    populateChangeSet(attr) {
        if (attr.selected !== attr.oldValue || attr.oldOverrideValue !== attr.overrideValue) {
            this.changeSet[attr.recordId] = true;
        } else if (this.changeSet[attr.recordId] !== undefined) {
            delete this.changeSet[attr.recordId];
        }

        if (this._changeDetectionTimeout) {
            clearTimeout(this._changeDetectionTimeout);
        }
        this._changeDetectionTimeout = setTimeout(()=>{
            let changesCount = 0;
            for (const [key, value] of Object.entries(this.changeSet)) {
                if (value) {
                    changesCount++;
                }
            }
            this.dispatchEvent(new CustomEvent('change', {detail : {changesCount : changesCount}}));
        }, 1000);
    }

    // START : KS1-4343 Changes
    openAttrTypes_RPI() {
        this.disableRPI = false;
        this.showAnnualMeetingAttributes = true;
    }

    handleCloseModal() {
        this.showAnnualMeetingAttributes = false;
    }
    // END : KS1-4343 Changes
}