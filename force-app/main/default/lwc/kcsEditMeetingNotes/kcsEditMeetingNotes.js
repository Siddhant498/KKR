import { LightningElement, api, track,wire } from 'lwc';
import getObjectName from '@salesforce/apex/KCSGenericSearchController.getObjectName';
import createActivity from '@salesforce/apex/KCSMeetingNotesLWCController.createActivity';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord } from 'lightning/uiRecordApi';
import HOST from '@salesforce/schema/KCS_Activity__c.KCS_Originator__c';
import priAcc from '@salesforce/schema/KCS_Activity__c.KCS_Primary_Company__c';
import SubjectPREFIX from '@salesforce/schema/KCS_Activity__c.KCS_Subject_Line_Prefix__c';
//import meetingNotes from '@salesforce/schema/KCS_Activity__c.KCS_Notes__c';
//import meetingDetail from '@salesforce/schema/KCS_Activity__c.KCS_Meeting_Details__c';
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
import getSolutionEnabledProducts from '@salesforce/apex/kcsLookupLWCController.getSolutionEnabledProducts'; //KS!-3992
import uId from '@salesforce/user/Id';

const options = { 
    year: 'numeric', 
    month: '2-digit', 
    day: '2-digit' 
};

export default class KcsEditMeetingNotes extends NavigationMixin(LightningElement) {
    @api recordId;
    @api dynamicRecordId; // KS1-4145 Changes - Respective Object RecordId 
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
     @track primaryAccount='';
     @track formattedDate='';// = `${month.toString().padStart(2, '0')}/${day.toString().padStart(2, '0')}/${year}`;
     @track actType='';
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
    @track allRecords ;
    @track tab1Visible = true;
    objectName;
    emailID;
    @track idsList = [];
    @wire(getRecord, { recordId: '$recordId', fields: [HOST,SubjectPREFIX,priAcc,activityDate,meetingType,gwsId,severity] })
    currentRecord;
    @track resultApexFromChild = [];    @track previousFilteredResult = [];
    @track deletedIds=[];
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
    //pipelineProduct;
    //Added for ks1-3322 delete interraction
    userId = uId;
    kcsinterOriginator;
    kcsinterCreatedById;
    kcsinterOwnerId;
    userdeletevalue=true; //by defalut should not delete
    interactiondelId;//interactionId for delete
    accid;
    userProfileName;
    // START : KS1-4116 Changes
    _inputListenersInitialized = false;
    @track _initialInputValues = {}; // To store initial values of input fields
    // END : KS1-4116 Changes

    @track kcsInteractionProducts = [];         //kS1-4114
    @track externalAttendeesRequired = true;    //kS1-4114
    @track isDataLoaded = false;                //kS1-4114
    @track isRemoveProduct = false;             //kS1-4114

    @track kcsSolutionEnabledProducts = []; //KS1-3992
    @track solutionProductEnabled = false; //KS1-3992

    //KS1-3992 Fetch solution enabled product Ids
    @wire(getSolutionEnabledProducts)
    wiredSolutionEnabledProducts({error, data}){
        if(data){
            this.kcsSolutionEnabledProducts = data;
        }
    }

    connectedCallback(){
        //Outlook classes
        if (this.outlookFlag) {
            this.className = 'slds-col slds-size_1-of-1';
            this.className1 = 'slds-grid slds-wrap';
        } else {
            // KS1-4249 Updated className and className1 for Mobile responsiveness
            this.className = 'slds-col slds-size_1-of-1 slds-medium-size_1-of-1 slds-large-size_1-of-3';
            this.className1 = 'slds-grid slds-gutters slds-wrap';
        }
    }

    // Get product Id's from custom metadata
    @wire(getProducts) kcsProducts({data,error}){
        if(data){
            this.kcsInteractionProducts = data;
            this.isDataLoaded = true;
        }else if(error){
            this.isDataLoaded = false;
        }
    }
    
    @wire(getRecord, { recordId: uId, fields: [ ProfileName] })
    userDetails({ error, data }) {
        if (error) {
            this.error = error;
        } else if (data) {
          
            if (data.fields.Profile.value != null) {
                this.userProfileName = data.fields.Profile.value.fields.Name.value;
            }
           
        }
    }

    
    get hasKCSAdmin()
    {
        return hasKCSAdmin;
    }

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
    
    handleFilteredResultUpdate(event){
        const newFilteredResult = event.detail;
        console.log('Final Check Parent 2',event.detail);
        // Compare new values with previous values to identify deleted IDs
         this.deletedIds = this.previousFilteredResult.filter(item => 
            !newFilteredResult.some(newItem => newItem.Id === item.Id)
        ).map(item => item.Id);
        console.log('Final Check Parent',this.deletedIds);
        // Update previousFilteredResult
        this.previousFilteredResult = newFilteredResult;
        console.log('Final Check Parent 1',this.previousFilteredResult);
    }
   
    handleId(event) {
        const idFromChild = event.detail.id;
        this.accountId = event.detail.id;
        const childComponent = this.template.querySelector('c-kcs-acc-search-multi-select');
        if (childComponent) {
            // Call the method in the child component
            childComponent.toAddAutoPopulateValue(idFromChild);
        }else{
            console.error('Child Compoennt not find')
        }
    }

    handleActMeetingType(event) {
        this.actType = event.target.value;
        if(!this.isGWSIdExist){
            this.subjectValue = this.primaryAccount + '-' + this.actType+ '-'+this.formattedDate;
        }
        
       
    }

    handleDateChange(event) {
    // Get the selected date and time value
    if(typeof event.target.value != "undefined" && !this.isGWSIdExist){
        const dateObject = new Date(event.target.value);
        this.formattedDate = dateObject.toLocaleDateString('en-US', options);
        this.subjectValue = this.primaryAccount + '-' + this.actType+ '-'+ this.formattedDate;
    }
    
    }

    // for opportunity
    handleRecords(event){
        
        //this.pipelineProduct = event;
        if(this.totalSelectedValue.length === 0 ){
            this.totalSelectedValue = event.detail.selRecords;
        }else{
            if(event.detail.value == 'Selected'){
               // this.totalSelectedValue.push(...event.detail.selRecords);
                this.totalSelectedValue = [...this.totalSelectedValue,...event.detail.selRecords];
            }
            else if(event.detail.value == 'Removed'){

                let selectRec = [];
                selectRec= [...event.detail.selRecords];
                const idsToRemove = new Set(selectRec.map(item => item.recId));
                this.totalSelectedValue = this.totalSelectedValue.filter(itemA => !idsToRemove.has(itemA.recId));
                //this.deleteRecordSet = [...this.deleteRecordSet,...idsToRemove];
                for(let item of idsToRemove ){
                    this.deleteRecordSet.add(item);
                }
                console.log('this.deleteRecordSet'+this.deleteRecordSet);
                /* let selectRec = []
                
                const RemovedIdValue = event.detail.selRecords[0].recId;
                
                for(let i = 0; i < this.totalSelectedValue.length; i++){
                    
                    if(event.detail.selRecords[0].recId != this.totalSelectedValue[i].recId){
                        selectRec.push(this.totalSelectedValue[i]);
                    }else{
                        this.deleteRecordSet.add(event.detail.selRecords[0].recId);
                    }
                        
                }
                
                this.totalSelectedValue = [...selectRec]; */
                
            }else if(event.detail.value == 'Function'){
                this.totalSelectedValue.push(...event.detail.selRecords);
            }
            
            
        }
        this.allSelectedRecordSet = [...this.totalSelectedValue];
    }

     // for Internal Attendees
    handleIntRecords(event){
        if(this.totalIntSelectedValue.length === 0 ){
            this.totalIntSelectedValue = event.detail.selRecords;
        }else{
            if(event.detail.value == 'Selected'){
               // this.totalIntSelectedValue.push(...event.detail.selRecords);
                this.totalIntSelectedValue = [...this.totalIntSelectedValue,...event.detail.selRecords];
            }
            else if(event.detail.value == 'Removed'){                
                let selectRec = []
                
                const RemovedIdValue = event.detail.selRecords[0].recId;
                
                for(let i = 0; i < this.totalIntSelectedValue.length; i++){
                    
                    if(event.detail.selRecords[0].recId != this.totalIntSelectedValue[i].recId){
                        selectRec.push(this.totalIntSelectedValue[i]);
                    }else{
                        this.deleteRecordSet.add(event.detail.selRecords[0].recId);
                    }
                        
                }
                
                this.totalIntSelectedValue = [...selectRec];
                
            }else if(event.detail.value == 'Function'){
                this.totalIntSelectedValue.push(...event.detail.selRecords);
            }
            
            
        }
        this.allIntSelectedRecordSet = [...this.totalIntSelectedValue];
    }

    //For External Attendees
    handleExtRecords(event){ 
        console.log('External:'+JSON.stringify(event.detail.selRecords));
        console.log('ExternalLen:'+this.totalExtSelectedValue.length);       
        if(this.totalExtSelectedValue.length === 0 ){
            this.totalExtSelectedValue = event.detail.selRecords;
            console.log('ExternalLenInside:'+this.totalExtSelectedValue.length);
        }else{
            if(event.detail.value == 'Selected'){
               // this.totalExtSelectedValue.push(...event.detail.selRecords);
               this.totalExtSelectedValue = [...this.totalExtSelectedValue,...event.detail.selRecords];
               console.log('totalExtSelectedValue'+JSON.stringify(this.totalExtSelectedValue));
            }
            else if(event.detail.value == 'Removed'){
                
                let selectRec = []
                
                const RemovedIdValue = event.detail.selRecords[0].recId;
                
                for(let i = 0; i < this.totalExtSelectedValue.length; i++){
                    
                    if(event.detail.selRecords[0].recId != this.totalExtSelectedValue[i].recId){
                        selectRec.push(this.totalExtSelectedValue[i]);
                    }else{
                        this.deleteRecordSet.add(event.detail.selRecords[0].recId);
                    }
                        
                }
                
                this.totalExtSelectedValue = [...selectRec];
                
            }else if(event.detail.value == 'Function'){
                this.totalExtSelectedValue.push(...event.detail.selRecords);
            }
            
            
        }
        console.log('totalExtSelectedValue'+JSON.stringify([...this.totalExtSelectedValue]));
        this.allExtSelectedRecordSet = [...this.totalExtSelectedValue];
        console.log('totalExtSelectedValue'+JSON.stringify(this.allExtSelectedRecordSet));
    }

    //
    handlePdtRecords(event){
        if(this.isRemoveProduct){
            this.isPdtSelected = true;
        }
        if(this.totalPdtSelectedValue.length === 0 ){
            this.totalPdtSelectedValue = event.detail.selRecords;
            for(let i = 0; i < this.totalPdtSelectedValue.length; i++){    
                if(SEVERITYPDT.includes(this.totalPdtSelectedValue[i].recName)){
                    this.isProjectLotus = true;
                    if(event.detail.value == 'Selected'){
                        this.projectLotus = 'add';
                    }
                    break;
                }else{
                    this.isProjectLotus = false;
                }
                    
            }
        }else{
            if(event.detail.value == 'Selected'){
               // this.totalPdtSelectedValue.push(...event.detail.selRecords);
               this.totalPdtSelectedValue = [...this.totalPdtSelectedValue,...event.detail.selRecords];
               this.isPdtSelected = true;
            }
            else if(event.detail.value == 'Removed'){
                
                let selectRec = []
                this.prdtRemoved = event.detail.selRecords[0].recId;
                const RemovedIdValue = event.detail.selRecords[0].recId;
                
                for(let i = 0; i < this.totalPdtSelectedValue.length; i++){
                    
                    if(event.detail.selRecords[0].recId != this.totalPdtSelectedValue[i].recId){
                        selectRec.push(this.totalPdtSelectedValue[i]);
                    }else{
                        console.log('this.deleteRecordSet2'+this.deleteRecordSet);
                        this.deleteRecordSet.add(event.detail.selRecords[0].recId);
                    }
                        this.isPdtSelected = false;
                }
                this.isRemoveProduct = true;
                this.totalPdtSelectedValue = [...selectRec];
                
            }else if(event.detail.value == 'Function'){
                this.totalPdtSelectedValue.push(...event.detail.selRecords);
            }
            if((event.detail.value == 'Function' || event.detail.value == 'Selected') && SEVERITYPDT.includes(event.detail.selRecords[0].recName)){
                this.isProjectLotus = true;
                this.projectLotus = 'add';
            }else if(event.detail.value == 'Removed' && SEVERITYPDT.includes(event.detail.selRecords[0].recName)){
                this.isProjectLotus = false;
                this.projectLotus = 'remove';
            }
            
        }
        
        this.allPdtSelectedRecordSet = [...this.totalPdtSelectedValue];
        this.selectedPrdtIds = [];
        this.selectedAccIds = [];
        
        if(this.allPdtSelectedRecordSet.length > 0){
            this.handleProductRequired(this.allPdtSelectedRecordSet);
            this.handleSolutionProducts(this.allPdtSelectedRecordSet);      //KS1-3992
        }else{
            this.externalAttendeesRequired = true; // Reset to true if no products are selected
            this.solutionProductEnabled = false; //KS1-3992
        }
        
        if (this.isPdtSelected) {
            this.selectedPrdtIds.push(this.allPdtSelectedRecordSet[this.allPdtSelectedRecordSet.length-1].recId);
            for(let i = 0; i < this.allAccSelectedRecordSet.length; i++){             
                this.selectedAccIds.push(this.allAccSelectedRecordSet[i].recId); 
            }
        }
    }

    //Start KS1-4114
    handleProductRequired(pdtSelectedRecordSet){
        const productIds = [...new Set(pdtSelectedRecordSet.map(item => item.recId))];
        const metadataProductIds = this.kcsInteractionProducts;
        const customMetadataProductIds = productIds.every(id => metadataProductIds.includes(id));
        
        this.externalAttendeesRequired = !customMetadataProductIds;
        
    }

    //Start KS1-3992
    handleSolutionProducts(pdtSelectedRecordSet){
        const productIds = [...new Set(pdtSelectedRecordSet.map(item =>item.recId))];
        this.solutionProductEnabled = productIds.some(id => this.kcsSolutionEnabledProducts.includes(id)); //KS1-3992
    }
    //End KS1-3992

    handleInitialProduct(event){
        const initialProducts = event.detail.initialProducts;
        this.handleProductRequired(initialProducts);
    }
    //End KS1-4114

    // For Account
    handleAccRecords(event){

        if(this.totalAccSelectedValue.length === 0 ){
            this.totalAccSelectedValue = [...event.detail.selRecords];
            if(event.detail.selRecords.length > 0){
                this.primaryAccount = event.detail.selRecords[0].recName;
            }
        }else{
            if(event.detail.value == 'Selected'){
               this.totalAccSelectedValue = [...this.totalAccSelectedValue,...event.detail.selRecords];
               this.isAccSelected = true;
            }
            else if(event.detail.value == 'Removed'){
                
                let selectRec = []
                this.comRemoved = event.detail.selRecords[0].recId;
                //const RemovedIdValue = event.detail.selRecords[0].recId;
                for(let i = 0; i < this.totalAccSelectedValue.length; i++){                    
                    if(event.detail.selRecords[0].recId != this.totalAccSelectedValue[i].recId){
                        selectRec.push(this.totalAccSelectedValue[i]);
                    }else{
                        if(event.detail.selRecords[0].recId === this.totalAccSelectedValue[0].recId && this.totalAccSelectedValue.length > 1){
                            this.primaryAccount = this.totalAccSelectedValue[1].recName;
                        }
                        if(event.detail.selRecords[0].recId === this.totalAccSelectedValue[0].recId && this.totalAccSelectedValue.length == 1){
                            this.primaryAccount ='';                                               
                        }
                        this.deleteRecordSet.add(event.detail.selRecords[0].recId);    
                    }                    
                }
                this.totalAccSelectedValue = [...selectRec];
                
            }else if(event.detail.value == 'Function'){
                this.totalAccSelectedValue.push(...event.detail.selRecords);
            }        
        }
        if(!this.isGWSIdExist){
            this.subjectValue = this.primaryAccount + '-' + this.actType+ '-'+this.formattedDate;
        }
        
        this.allAccSelectedRecordSet = [...this.totalAccSelectedValue];
        this.selectedAccountIds = [];
        for(let i = 0; i < this.allAccSelectedRecordSet.length; i++){             
            this.selectedAccountIds.push(this.allAccSelectedRecordSet[i].recId); 
        }

        this.selectedAccIds = [];
        this.selectedPrdtIds = [];
        if (this.isAccSelected) {
           // for(let i = 0; i < this.allAccSelectedRecordSet.length; i++){             
                this.selectedAccIds.push(this.allAccSelectedRecordSet[this.allAccSelectedRecordSet.length-1].recId); 
                for(let i = 0; i < this.allPdtSelectedRecordSet.length; i++){             
                    this.selectedPrdtIds.push(this.allPdtSelectedRecordSet[i].recId); 
                }
           // }
        }
    }

    handleDataFromChild(event) {
        const childData = event.detail.childData;
    this.emailID = childData;
    }
    //Added for ks1-3322 delete interraction
    handledelete(event) {

    getinteractiondetails({ interactionId: this.recordId })
    .then(result => {
       this.kcsinteraction = result;
       this.userdeletevalue=true;
       
       //You can only delete meetings where you are the created by, owner, and/or host of the interaction.
       this.kcsinterOriginator=this.kcsinteraction.KCS_Originator__c;
       this.kcsinterCreatedById=this.kcsinteraction.CreatedById;
       this.kcsinterOwnerId=this.kcsinteraction.OwnerId;
       this.interactiondelId=this.recordId;
       this.accid=this.kcsinteraction.KCS_Primary_Company__c;


   //showdeletevalidation();
           if(this.userId==this.kcsinterCreatedById)
           {
                this.userdeletevalue=false;     
           }
           if(this.userId==this.kcsinterOwnerId)
           {
                 this.userdeletevalue=false;
           }
           if(this.userId==this.kcsinterOriginator)
           {
                   this.userdeletevalue=false;
           }
            //for admin user and KCS Admin permissionset
            if(this.hasKCSAdmin || this.userProfileName=="System Administrator")
            {
                    this.userdeletevalue=false;
            }

           if(this.userdeletevalue)
           {
               this.showdeletevalidation();
            
           }
           else{
               this.openDeleteConfirmNew();
               
               //logic to delete
           }

           })
           .catch(error => {
               console.error(error);
           });

      
   }

   showdeletevalidation() {
       this.dispatchEvent(
           new ShowToastEvent({
               title: 'Error',
               variant: 'Error',
               mode:'dismissible',
               message:
                   'You can only delete meetings where you are the created by, owner, and/or host of the interaction.'
           })
       )
     
    
   }
   
   async openDeleteConfirmNew()
   {
        await this.openDeleteConfirmModal();
        
   }

   async openDeleteConfirmModal() 
   {
       const result = await LightningConfirm.open({
           message: 'Are you sure you want to delete this Interaction?',
           theme: 'error'
       });

       // Confirm modal has been closed, user clicked either 'OK' or 'Cancel'
       // If user clicked 'Cancel' promise returns false
       if (result) {
          
           await kcsdeleteinteraction({interactionId:this.interactiondelId});

           this.showModal = false;
           this[NavigationMixin.Navigate]({
           type: 'standard__recordPage',
           attributes: {
               recordId: this.accid,
               objectApiName: 'Account',
               actionName: 'view'
           }
           });
       }
        
    }

    @api
    handleSubmit(event) {
        // START : KS1-4116 Changes
        var acnType = 'Save_As_Draft'; // Default action type
        if(event && event.target.name) {
            acnType = event.target.name;
            event.preventDefault(); // Prevent default submit
        }
        // END : KS1-4116 Changes
        this.childPreselectedValues = this.template.querySelector('c-kcs-notification').selectedFinalRow;
       
        this.emailSet.clear();
        this.childPreselectedValues.forEach(row => {
            if (row.Email) {
                this.emailSet.add(row.Email);
            }
        })
        const inputFields = this.template.querySelectorAll('lightning-input-field');
        inputFields.forEach(field => {
            this.myMap[field.fieldName] = field.value;
            });
        this.myMap['KCS_Solutions_Related__c'] = this.solutionProductEnabled; //KS1-3992    
        //  KS1-3981
            let originatorValue = this.myMap['KCS_Originator__c'];
          if(originatorValue == undefined || originatorValue == '' || this.allAccSelectedRecordSet.length === 0 || this.allIntSelectedRecordSet.length === 0 || (this.allExtSelectedRecordSet.length === 0 && this.externalAttendeesRequired) || this.allPdtSelectedRecordSet.length === 0 || (this.isSeverityBlank && this.isProjectLotus)){

            this.showToastMessage ('Error','Please complete all required fields!!','error');
        }else {  
            this.showSpinner = true;
            this.emailID = Array.from(this.emailSet);
            this.allRecords = [...this.allSelectedRecordSet,...this.allAccSelectedRecordSet,...this.allIntSelectedRecordSet,...this.allExtSelectedRecordSet,...this.allPdtSelectedRecordSet];
            console.log('All Records Final : ',JSON.stringify(this.allRecords));

            

            // Calling apex method to craete Activity
            createActivity({ actId: this.recordId, deleteIdSet: Array.from(this.deleteRecordSet), objList: JSON.stringify(this.allRecords), actDetail: JSON.stringify(this.myMap),  emailIds: this.emailID,notificationList:JSON.stringify(this.childPreselectedValues),actionType: acnType})
            .then(result => {
                console.log('Apex method returned:', result);
                this.activityId = result;
                this.showSpinner = false;
                console.log('Inside Save_As_Draft'+acnType);
                if(result != null && result.includes('REQUIRED_FIELD_MISSING')){
                    this.showToastMessage('Error','Please select all required fields!!.','error');
                }else if(result != null && result.includes('error')){
                    this.showToastMessage('Error','An error has occurred, please contact system administrator.','error');
                }else if(result != null && !result.includes('error')){
                if(acnType === 'Save_As_Draft'){
                    console.log('Inside Save_As_Draft');
                    this.showToastMessage('Success','Interaction Notes Saved As Draft successfully.','success');
                }else if(acnType === 'Publish'){
                    this.showToastMessage('Success','Interaction Notes Published successfully.','success');
                }
              // this.hideSpinner1();
              // KS1-4145 Changes - Start
              if(this.dynamicRecordId === null || this.dynamicRecordId === undefined){
                    this[NavigationMixin.Navigate]({
                     type: 'standard__recordPage',
                
                 attributes: {
                         recordId: this.activityId,
                         objectApiName: 'KCS_Activity__c',
                         actionName: 'view'
                     }
                     });
                } else{
                     this.dispatchEvent(new CustomEvent(
                    'activitycreated', { detail: {
                        showEventModal : false
                    } }
                ) );

                }
                // KS1-4145 Changes - End
                
            }
                // Handle result
            })
            .catch(error => {
                this.showSpinner = false;
                this.showToastMessage('Error','Interaction Notes Save As Draft / Publish failed.','error');
                console.error('Error calling Apex method:', error);
                // Handle error
            });
        }
    } 
    
    showTab1(event) {
            this.tab1Visible = true;
            console.log('this.tab1Visible'+this.tab1Visible)
       
        }
        showTab2(event) {
            this.tab1Visible = false;
            console.log('this.tab1Visible#'+this.tab1Visible)
        }

       

       

        showToastMessage(title, message, variant) {
            const event = new ShowToastEvent({
                title: title,
                message: message,
                variant: variant,
            });
            this.dispatchEvent(event);
        }

        handleSeverity(event){
            if(event.target.value != ''){
                this.isSeverityBlank = false;
            }else{
                this.isSeverityBlank = true;
            }
            this.changesIdentified();
        }
    // START : KS1-4116 Changes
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
        // This method can be used to trigger any specific logic when changes are identified
        // For example, you can set a flag or show a confirmation dialog
        console.log('Changes have been identified in the component.');
        const event = new CustomEvent('hasunnsavedchanges', {
            detail: { changes : true }
        });
        this.dispatchEvent(event);
    }
    // END : KS1-4116 Changes
}