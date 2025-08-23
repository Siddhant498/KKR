import { LightningElement,wire,track,api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import fetchLoggedInUserContactDetails from '@salesforce/apex/RIO_CstIntakeFormController.fetchLoggedInUserContactDetails';
import fetchLoggedInUser from '@salesforce/apex/RIO_CstIntakeFormController.fetchLoggedInUser';
import insertCaseRecord from '@salesforce/apex/RIO_CstIntakeFormController.insertCase';
import getCaseRecord from '@salesforce/apex/RIO_CstIntakeFormController.getCaseDetails';
import getAdminConsoleList from '@salesforce/apex/RIO_CstIntakeFormController.getAdminConsoleList';
import fetchLoggedInUserQueue from '@salesforce/apex/RIO_CstIntakeFormController.fetchLoggedInUserQueue';
import searchObjects from '@salesforce/apex/RIO_CstIntakeFormController.getContactList';
import hasEditPermissions from '@salesforce/apex/RIO_CstIntakeFormController.hasEditPermissions';
import addComments from '@salesforce/apex/RIO_CstIntakeFormController.addComments';
import saveCaseComments from '@salesforce/apex/RIO_CstIntakeFormController.saveComments';
import getUploadedFileData from '@salesforce/apex/RIO_CstIntakeFormController.getUploadedFileData';
import getDownloadFileData from '@salesforce/apex/RIO_CstIntakeFormController.getDownloadFileData';
import getFileUploadURLs from '@salesforce/apex/RIO_CstIntakeFormController.toGetFileURLs';
import getUserList from '@salesforce/apex/RIO_CstIntakeFormController.getUserList';
import processLogResponse from '@salesforce/apex/RIO_CstIntakeFormController.processFileUploadLogger';
import uploadFileSize from '@salesforce/label/c.RIOfileUploadSize';
import numberOfFiles from '@salesforce/label/c.RIONumberofFiles';
import spinnerhelpText from '@salesforce/label/c.RIOIntakeFormSpinnerText';
import errorUploadfile from '@salesforce/apex/RIO_CstIntakeFormController.errorInUploadFile';
import successUploadfile from '@salesforce/apex/RIO_CstIntakeFormController.successUploadfile';

import startZipCreationJob from '@salesforce/apex/RIO_CstIntakeFormController.startZipCreationJob';
import getDownloadFileZip from '@salesforce/apex/RIO_CstIntakeFormController.getDownloadFileZip';
import createIntakeFormFileRecords from '@salesforce/apex/RIO_CstIntakeFormController.createIntakeFormFileRecords';
import toDeleteFile from '@salesforce/apex/RIO_CstIntakeFormController.toDeleteFile';
import startDeleteAll from '@salesforce/apex/RIO_CstIntakeFormController.startDeleteAll';

export default class CreateIntakeInquiry extends NavigationMixin(LightningElement) {
    @api recordId;
    
    currentUser;
    email;

    contactObjLabel= "Additional Watchers";
    contactPlaceHolder ="Search Contacts";
    contactIconName = "standard:contact";
    objectApiName = 'Contact';
    
    watcherIconName= "standard:record";
    watcherObjectApiName = 'Additional_Watchers__c';
    watcherObjLabel = "Distribution List";
    watcherPlaceHolder ="Search Distribution List";

    contactwatcherIconName= "standard:contacts";
    contactwatcherObjectApiName = 'Contact';
    contactwatcherObjLabel = "Requested For";
    contactwatcherPlaceHolder ="Search Contacts";

    priorityLevel = '2 - Complete Today';

    rowOffset = 0;
    watcherCheck = true;
    contactCheck = true;
    @track canEditSections = false;
    @track documentTypeOptions = [];
    @track documentSubTypeOptions = [];
    @track postalTypeOptions = [];
    @track mailingTempOptions = [];
    @track levelOptions = [];
    @track adminConsoleList = [];
    @track documentType = '';
    @track documentSubType = '';
    @track department = '';
    @track postalType = '';
    @track showDocumentSubType = false;
    @track showPostalType = false;
    @track mailingInformationVisible = false;
    @track showRequestType = false;
    @track showLevel = false;
    @track requestName = '';
    @track privatefootnote = 'No'
    @track optOutLanguage = '';
    @track regulatoryDisclosure = '';
    @track mailingTemplate = '';
    @track disabled = false;
    @track portalTypeVisible = false;
    @track requestedFor='';
    @track requestDueDate;
    @track batchIDs='';
    value = 'No';
    level = '';
    lstOfCases = [];
    uploadedFileData = [];
    @track fileData = [];
    @track uploadData = [];
    @track DPTRIOSectionsVisible = false;
    @track hideonSave = true;
    @track showCommentsBox = false;
    @track caseCreated = false;
    @track isShowModal = false;
    @track showFilesTable = false;
    @track showDownloadAll = false;
    @track isShowOwnerDisable = false;
    @track isShowOwnerField = false

    selectedWatchers = [];
    selectedContacts = [];
    selectedCutUp = 'No';
    @track isDisabled = false;
    @track postDisabled = false;
    @track requestType = '';
    showCommTable = false;
    comments;
    commentsfield;
    @track commData = [];
    @track fil = [];
    showSpinner = false;

    @track ownerType = 'User';
    @track ownerSearchTerm;
    @track showOwner = false;
    @track userList = [];
    @track ownerIconName;
    @track isOwnerEdit = false;
    selectedOwnerId;
    //selectedOwnerName;
    requestNamefromCase = '';
    minDate;
    showAgreeTermsOpen = false;
    confirm = false;
    rioProcessingEnable = false;
    dptProcessingEnable = false;

    @track requestedForDtpAssignee='';
    @track requestedForDtpAssigneeValue='';
    @track isDptDisplayUsers = false;
    @track dptUsers = [];
    @track requestedForRioAssignee='';
    @track requestedForRioAssigneeValue='';
    @track isRioDisplayUsers = false;
    @track rioUsers = [];

    @track documentCtr = 0;
    @track isDownloadAll= true;
    @track isSaveDisable = true;
     @track loggedInuserId;
     @track isDeleteAll = true;
     @track showDeleteAll = false;
     batchUrlCount = 0;



    selectedUser;
    dptSelectedUser;
    rioSelecteUser;
    columns = [
        { initialWidth: 100, label: 'S.No', fieldName: 'id' },
        { initialWidth: 265, label: 'File Name', fieldName: 'fileName' },
        {initialWidth: 200, label: 'Created Date', fieldName: 'createdDate', type: 'date',
                                typeAttributes: {  
                                    day: 'numeric',  
                                    month: 'numeric',  
                                    year: 'numeric',  
                                    hour: '2-digit',  
                                    minute: '2-digit',  
                                    second: '2-digit',  
                                    hour12: true}
                            },
        {
            label: '', type: 'button', initialWidth: 145,
            typeAttributes: {
              label: "Download",
              name: "download_file",
              title: "click to download files",
              disabled: { fieldName: 'DownloadDisabled' }
            }
        },
        {
            label: '', type: 'button', initialWidth: 130,
            typeAttributes: {
              label: "Delete",
              name: "delete_file",
              title: "click to delete files",
              disabled: { fieldName: 'DeleteDisabled' }
            }
        }
    ];

    commCols = [
        { label: 'S.No', fieldName: 'sno', initialWidth: 80 },
        { label: 'Comments', fieldName: 'comment', wrapText: true, initialWidth: 850 },
        { label: 'Comment Added By', fieldName: 'createdBy', initialWidth: 200 },
        { label: 'Comment Added Date', fieldName: 'createdDate', initialWidth: 200 }
    ];

    connectedCallback(){
        const inputAligncenter = document.createElement('style');
        inputAligncenter.innerText = '.privateFootnote .slds-form-element__control{ display: inline-flex !important;} .tableWithBorders .slds-cell-fixed{border: 1px solid lightgray !important} .tableWithBorders th{border: 1px solid lightgray !important} .tableWithBorders td{border: 1px solid lightgray !important} ';
        document.body.appendChild(inputAligncenter);
        this.loadCurrentUser();
         this.fetchUserEditAccess();
        this.setMinDate();
       
    }      

     renderedCallback() {
        if (this.isDisabled) {
            const inputAligncenter = document.createElement('style');
            inputAligncenter.innerText = '.requestedFor .slds-input__icon_right {display : none !important}';
            document.body.appendChild(inputAligncenter);
        }
        else{
            const inputAligncenter = document.createElement('style');
            inputAligncenter.innerText = '.requestedFor .slds-input__icon_right {display : block !important}';
            document.body.appendChild(inputAligncenter);
        }
        if (this.dptEditable) {
            const inputAligncenter = document.createElement('style');
            inputAligncenter.innerText = '.DPTProcessingAssigneeClass .slds-input__icon_right {display : none !important}';
            document.body.appendChild(inputAligncenter);
        }
        else{
            const inputAligncenter = document.createElement('style');
            inputAligncenter.innerText = '.DPTProcessingAssigneeClass .slds-input__icon_right {display : block !important}';
            document.body.appendChild(inputAligncenter);
        }
        if(this.rioEditable){
            const inputAligncenter = document.createElement('style');
            inputAligncenter.innerText = '.RIOProcessingAssigneeClass .slds-input__icon_right {display : none !important}';
            document.body.appendChild(inputAligncenter);
        }else{
            const inputAligncenter = document.createElement('style');
            inputAligncenter.innerText = '.RIOProcessingAssigneeClass .slds-input__icon_right {display : block !important}';
            document.body.appendChild(inputAligncenter);

        }

    }  

    get spinnerText(){
        return spinnerhelpText ? spinnerhelpText : null;
    } 

   @wire(fetchLoggedInUser)
   wiredLoggedInUserId({ error, data}){
       if(data){
           console.log('fetchLoggedInUser',data);
           this.loggedInuserId = data.Id;
       }
       else if(error){
           console.log('error fetching in fetchLoggedInUser' ,error);
       }

   }

   loadCurrentUser(){
    fetchLoggedInUserContactDetails({ contactName: null})
    .then(result =>{
            this.currentUser = result.Name;
            if(this.inquiryId == '' || this.inquiryId == 'undefined'){
            this["requestedFor"] = this.currentUser;
            this.department = result.Department;
            this.email = result.Email;
        }   
        this.fetchAdminConsoleList();
        
    })
    .catch(error => {
        console.log('Error fetching user information ',error);
    })

   }

   fetchAdminConsoleList(){
    getAdminConsoleList({ department: this.department})
    .then(result =>{
        this.adminConsoleList = result;
        var docOptions = [];
        let docOptionsTemp = [];
        console.log('Current adminConsoleList@@@1 ',JSON.stringify(this.adminConsoleList));
        for(var k=0;k<this.adminConsoleList.length;k++){ 
            if(this.adminConsoleList[k].Department__c != undefined){
            if(this.adminConsoleList[k].Department__c.includes(this.department)){
                //docOptions.push({ label: this.adminConsoleList[k].DocumentType_Name__c, value: this.adminConsoleList[k].DocumentType_Name__c })
                 docOptionsTemp.push(this.adminConsoleList[k].DocumentType_Name__c);                
            }
            }
        }
        docOptionsTemp.sort();
        if(docOptionsTemp.length > 0 ){
            for(var k=0;k<docOptionsTemp.length;k++){
                docOptions.push({ label: docOptionsTemp[k], value: docOptionsTemp[k] })
            }
        }
        this.documentTypeOptions =docOptions.filter((item, index, self) => index === self.findIndex(t => (t.label === item.label || t.value === item.value)));
        this.getDocumentSubTypeOptions(this.documentType);
        this.getPostalTypeOptions(this.documentSubType);
       //this.showUploadedFiles(false);
        this.handlePostalType(this.postalType,'yes');
        this.handleMailingTemplateChange(this.mailingTemplate);
        this.handleAttachFile(this.attachmentFile);
        this.getComments(); 
        if(this.requestType === 'Posting Only' || this.requestType === 'Posting + Mailing'){
            getUploadedFileData({caseId : this.inquiryId})
                        .then((result) => {
                            this.uploadedFileData = result;
                            if(this.uploadedFileData.length > 0) {
                                this.fieldRequirements.isAttachementFileLinkRequired = false;
                            }
                            else{
                                 this.fieldRequirements.isAttachementFileLinkRequired = true;
                            }
                        }) 
        }
        else{
            this.fieldRequirements.isAttachementFileLinkRequired = false;
            this.fieldRequirements.isAttachementsRequired = false;
        }
            
    })
    .catch(error => {
        console.log('Error fetching user information ',error);
    })

   }

   //This method is to give the edit access to the below 2 sections 
   //Check the loggedIn user balongs to this permissions sets()
   fetchUserEditAccess(){
    hasEditPermissions()
    .then(result => {
        this.canEditSections = result;
        this.ButtonVisibilityBasedOnStaus(this.statusField);
    })
    .catch(error => {
        console.log('Error fetching hasEditPermissions',error);
    })
   }

  //To check wheather loggedIn user belongs to this Queue or not(IntakeFormQueue)
  //To show the Portal Type field(DPT_Internal_Admin,RIO_Portal_Admin)
   @wire(fetchLoggedInUserQueue)
   QueueUser({error,data}){
        if(data){
            this.portalTypeVisible= data;
        }
        else if(error){
            console.log('Error fetching user information ',error);
        }
   }

    searchRequestorValue = '';
    objects;
    @track showUsers = false;
   handleSearchTermChange(event) {
        this.currentUser = event.target.value;
        this.searchRequestorValue = event.target.value;
        this.resetFormData(-1);
    }

    @wire(getCaseRecord, {recordId: '$recordId'})
    wiredCaseRecord({error, data}) {
        if(data) {
            this.fetchAdminConsoleList();
            console.log('case data'+data);
            data = JSON.parse(data); 
            document.title = data.caseNumber;
             this.statusField = data.status;
             this["requestedFor"] = data.requestedFor;
             this["department"] = data.department;
             this["email"] = data.email;
             this["documentType"] = data.documentType;
             if(this["documentType"] != undefined) {  
                 this.showDocumentSubType = true;
                 this.getDocumentSubTypeOptions(this["documentType"]);
             }
             this["documentSubType"] = data.documentSubType;
             if( this["documentSubType"] != undefined){
                this.showPostalType = true;
                this.getPostalTypeOptions(this["documentSubType"]);

             }
             this["postalType"]=data.postalType;
              if( this["postalType"] != undefined){
                  this.showLevel = true;
              }
             this["attachmentFile"]=data.attachmentFile;
             this["mailingTemplate"]=data.mailingTemplate;
             this["dueDate"]=data.dueDate;
             this["subjectLine"]=data.subjectLine;
             if(data.title === null) {
                 this["title"]='';
             } else {
                 this["title"]=data.title;
             }
             this["meetingDate"]=data.meetingDate;
             this["effeciveDate"]=data.effeciveDate;
             this["contactDetails"]=data.contactDetails;
             this["priorityLevel"]=data.priorityLevel;
             this["requestType"]=data.requestType;
             this["level"]=data.level;
             this["requestName"] = data.requestName;
             this.requestNamefromCase = data.requestName;
             this["requestDueDate"]=data.requestDueDate;
             this["commentsfield"]=data.commentsfield;
             this["reportDate"]=data.reportDate;
             this["periodDate"]=data.periodDate;
             this["productName"]=data.productName;
             this["amountCalled"]=data.amountCalled;
             this["amountReceived"]=data.amountReceived;
             this["commitmentCurrency"]=data.commitmentCurrency;
             this["last4Account"]=data.last4Account;
             this ["freeText"]=data.freeText;
             this ["portCoName"]=data.portCoName;
             this ["dealName"]=data.dealName;
            this ["amountUnderOverfunded"]=data.amountUnderFunded;
             this ["bank"]=data.bank;
             this ["batchURLs"]=data.batchURLs;
              if(this["batchURLs"] != undefined){
                this.handleBatchUrls(this["batchURLs"]);
              }
             this ["postedDateTime"]=data.postedDate;
            this ["batchIDs"]=data.batchIds;
             this ["campaignURL"]=data.campaignUrl;
             this ["mailedDateTime"]=data.mailedDateTime;
             this ["portalType"]=data.portalType;
             this["privatefootnote"]=data.privateFootNote;
            this["optOutLanguage"]=data.optOutLanguage;
            this["regulatoryDisclosure"]=data.regulatoryDisclosure;
            this["selectedCutUp"]=data.cutUps;
            this["privatefootnote"]=data.privateFootNote;
            this["optOutLanguage"]=data.optOutLanguage;
            this["regulatoryDisclosure"]=data.regulatoryDisclosure;
            this["additionalWatchers"]=data.additionalWactchers;
            this["distributionList"]=data.distributionList;
            this["funds"]=data.funds;
            this["investors"]=data.investors;  
            this.inquiryId = data.caseId;         
            //this.selectedOwnerName= data.owner;
            this.selectedOwnerId = data.ownerId; 
            this["selectedContacts"] = data.selectedAdditionalWactchers;
            this["selectedWatchers"] = data.selectedDistributionList;
            this["requestedForDtpAssignee"] = data.dptProcessingAssignee;
            this["requestedForDtpAssigneeValue"] = data.dptProcessingAssignee;
            
            this["requestedForRioAssignee"] = data.rioProcessingAssignee;
            this["requestedForRioAssigneeValue"] = data.rioProcessingAssignee;
            this["caseNumber"]= data.caseNumber;
            
        this.DPTRIOSectionsVisible = this.DPTRIOVisibleMethod(this.statusField);
          this.fetchUserEditAccess();
          this.showDeleteAll = true;
          this.showDownloadAll = true;
        } else if (error) {
            console.log('error' +JSON.stringify(error));
        }
    }

    @wire(searchObjects, { searchRequestor: '$searchRequestorValue' })
    wiredObjects({ error, data }) {       
        if (data) {
            this.objects = data;
            if(this.objects.length > 0){
                this.showUsers = true;
            }
            else{
                this.showUsers = false;
            }
            
        } else if (error) {
            console.error('Error fetching objects:', error);
        }
    }

   //This method is to handle the Requested For search
   handleRequestedForChange(event){
    this.currentUser = event.target.title;
    this["requestedFor"]= this.currentUser;
    fetchLoggedInUserContactDetails({ contactName: this.currentUser})
    .then(result => {
        this.department = result.Department;
        this.email = result.Email;
        this.showUsers = false;
        this.fetchAdminConsoleList();


    })
    .catch(erro =>{
        console.log('Error Fetching requested for Contact Details :', error);
    });

   }
    
    handleRequestForDTPAssignee(event){
       
        this["requestedForDtpAssignee"]= event.target.title;    
        this["requestedForDtpAssigneeValue"] = event.target.title;
        this.isDptDisplayUsers = false;
   }
    handleRequestForRIOAssignee(event){       
        this["requestedForRioAssignee"]= event.target.title; 
        this["requestedForRioAssigneeValue"] = event.target.title;   
        this.isRioDisplayUsers = false;
    }

    @track fieldRequirements = {
        isDueDateRequired: false,
        isEffectiveDateRequired: false,
        isMeetingDateRequired: false,
        isSubjectLineRequired: false,
        isTitleRequired: false,
        isContactDetailsRequired: false,
        isReportDateRequired: false,
        isFreeTextRequired: false,
        isPeriodDateRequired: false,
        isPortCoNameRequired: false,
        isProductNameRequired: false,
        isDealNameRequired: false,
        isPrivateFootNoteRequired: false,
        isOptOutLaunguageRequired: false,
        isAmountCalledRequired: false,
        isRequlatoryDisclousureRequired: false,
        isAmountReceivedRequired: false,
        isAmountUnderOverFundedRequired: false,
        isCommitmentCurrencyRequired: false,
        isBankRequired: false,
        isLast4AccountRequired: false,
        isAttachementsRequired: false,
        isAttachementFileLinkRequired: false,
        isFundsRequired: false,
        isInvestorsRequired: false

    };

    handleChange(event){
        this[event.target.name] = event.target.value;
        if(event.target.name == 'documentType'){
            this.resetFormData(1);
            this.getDocumentSubTypeOptions(event.target.value);
            this.showDocumentSubType = true;
            this.requestType = '';
            
        }
        else if(event.target.name == 'documentSubType'){
            this.resetFormData(2);
            this.getPostalTypeOptions(event.target.value);
            this.showPostalType = true;
            
        }
        else if(event.target.name =='postalType'){
            this.resetFormData(3);
            this.handlePostalType(event.target.value,'no');
            this.showLevel = true;
        }
        else if(event.target.name == 'mailingTemplate'){
            this.resetFormData(4);
            this.handleMailingTemplateChange(event.target.value);
        }

        else if(event.target.name == 'requestType'){
            this.resetFormData(0);

            if(event.target.value == 'Posting Only' || event.target.value == 'Posting + Mailing' ){
                if(this.fil.length <=0 || this.attachmentFile == ''){
                    this.fieldRequirements.isAttachementsRequired = true;
                    this.fieldRequirements.isAttachementFileLinkRequired = true;
                }

            } else {
                    this.fieldRequirements.isAttachementsRequired = false;
                    this.fieldRequirements.isAttachementFileLinkRequired = false;
            }
            if(event.target.value == 'Mailing Only' || event.target.value == 'Posting + Mailing' ){
                this.mailingInformationVisible = true;
            }
           
        }

        else if(event.target.name == 'attachmentFile'){
            this.handleAttachFile(event.target.value);
         }

        else if(event.target.name == 'privatefootnote'){
        if(event.target.value == 'Yes' && this.optOutLanguage != 'Yes' && this.regulatoryDisclosure != 'Yes'){
                this.privatefootnote = event.target.value;
                if(this.privatefootnote == 'Yes' && this.postalType != ''){
                    this.requestName = this.postalType + ' - Private Footnote';
                    
                }
            }
            else if(event.target.value == 'No' && this.optOutLanguage != 'Yes' && this.regulatoryDisclosure != 'Yes'){
                this.requestName = this.postalType;
                this.privatefootnote = event.target.value;
            }
            else if(event.target.value == 'No'){
                this.privatefootnote = event.target.value;
            } 
        }

        else if(event.target.name == 'optOutLanguage'){
            if(this.privatefootnote != 'Yes' && event.target.value == 'Yes' && this.regulatoryDisclosure != 'Yes'){
                this.optOutLanguage = event.target.value;
                if(this.optOutLanguage == 'Yes' && this.postalType != ''){
                    this.requestName = this.postalType + ' - Opt-Out Language';
                    
                }
            }
            else if(this.privatefootnote != 'Yes' && event.target.value == 'No' && this.regulatoryDisclosure != 'Yes'){
                this.requestName = this.postalType;
                this.optOutLanguage = event.target.value;
            }  
            else if(event.target.value == 'No'){
                this.optOutLanguage = event.target.value;
            }
        }

        else if(event.target.name == 'regulatoryDisclosure'){
            if(this.privatefootnote != 'Yes' && this.optOutLanguage != 'Yes' && event.target.value == 'Yes'){
                this.regulatoryDisclosure = event.target.value;
                if(this.regulatoryDisclosure == 'Yes' && this.postalType != ''){
                    this.requestName = this.postalType + ' - Regulatory Disclosure';
                    
                }
            }
            else if(this.privatefootnote != 'Yes' && this.optOutLanguage != 'Yes' && event.target.value == 'No'){
                this.requestName = this.postalType;
                this.regulatoryDisclosure = event.target.value;
            }
            else if(event.target.value == 'No'){
                this.regulatoryDisclosure = event.target.value;
            }  
        }

        else if(event.target.name == 'batchURLs'){
            if(event.target.value != '' && event.target.value != undefined){
                this.handleBatchUrls(event.target.value);        
            }
            else{
                this.batchIDs = '';
            }

        }
        else if (event.target.name === 'campaignURL') {
            this.campaignURL = event.target.value;

            if (this.campaignURL && this.campaignURL.trim() !== '') {
                this.handleCampaignUrls(this.campaignURL);
            }
        }
        else if(event.target.name == 'cutUps'){
            this.selectedCutUp = event.target.value;
        }
        else if(event.target.name == 'dptAssignee' || event.target.name == 'rioAssignee'){
            this.selectedUser = event.target.value;
            if(event.target.name == 'dptAssignee')
            this.requestedForDtpAssigneeValue = '';
            if(event.target.name == 'rioAssignee')
            this.requestedForRioAssigneeValue = '';
            this.getUsers( this.selectedUser, event.target.name);
        }
        else if(event.target.name == 'freeText'){
        if (this.fieldRequirements.isFreeTextRequired) {
            this.setFreeTextError(!this.freeText || this.freeText.trim() === '' ? 'Complete this field' : '');
        }
        }
         

    }
    getUsers(usersearch,typeOfUserSearch){
        console.log('typeOfUserSearch====>'+typeOfUserSearch);  
        this.dptSelectedUser = typeOfUserSearch;     
        getUserList({ userSearch: usersearch})
        .then(result =>{
            console.log('selectedUser=====>'+this.dptSelectedUser);
            console.log('Result ==============>'+result);
            if(this.dptSelectedUser == "dptAssignee"){
                this.dptUsers = result;
                this.isDptDisplayUsers = true;            
                }
            if(this.dptSelectedUser == "rioAssignee"){
                this.rioUsers = result;
                this.isRioDisplayUsers = true;  
            }
            }).catch(error => {
            console.log('Error fetching user information ',error);
        })
    }

    @track statusField = '';
    @track inquiryId = '';
    @track onSaveSubmit = false;
    @track isSubmitSave = false;
    @track saveClicked = false;
    agreeTermHeader='';
    agreeTermBody='';
    isSaveSubmitAction = false;
    handleSaveSubmit(){
        this.saveClicked = false;
        let isError = false;
            const isValid = [...this.template.querySelectorAll('lightning-input, lightning-textarea,lightning-combobox,lightning-radio-group')].reduce((validSoFar, field) =>{
                if(field.value == '' || field.value == undefined || field.value.trim() === ''){
                    field.value = null;
                }
                field.reportValidity();
                return validSoFar && field.checkValidity();
                
                },true); 

            if (this.fieldRequirements.isFreeTextRequired) {
                let freeTextValue = this["freeText"];

                if(freeTextValue){
                    freeTextValue = freeTextValue.replace(/<[^>]+>/g,'').trim();
                }

                if(!freeTextValue || freeTextValue === ''){
                    this["freeText"] = null;
                    this.setFreeTextError('Complete this field');
                    isError = true;

                }else{
                    this.setFreeTextError('');
                }

            }
                if(!isValid){
                    isError = true;
                    this.showToast('Error','Please Fill all the required fields','error');
                }

        
        if(isError == false){
            this.isSaveSubmitAction = true;
            this.showAgreeTermsOpen = true;
            this.agreeTermHeader = 'Agree to Terms and Conditions';
            this.agreeTermBody='Please confirm that any/all documents and information provided have been reviewed, approved, and are ready for submission';
          //  this.statusField = this.getStatusValueOnSubmit();
            this.onSaveSubmit = true;
            if(this.confirm){
                this.statusField = this.getStatusValueOnSubmit();
                this.saveData();
            }
            setTimeout(() =>{
                this.onSaveSubmit = false;
            },1000);
        }
    }

    setFreeTextError(message) {
        const errorDiv = this.template.querySelector('.free-text-error');
        if (errorDiv) {
            errorDiv.textContent = message;
            errorDiv.classList.toggle('slds-hidden', !message);
        }
    }

   handleSave(){
        this.saveClicked=true;
        if(this.inquiryId == undefined || this.inquiryId == '') {
            this.statusField = 'Draft';
        }
        if(this.statusField === 'Document Posted - Closed' && this.requestType === 'Posting + Mailing'){
            this.statusField ='Mailing Sent - Open';
        }
        this.saveData();
        

    }
    handleDiscard(){
        this.statusField = 'Discard (Draft)';
        this.saveData(this.statusField);
    }

    getStatusValueOnSubmit() {
        var status = 'Draft';
        if(this.requestType === 'Posting Only' || this.requestType === 'Posting + Mailing') {
            status = 'Document Posted - Open';
        }
        if( this.requestType === 'Mailing Only') {
           status = 'Mailing Sent - Open';
        }
        return status;
    }

    handlePostDocuments() {
        if(this.requestedForDtpAssigneeValue == ''){
            this.requestedForDtpAssignee = '';
        }

        if(this.validateForm()){
            if(this["batchIDs"] == null || this["batchIDs"] == ''){
                this.showToast('Error','Please Enter Correct Batch URLS','error'); 
                }
            else{
                if(this.requestType === 'Posting Only' || this.requestType === 'Posting + Mailing') {
                    this.statusField = 'Document Posted - Closed';
                }
                this.saveData();
            }
        }
    }
    isMailingSent = false;
    handleMailingSent() {
       if(this.requestedForRioAssigneeValue == ''){
               this.requestedForRioAssigneeValue = '';
            }

        if(this.validateForm()) {
        if (!this.isUrlCountMatching && this.requestType === 'Posting + Mailing') {
            this.isMailingSent = true;
            this.showAgreeTermsOpen = true;
            this.agreeTermHeader = 'Confirm Mailing Campaign Completion';
            this.agreeTermBody = 'The number of Batch URLs does not match the number of Campaign URLs. Please review and confirm that all relevant mailing campaigns have been listed and sent. By selecting "Confirm," you acknowledge that all campaigns have been completed for this request. By selecting "Cancel," you are responsible for making the necessary email sends and updating the Campaign URLs to complete this request.';
             return; 
        }
            if(this.requestType === 'Posting + Mailing' || this.requestType === 'Mailing Only') {
                this.statusField = 'Mailing Sent - Closed';
                this.saveData();
            }
        }
        
    }

    validateForm(){
        const isValid = [...this.template.querySelectorAll('lightning-input, lightning-textarea')].reduce((validSoFar, field) =>{
            if((this.requestedForDtpAssigneeValue == '' || this.requestedForDtpAssigneeValue == null) && field.name == 'dptAssignee'){
                field.value = null
                this.isDptDisplayUsers = false;
            }
            if((this.requestedForRioAssigneeValue == '' || this.requestedForRioAssigneeValue == null) && field.name == 'rioAssignee'){
                field.value = null
                this.isRioDisplayUsers = false;
            }
            field.reportValidity();
            return validSoFar && field.checkValidity();
            
        },true); 
        if(!isValid){
           this.showToast('Error','Please Fill all the required fields','error');
        }
        return isValid;
    }

    @track formId = '';
   showFilesModal(event) {
        this.deleteSelectedRows=[];
        setTimeout(() => {
        this.isShowModal = true;  
        this.modelHeader = 'Upload/View Files';
        this.saveLabel = 'Save';
        this.showEnterComments = false;
        this.uploadFilesVisible = true;
        this.showAddAttachmentButton = false;
        this.addAttachementClicked = false;
        this.isDownloadAll = true;  
        this.isDeleteAll = true;     
        this.formId = '';
        this.displayUploadFile = this.buttonVisibility.uploadFiles;
        this.isuploadFiles = true;
        this.isSaveDisable = true;
        this.getUploadedFiles();
        },500);  
           
        
    }

    @track formId = '';
    @track isuploadFiles = true;
    showCommentsFilesModal(event) {
        event.preventDefault();
        
        this.formId = event.currentTarget.dataset.id
        this.comments = event.currentTarget.dataset.title
        setTimeout(() => {
            this.isDeleteAll=true;
            this.isShowModal = true;  
            this.modelHeader = 'View Uploaded Files';
            this.saveLabel = 'Save';
            this.isSaveDisable = true;
            this.showEnterComments = true;
            this.uploadFilesVisible = true;
            this.showAddAttachmentButton = false;
            this.addAttachementClicked = false;
            this.isDownloadAll = true;
           // this.displayUploadFile = true;
           this.displayUploadFile = false;
            this.isuploadFiles = true;
            this.disableComment = true;
            this.deleteSelectedRows=[];
            this.downloadselectedRows = [];
            this.getUploadedFiles();
        },500);     	
    }

    async getUploadedFiles(){
        // if(this.uploadData.length <= 0){
            
        // }
         if(!this.inquiryId && this.uploadData.length > 0) {
            if(this.downloadselectedRows.length > 0){
                this.isDownloadAll = false;
            }
            else{
                this.isDownloadAll = true;
            }
            if(this.deleteSelectedRows.length>0){
                this.isDeleteAll = false;
            } else {
                this.isDeleteAll = true;
            }
            this.fil = [];
            for(var i=0; i<this.uploadData.length; i++) {
                if(this.uploadData[i].status != 'Failed'){
                    var downDis = true;
                    var delDis = false;
                    var createdDateVal = null;
                    if(this.uploadData[i].isUpload == true){
                        var downDis = false;
                        var delDis = false;
                        if(this.columns.length == 4){
                            this.columns.splice(2, 0, {initialWidth: 160, label: 'Created Date', fieldName: 'createdDate', type: 'date',
                                typeAttributes: {  
                                    day: 'numeric',  
                                    month: 'numeric',  
                                    year: 'numeric',  
                                    hour: '2-digit',  
                                    minute: '2-digit',  
                                    second: '2-digit',  
                                    hour12: true}
                            });
                        }
                         createdDateVal = this.uploadData[i].createdDate;
                    }
                    this.fil.push({
                        id: i+1,
                        fileId : this.uploadData[i].fileId,
                        fileName: this.uploadData[i].fileNm,
                        createdDate: createdDateVal,
                        docId: this.uploadData[i].docId,
                        DownloadDisabled : downDis,
                        DeleteDisabled : delDis
                    })
                }
            }
            console.log('this.fil ' ,JSON.stringify(this.fil));
            this.showFilesTable = true;
            this.showDownloadAll = true;
            this.showDeleteAll = true;
            this.fieldRequirements.isAttachementFileLinkRequired = false;
        }
        else if(!this.inquiryId && this.uploadData.length <= 0) {
            //this.showToast('Error','There are no uploaded files','error');
            this.showFilesTable = false;
            this.showDownloadAll = false;
            this.showDeleteAll = false;
            if(this.requestType === 'Posting Only' || this.requestType === 'Posting + Mailing'){
                this.fieldRequirements.isAttachementFileLinkRequired = true;
            }
            
        } 

       if(this.inquiryId) {
            console.log('---!946 this.deleteSelectedRows '+JSON.stringify(this.deleteSelectedRows));
            getUploadedFileData({caseId : this.inquiryId , FormId : this.formId})
            //getUploadedFileData({documentId : this.fileData})
            .then((result) => {
                if(this.deleteSelectedRows.length>0){
                    if( this.statusField=='Draft'||(this.addAttachementClicked==true && this.formId!=undefined)) {
                        this.isDeleteAll=false;
                        console.log('---! line 951 deleteall: '+this.isDeleteAll);
                    } else {
                        this.isDeleteAll=true;
                        console.log('---! line 954 deleteall: '+this.isDeleteAll);
                    }
                }
                console.log('---! line 957 deleteall: '+this.isDeleteAll);
                 console.log('view files===>>>'+JSON.stringify(result));
                 console.log('view files===>>>'+result.length);
                this.uploadedFileData = result;
                this.fil = [];                
                if(this.uploadedFileData.length==0) {
                    if( this.requestType === 'Posting Only' ||  this.requestType === 'Posting + Mailing' ){
                        this.fieldRequirements.isAttachementFileLinkRequired = true;
                    }
                }
                if(this.uploadedFileData.length > 0 && (this.addAttachementClicked == false || (this.formId !=undefined && this.formId != ''))) {
                   // this.isDownloadAll = false;
                    this.fieldRequirements.isAttachementFileLinkRequired = false;
                    this.showFilesTable = false;  
                    this.showDeleteAll = true;
                    this.showDownloadAll = false;
                    console.log('@@@this.uploadedFileData'+this.uploadedFileData);
                     if(this.columns.length == 4){
                        this.columns.splice(2, 0, {initialWidth: 160, label: 'Created Date', fieldName: 'createdDate', type: 'date',
                            typeAttributes: {  
                                day: 'numeric',  
                                month: 'numeric',  
                                year: 'numeric',  
                                hour: '2-digit',  
                                minute: '2-digit',  
                                second: '2-digit',  
                                hour12: true}
                        });
                    }
                    for(var i=0; i<this.uploadedFileData.length; i++) { 
                        console.log('---!this.addAttachementClicked==false ' + this.addAttachementClicked);
                        console.log('---!this.saveClicked==true ' + this.saveClicked);
                        if(this.addAttachementClicked==false && this.statusField!='Draft'){// && this.saveClicked==false){
                            console.log('---! Line 971');
                            this.fil.push({
                            id: i+1,
                            fileId: this.uploadedFileData[i].Id,
                            fileName: this.uploadedFileData[i].File_Name__c + '.' + this.uploadedFileData[i].File_Type__c,
                            urlLink: this.uploadedFileData[i].File_URL__c,
                            docId: this.uploadedFileData[i].Document_Id__c,
                            type:this.uploadedFileData[i].File_Type__c,
                            createdDate: this.uploadedFileData[i].CreatedDate,
                            DownloadDisabled : false,
                            DeleteDisabled : true
                        })
                        } else {
                            console.log('---! Line 972');
                            this.fil.push({
                            id: i+1,
                            fileId: this.uploadedFileData[i].Id,
                            fileName: this.uploadedFileData[i].File_Name__c + '.' + this.uploadedFileData[i].File_Type__c,
                            urlLink: this.uploadedFileData[i].File_URL__c,
                            docId: this.uploadedFileData[i].Document_Id__c,
                            type:this.uploadedFileData[i].File_Type__c,
                            createdDate: this.uploadedFileData[i].CreatedDate,
                            DownloadDisabled : false,
                            DeleteDisabled : false
                        })
                        }
                        
                    }
                }
                 if(this.uploadData.length > 0) {
                        this.fieldRequirements.isAttachementFileLinkRequired = false;

                        let indexCtr = this.fil.length;
                        
                        for(var i=0; i<this.uploadData.length; i++) {
                            if(this.uploadData[i].status != 'Failed' && ((this.uploadData[i].isAttach == false && this.addAttachementClicked == false && (this.formId == undefined || this.formId == '')) || 
                                (this.uploadData[i].isAttach && this.addAttachementClicked == true) || (this.formId != undefined && this.formId != '' && this.formId == this.uploadData[i].formId ))){
                             var foundData = this.fil.some(el => el.docId === this.uploadData[i].docId);
                                if(!foundData) {
                                    if(this.addAttachementClicked==false|| this.statusField!='Draft'){// || this.saveClicked==true){
                                        this.fil.push({
                                        id: ++indexCtr,
                                        fileId : this.uploadData[i].fileId,
                                        fileName: this.uploadData[i].fileNm,
                                        docId: this.uploadData[i].docId,
                                        createdDate: this.uploadData[i].createdDate,
                                        formId : this.uploadData[i].formId,
                                        DownloadDisabled : true,
                                        DeleteDisabled : false//---->Chhanged Today
                                        })
                                    } else {
                                        this.fil.push({
                                        id: ++indexCtr,
                                        fileId : this.uploadData[i].fileId,
                                        fileName: this.uploadData[i].fileNm,
                                        docId: this.uploadData[i].docId,
                                        createdDate: this.uploadData[i].createdDate,
                                        formId : this.uploadData[i].formId,
                                        DownloadDisabled : true,
                                        DeleteDisabled : false
                                    })
                                    }
                                    
                                }
                            }
                        }
                    }
                this.showFilesTable = true;
                this.showDownloadAll = true;
            
            }).catch((err) => {
                console.log('Hymaerror: '+JSON.stringify(err));
                this.showFilesTable = false;
                this.showDownloadAll = false;
            });
        }
    }

    showUploadedFiles(docId) {
        //fetchDownloadUrls = true;
        if(!this.inquiryId && this.uploadData.length > 0) {
            this.fil = [];
            for(var i=0; i<this.uploadData.length; i++) {
                if(this.uploadData[i].status != 'Failed'){
                    var downDis = true;
                    var delDis = false;
                    if(this.uploadData[i].isUpload == true){
                        var downDis = false;
                        var delDis = false;
                    }
                    this.fil.push({
                        id: i+1,
                        fileId : this.uploadData[i].fileId,
                        fileName: this.uploadData[i].fileNm,
                        docId: this.uploadData[i].docId,
                        createdDate: this.uploadData[i].createdDate,
                        DownloadDisabled : downDis,
                        DeleteDisabled : delDis
                    })
                }
            }
            this.showFilesTable = true;
            this.showDownloadAll = true;
            this.fieldRequirements.isAttachementFileLinkRequired = false;
        }
        else if(!this.inquiryId && this.uploadData.length <= 0) {
            //this.showToast('Error','There are no uploaded files','error');
            this.showFilesTable = false;
            this.showDownloadAll = false;
            if(this.requestType === 'Posting Only' || this.requestType === 'Posting + Mailing'){
                this.fieldRequirements.isAttachementFileLinkRequired = true;
            }
            
        }
        if(docId != '') { //getUploadedFileData
            if(this.inquiryId == undefined){
                this.inquiryId = '';
            }

            getDownloadFileData({caseId : this.inquiryId, documentId: docId,formId : this.formId})
            .then((result) => {
                this.uploadedFileData = result;
                let files = [];
               // this.fil = [];
                if(this.uploadedFileData.length > 0) {
                   this.fieldRequirements.isAttachementFileLinkRequired = false;
                    this.showFilesTable = false;
                    this.showDownloadAll = false;
                    console.log('@@@this.uploadedFileData'+this.uploadedFileData);
                    
                    for(var i=0; i<this.uploadedFileData.length; i++) { 
                       // this.fil.push({
                        files.push({
                            id: i+1,
                            fileId : this.uploadedFileData[i].Id,
                            fileName: this.uploadedFileData[i].File_Name__c + '.' + this.uploadedFileData[i].File_Type__c,
                            urlLink: this.uploadedFileData[i].File_URL__c,
                            docId: this.uploadedFileData[i].Document_Id__c,
                            type:this.uploadedFileData[i].File_Type__c,
                            createdDate: this.uploadedFileData[i].CreatedDate,
                            DownloadDisabled : false,
                            DeleteDisabled : false
                        })
                    }
                }

                 if(this.uploadData.length > 0) {
                        this.fieldRequirements.isAttachementFileLinkRequired = false;

                        let indexCtr = this.fil.length;
                        
                        for(var i=0; i<this.uploadData.length; i++) {
                            if(this.uploadData[i].status != 'Failed'){
                                var foundData = this.fil.some(el => el.docId === this.uploadData[i].docId);
                                if(!foundData) {
                                    var downDis = true;
                                    var delDis = false;
                                    if(this.uploadData[i].isUpload == true){
                                        var downDis = false;
                                        var delDis = false;
                                    }
                                  //  this.fil.push({
                                    files.push({
                                        id: ++indexCtr,
                                        fileId : this.uploadData[i].fileId,
                                        fileName: this.uploadData[i].fileNm,
                                        docId: this.uploadData[i].docId,
                                        createdDate: this.uploadData[i].createdDate,
                                        DownloadDisabled : downDis,
                                        DeleteDisabled : delDis
                                    })
                                }
                            }
                        }
                    }
                    
                    this.showFilesTable = true;
                    this.showDownloadAll = true;
                    if(docId != ''){
                        for(var i=0; i<files.length; i++) {
                        if(docId === files[i].docId) {
                       // for(var i=0; i<this.fil.length; i++) {
                      // if(docId === this.fil[i].docId) {
                            this[NavigationMixin.Navigate]({
                                    "type": "standard__webPage",
                                    "attributes": {
                                      //  "url": this.fil[i].urlLink
                                         "url": files[i].urlLink
                                    }
                                });                    
                            }
                        }         
                    }
            }).catch((err) => {
                console.log('error:'+err);
                this.showFilesTable = false;
                this.showDownloadAll = false;
            });
        }
    }
    @track selectedRows = [];
    @track downloadselectedRows = [];  
    @track deleteSelectedRows = [];

    handleRowSelection(event) {
        const selectedRows = event.detail.selectedRows;
        console.log(JSON.stringify(selectedRows));
        this.downloadselectedRows = [];
        this.deleteSelectedRows = [];
        var downloadselectedRowsEnable = [];
        for(var m=0;m<selectedRows.length;m++){
              if(selectedRows[m].DownloadDisabled == false){
                this.downloadselectedRows.push(selectedRows[m]);
            }
            if(selectedRows[m].DeleteDisabled == false){
                this.deleteSelectedRows.push(selectedRows[m]);
            }
            if(selectedRows[m].DownloadDisabled == false){
                 downloadselectedRowsEnable.push(selectedRows[m]);
            }
        }
        if(this.downloadselectedRows.length > 0){
            this.isDownloadAll = false;
        }
        else{
            this.isDownloadAll = true;
        }

        if(this.deleteSelectedRows.length > 0 ){ //&& this.inquiryId && this.uploadedFileData.length > 0
           this.isDeleteAll = false;
        }
        else{
            this.isDeleteAll = true;
        }
    }

    handleRowAction(event) {
       
        var action = event.detail.action.name;
        //var row = event.detail.row.id;
        var docId = event.detail.row.docId;
        var locFilName = event.detail.row.fileName;
        //console.log('File@@@@ ' +JSON.stringify(this.fil));
        if (action === "download_file") {
            this.showUploadedFiles(docId);
               
        }
        if (action === "delete_file") {
            this.showFilesTable = false;
            this.showDownloadAll = false;
            console.log('this.fil@@@First',this.fil.length);
            var fils = [];
            var uploadedData = [];
            var m=1;
            for(var i=0; i<this.fil.length; i++) { 
                if(docId != this.fil[i].docId) {
                    this.fil[i].id = m;
                    fils.push(this.fil[i]);
                    m = m+1;
                }
            }
            console.log('this.fil@@@Last',fils.length);
            this.fil = fils;
            this.fileData=[];
            
            console.log('this.uploadData@@@FIrst',this.uploadData.length);
            for(var i=0; i<this.uploadData.length; i++) { 
                if(docId != this.uploadData[i].docId) {
                    uploadedData.push(this.uploadData[i]);
                    this.fileData.push(this.uploadData[i].docId);
                }
            }
            this.uploadData = uploadedData;
            console.log('this.uploadData@@@Last',this.uploadData.length);
          //  this.fileData=[];
            var uploadedFilesChecks = [];
            for(var i=0; i<this.uploadedFilesCheck.length; i++) {
                console.log(this.uploadedFilesCheck[i] +' ******** ' + docId)
                if(this.uploadedFilesCheck[i] != docId){
                    this.fileData.push(this.uploadedFilesCheck[i]);
                    uploadedFilesChecks.push(this.uploadedFilesCheck[i]);
                }
            }
            this.uploadedFilesCheck = uploadedFilesChecks;
            if(this.fileData.length <= 0 && !this.addAttachementClicked){
                this.isSaveDisable = true;

            }
            
            this.showFilesTable = true;
            this.showDownloadAll = true;
          //  this.showUploadedFiles('');
        //  this.showToast('Success','File deleted successfully','success');
            toDeleteFile({docId : docId})
            .then((result) => {
                if(result == 'Update') {
                    this.showToast('Success','File deleted successfully','success');
                }
                this.getUploadedFiles();
            })
            .catch((err) => {
                this.showSpinner = false;
                console.log('HymaError ',err);
                this.showToast('Something went wrong',err.message,'error');
            });
            //this.getUploadedFiles();
            console.log('this.fileData===>>>>'+JSON.stringify(this.fileData));
            
            
        }
    }

    closeAgreeModel = false;
    hidePopup(event) {      
        this.downloadselectedRows = [];
     //   this.isShowModal = false;
       // alert(this.fil.length  +' ' + this.showEnterComments);
        if((this.isSaveDisable == false && this.showEnterComments == false) || (this.showEnterComments && this.fil.length > 0 && (this.formId == undefined || this.formId == '')) || (this.formId != undefined && this.formId != '' && this.isSaveDisable == false)){
            this.closeAgreeModel = true; 
            this.getComments();
      }
      else{
        this.getComments();
        this.isShowModal = false;
      }
        
    }

    handleConfirmClose(){
        this.isShowModal = false;
        this.closeAgreeModel = false;
   
        this.removeDeletedFiles();
        this.handleattachementFileRequired();
    }

    removeDeletedFiles(){
        var uploadData = [];
        this.fileData = []; 
        this.uploadedFilesCheck = [];
        this.fil = [];
        for(var i=0; i<this.uploadData.length; i++) {
        if(this.uploadData[i].isAttach == false && this.uploadData[i].isUpload == true ){
            uploadData.push(this.uploadData[i])
            this.fileData.push(this.uploadData[i].docId);
            if(this.uploadData[i].status != 'Failed'){
                var downDis = true;
                var delDis = false;
                if(this.uploadData[i].isUpload == true){
                    var downDis = false;
                    var delDis = true;
                }
                this.fil.push({
                    id: i+1,
                    fileId : this.uploadData[i].fileId,
                    fileName: this.uploadData[i].fileNm,
                    docId: this.uploadData[i].docId,
                    DownloadDisabled : downDis,
                    DeleteDisabled : delDis
                })
            }
        }
        }
        this.uploadData = uploadData;
    }
    
     handleCancelClose(){
        
        this.isShowModal = true;
        this.closeAgreeModel = false;;
    }
    
    @track modelHeader='';
    @track saveLabel='';
    showEnterComments = false;
    uploadFilesVisible = false;
    handleComments(event) {
        this.showCommentsBox = true;
        this.showEnterComments = true;
        this.showAddAttachmentButton = true;
        this.uploadFilesVisible = false;
        this.isShowModal = true;
        this.isuploadFiles = true;
        this.isSaveDisable = true;
        this.modelHeader = 'Add Comments';
        this.saveLabel = 'Save Comment';
        this.disableComment = false;
        this.isDownloadAll = true;
        this.comments = '';
        this.formId = '';
        this.fil = [];
    }
    hideCommentsBox(event) {
        this.showCommentsBox = false;
        this.uploadFilesVisible = false;
    }
    
    getComments() {
        addComments({caseId : this.inquiryId})
        .then((result) => {
            this.commData = [];
            var localCommData = [];
            if(result.length > 0 ){
                result.forEach((comment,index) =>{
                    var enableAttachment = false
                    if(comment.Intake_form_files__r != undefined){
                   // if(comment.Intake_form_files__r.isDeleted__c == false){
                        enableAttachment = true;
                    }
                    localCommData.push({
                        id: comment.Id,
                        sno: localCommData.length + 1,
                        comment: comment.Comments__c,
                        createdBy: comment.CreatedBy.Name,
                        createdDate: comment.CreatedDate,
                        photo: comment.CreatedBy.SmallPhotoUrl,
                        isAttach : enableAttachment
                    });
                });
                this.commData = localCommData;
                this.showCommentsBox = false;
                this.showCommTable = true;
            }                
        }).catch((err) => {
            console.log('addComments:'+JSON.stringify(err));
            this.showCommentsBox = false;
        });
    }
    commentId ='';
    @track disableComment = false;
    async saveComments(event) {
        var localCommData = [];
        this.commData = [];
        this.commentId = '';
        if(this.comments) {
            saveCaseComments({caseId : this.inquiryId, comm : this.comments,formId : this.formId})
            .then((result) => {
                if(result){
                    console.log('@@@SuccessFIleUpload');
                    console.log('commentsResults ',result);
                    this.showCommentsBox = false;
                    this.showCommTable = true;                    
                    if(this.formId == undefined || this.formId == '')
                    this.showToast('Success','Comments has been added successfully','success');
                    this.commentId = result.Id;
                    this.formId = result.Id;
                    this.getUploadedFiles();
                    this.disableComment = true;
                    this.displayUploadFile = false;
                    this.isDeleteAll = true;
                    this.deleteSelectedRows=[];
                    this.downloadselectedRows = [];
                 /*   result.forEach((comment,index) =>{
                        if(comment.Comments__c === this.comments) {
                            this.commentId = comment.Id;
                        }
                        localCommData.push({
                            id: comment.Id,
                            sno: localCommData.length + 1,
                            comment: comment.Comments__c,
                            createdBy: comment.CreatedBy.Name,
                            createdDate: comment.CreatedDate,
                            photo: comment.CreatedBy.SmallPhotoUrl
                        });
                    });
                    this.commData = localCommData;*/
                    console.log('this.commentId ',this.commentId);
                }                
                else {
                    this.showToast('Error','Please enter comments','error');
                }
            }).catch((err) => {
                console.log('saveComments error:'+JSON.stringify(err));
                this.showCommentsBox = false;
            });
            
        }
    }

    handleAddedComments(event) {        
        this.comments = event.target.value;
        if(this.comments.trim().length > 0){
            this.isSaveDisable = false;
        }
        else{
            this.isSaveDisable = true;
        }
    }
    addAttachementClicked = false;
    showAddAttachmentButton = true;
    handleAddAttachements(){
        this.showFilesTable = true;
       // this.showCommentsBox = false;
       this.uploadFilesVisible = true;
       this.addAttachementClicked = true;
       this.displayUploadFile = true;
       this.showAddAttachmentButton = false;
       this.fil = [];
       // this.showFilesModal();
    }

    handleHold() {
         if(this.requestType === 'Posting Only') {
            this.statusField = 'Document Posted - On Hold';
        }
        if( this.requestType === 'Mailing Only') {
           this.statusField = 'Mailing Sent - Hold';
        }
        if( this.requestType === 'Posting + Mailing') {
            if(this.statusField === 'Document Posted - Closed' || this.statusField === 'Mailing Sent - Open'){
                this.statusField = 'Mailing Sent - Hold';
            }
            else if(this.statusField === 'Document Posted - Open'){
                this.statusField = 'Document Posted - On Hold';
            }
            
            
         }
        this.saveData();
    }

    handleReopen(){
        if(this.requestType === 'Posting Only') {
            this.statusField = 'Document Posted - Open';
        }
        if( this.requestType === 'Posting + Mailing' || this.requestType === 'Mailing Only') {
            if(this.statusField === 'Document Posted - On Hold'){
                this.statusField = 'Document Posted - Open';
            }
            if(this.statusField === 'Mailing Sent - Hold'){
                this.statusField = 'Mailing Sent - Open';
            }
               
            }
            this.saveData();
    }

    handleCancel() {
        this.isSaveSubmitAction = false;
        this.showAgreeTermsOpen = true;
        this.agreeTermHeader='Are you sure you want to cancel this request?';
        this.agreeTermBody ='By clicking confirm I understand that this request will not be posted/mailed, and that this request cannot be reopened once it is canceled';
        //this.statusField = 'Cancelled';
       // this.saveData();
    }
    saveData(){
        this.showSpinner = true;
        if(this.inquiryId && (this.onSaveSubmit ||  this.statusField === 'Draft' || this.statusField === 'Discard (Draft)' ) && this.selectedOwnerId !== this.loggedInuserId){
           this.showToast('Error','Please contact Intake Form owner to update Intake Form Request','error');
           this.showSpinner = false;
           setTimeout(() => {
               window.location.reload();
           },2000);
           
           return;
        }
        setTimeout(() => {
         insertCaseRecord({customWrapper:JSON.stringify({
             status : this.statusField,
             requestedFor : this["requestedFor"],
             department : this["department"],
             email : this["email"],
             documentType : this["documentType"],
             documentSubType: this["documentSubType"],
             postalType: this["postalType"],
             attachmentFile:this["attachmentFile"],
             mailingTemplate: this["mailingTemplate"],
             dueDate : this["dueDate"],
             subjectLine : this["subjectLine"],
             title : this["title"],
             meetingDate : this["meetingDate"],
             effeciveDate : this["effeciveDate"],
             contactDetails : this["contactDetails"],
             priorityLevel: this["priorityLevel"],
             requestType: this["requestType"],
             level : this["level"],
             requestName : this["requestName"],
             requestDueDate: this["requestDueDate"],
             commentsfield: this["commentsfield"],
             cutUps : this.selectedCutUp,
             watcherIds : this.selectedContacts,
             distributionIds : this.selectedWatchers,
             reportDate : this["reportDate"],
             periodDate : this["periodDate"], 
             productName : this["productName"],  
             amountCalled : this["amountCalled"],       
             amountReceived : this["amountReceived"],
             commitmentCurrency : this["commitmentCurrency"],
             last4Account : this["last4Account"],
             freeText : this ["freeText"],
             portCoName : this ["portCoName"],
             dealName : this ["dealName"],
             amountUnderFunded : this["amountUnderOverfunded"],
             bank : this["bank"],
             batchURLs : this["batchURLs"],
             postedDate :  this["postedDateTime"],
             batchIds :this["batchIDs"],
             campaignUrl : this["campaignURL"],
             mailedDateTime : this["mailedDateTime"],
             portalType : this ["portalType"],
             privateFootNote : this["privatefootnote"],
             optOutLanguage : this["optOutLanguage"],
             regulatoryDisclosure : this["regulatoryDisclosure"],
             funds : this["funds"],
             investors: this["investors"],
             owner: this.selectedOwnerId,
             dptProcessingAssignee : this["requestedForDtpAssigneeValue"],
             rioProcessingAssignee : this["requestedForRioAssigneeValue"]
         }),caseId : this.inquiryId, fileDataList : this.fileData, saveSubmit: this.onSaveSubmit
         })
        .then((result) => {
            this.lstOfCases = result;
            console.log('HymaError ',JSON.stringify(result));
            if(this.lstOfCases.length > 0  ){
                this.inquiryId = this.lstOfCases[0].Id;
                this.statusField = this.lstOfCases[0].Status__c;
                this.requestTypeField = this.lstOfCases[0].Request_Type__c;
               // this.selectedOwnerName= this.lstOfCases[0].Owner.Name;
                this.selectedOwnerId = this.lstOfCases[0].OwnerId;
                this["caseNumber"]=this.lstOfCases[0].CaseNumber;
                this.showToast('Success','Inquiry record Saved successfully','success');
                this.DPTRIOSectionsVisible = this.DPTRIOVisibleMethod(this.statusField);
                this.ButtonVisibilityBasedOnStaus(this.statusField);
                this.showSpinner = false;
                this.isOwnerEdit = false;
            }
        }).catch((err) => {
            this.showSpinner = false;
            console.log('HymaError ',err);
            this.showToast('Something went wrong',err.message,'error');
        });
        },1000);
        
    }

     DPTRIOVisibleMethod(status){
         this.dptProcessingEnable = true;
         this.rioProcessingEnable = true;
        if(status == 'Draft' || status == 'Discard (Draft)' || status === ''){
            this.dptProcessingEnable = false;
            this.rioProcessingEnable = false;
            return;
        }
         if(this.requestType == 'Posting Only' ){
            this.rioProcessingEnable = false;
            this.dptProcessingEnable = true;
            return;
        }
        if(this.requestType == 'Mailing Only'){
            this.rioProcessingEnable = true;
            this.dptProcessingEnable = false;
            return;
        }
        if(this.requestType == 'Posting + Mailing' && (status =='Document Posted - On Hold' || status =='Document Posted - Closed' || status == 'Document Posted - Open') ){
            this.rioProcessingEnable = true;
            this.dptProcessingEnable = true;
            return;
        }
       /* if(this.requestType == 'Posting + Mailing' && (status =='Document Posted - On Hold' || status =='Document Posted - Closed' || status == 'Document Posted - Open') ){
            this.rioProcessingEnable = true;
            this.dptProcessingEnable = true;
            return;
        }*/

    }
    get dptEditable() {

        if(!this.canEditSections) {
            return true;          
        } else {
          return ((!(this.statusField === 'Document Posted - On Hold' || this.statusField === 'Document Posted - Open') && this.dptProcessingEnable) && this.canEditSections);
        }
    }

    get rioEditable() {
        if(!this.canEditSections) {
            return true;
        } else {
            return ((!(this.statusField === 'Document Posted - Closed' || this.statusField === 'Mailing Sent - Hold' || this.statusField ===  'Mailing Sent - Open') && this.rioProcessingEnable) && this.canEditSections);
        }
        
    }

    @track buttonVisibility ={
        save: true,
        exit: true,
        saveSubmit: true,
        discard: true,
        cancel: false,
        postDocuments: false,
       // mailingSentOpen: false,
        mailingSent: false,
        hold: false,
        reOpen: false,
        addComments: false,
        uploadFiles: true,
        viewuploadedFiles: false
    }

    @track displayUploadFile = true;

   // @track dptProcessDisabled = false;
   ButtonVisibilityBasedOnStaus(status){

        if(this.canEditSections === false){
            if(status == '' || status == undefined || status == 'Draft'){
                this.buttonVisibility.save = true;
                this.buttonVisibility.exit = true;
                this.buttonVisibility.saveSubmit = true; 
                this.buttonVisibility.discard = (status == 'Draft')?true:false;
                //this.buttonVisibility.discard = false; 
                this.buttonVisibility.addComments = false;
                this.isShowOwnerField = false;
                this.isShowOwnerDisable = true;
                //this.isDisabled = true;
                //this.postDisabled = this.canEditSections?false:true;
                this.buttonVisibility.viewuploadedFiles = false;
                this.buttonVisibility.uploadFiles = true;
                this.postDisabled = false;
            }
            else {
                this.buttonVisibility.save = false;
                this.buttonVisibility.exit = true;
                this.buttonVisibility.saveSubmit = false; 
                this.buttonVisibility.discard = false;
                 if(status == 'Discard (Draft)'){
                    this.buttonVisibility.addComments = false;
                 }
                 else{
                    this.buttonVisibility.addComments = true;
                 }   
                this.isDisabled = true;
                this.postDisabled = this.canEditSections?false:true;
               // this.dptProcessDisabled = this.canEditSections?false:true;
               this.buttonVisibility.viewuploadedFiles = false;
               this.buttonVisibility.uploadFiles = false;
              //  this.isShowOwnerField = true;
               // this.isShowOwnerDisable = true;
            }
        }
        else{
        this.hideonSave = true;
        if(status == '' || status == undefined){
            this.buttonVisibility.save = true;
           this.buttonVisibility.exit = true;
           this.buttonVisibility.saveSubmit = true; 
           this.buttonVisibility.discard = false;
        }
        else
        if(status == 'Draft'){
           this.buttonVisibility.save = true;
           this.buttonVisibility.exit = true;
           this.buttonVisibility.saveSubmit = true; 
           this.buttonVisibility.discard = true;
           this.buttonVisibility.cancel = false;
           this.buttonVisibility.postDocuments = false;
           this.buttonVisibility.mailingSent = false;
           this.buttonVisibility.hold = false;
           this.buttonVisibility.reOpen = false;
           this.buttonVisibility.addComments = false;
           this.buttonVisibility.uploadFiles = true;
           this.buttonVisibility.viewuploadedFiles = true;
           this.hideonSave = false;
           this.isDisabled = false;
           this.postDisabled = this.canEditSections?false:true;
          // this.dptProcessDisabled = true;
           this.isShowOwnerField = false;

        }else if(status =='Discard (Draft)'){
            this.buttonVisibility.save = false;
            this.buttonVisibility.exit = true;
            this.buttonVisibility.saveSubmit = false; 
            this.buttonVisibility.discard = false;
            this.buttonVisibility.cancel = false;
            this.buttonVisibility.postDocuments = false;
            this.buttonVisibility.mailingSent = false;
            this.buttonVisibility.hold = false;
            this.buttonVisibility.reOpen = false;
            this.buttonVisibility.addComments = false;
            this.buttonVisibility.uploadFiles = true;
            this.buttonVisibility.viewuploadedFiles = true;
            this.isDisabled = true;
            this.postDisabled = this.canEditSections?false:true;
            //this.dptProcessDisabled = true;
            this.isShowOwnerField = false;
        }
        else if(status == 'Document Posted - Open'){
            this.buttonVisibility.save = true;
            this.buttonVisibility.exit = true;
            this.buttonVisibility.saveSubmit = false; 
            this.buttonVisibility.discard = false;
            this.buttonVisibility.cancel = true;
            this.buttonVisibility.postDocuments = true;
            this.buttonVisibility.mailingSent = false;
            this.buttonVisibility.hold = true;
            this.buttonVisibility.reOpen = false;
            this.buttonVisibility.addComments = true;
            this.buttonVisibility.uploadFiles = false;
           // this.buttonVisibility.uploadFiles = true;
            this.buttonVisibility.viewuploadedFiles = this.canEditSections?true:false;
            this.isDisabled = true;
            this.postDisabled = this.canEditSections?false:true;
           // this.dptProcessDisabled = false;
            this.isShowOwnerDisable = this.canEditSections?false:true;
            this.isShowOwnerField = true;
        }
        else if(status =='Document Posted - Closed'){
            if(this.requestType == 'Posting Only'){
                this.buttonVisibility.exit = true;
                this.buttonVisibility.save = false;
                this.buttonVisibility.saveSubmit = false; 
                this.buttonVisibility.discard = false;
                this.buttonVisibility.cancel = false;
                this.buttonVisibility.postDocuments = false;
                this.buttonVisibility.mailingSent = false;
                this.buttonVisibility.hold = false;
                this.buttonVisibility.reOpen = false;
                this.buttonVisibility.addComments = true;
                this.buttonVisibility.uploadFiles = false;
                this.buttonVisibility.viewuploadedFiles = this.canEditSections?true:false;
                this.isDisabled = true;
                this.postDisabled = true;
               // this.dptProcessDisabled = true;
                this.isShowOwnerDisable = false;
                this.isShowOwnerField = true;
            }
            else if(this.requestType == 'Posting + Mailing'){
                this.buttonVisibility.exit = true;
                this.buttonVisibility.save = true;
                this.buttonVisibility.saveSubmit = false; 
                this.buttonVisibility.discard = false;
                this.buttonVisibility.cancel = true;
                this.buttonVisibility.postDocuments = false;
              //  this.buttonVisibility.mailingSentOpen = true; 
                this.buttonVisibility.mailingSent = true;
                this.buttonVisibility.hold = false;
                this.buttonVisibility.reOpen = false;
                this.buttonVisibility.addComments = true;
                this.buttonVisibility.uploadFiles = false;
                this.buttonVisibility.viewuploadedFiles = this.canEditSections?true:false;
                this.isDisabled = true;
                this.postDisabled = this.canEditSections?false:true;
               // this.dptProcessDisabled = true;
                this.isShowOwnerDisable = this.canEditSections?false:true;
                this.isShowOwnerField = true;
                  
            }

        }else if(status =='Document Posted - On Hold'){
            this.buttonVisibility.save = true;
            this.buttonVisibility.exit = true;
            this.buttonVisibility.saveSubmit = false; 
            this.buttonVisibility.discard = false;
            this.buttonVisibility.cancel = true;
           this.buttonVisibility.postDocuments = false;
           this.buttonVisibility.mailingSent = false;
           this.buttonVisibility.hold = false;
           this.buttonVisibility.reOpen = true;
           this.buttonVisibility.addComments = true;
           this.buttonVisibility.uploadFiles = false;
           this.buttonVisibility.viewuploadedFiles = this.canEditSections?true:false;
           this.isDisabled = true;
           this.postDisabled = this.canEditSections?false:true;
           //this.dptProcessDisabled = false;
           this.isShowOwnerDisable = this.canEditSections?false:true;
           this.isShowOwnerField = true;

        }else if(status =='Mailing Sent - Open'){
            this.buttonVisibility.save = true;
            this.buttonVisibility.exit = true;
            this.buttonVisibility.saveSubmit = false; 
            this.buttonVisibility.discard = false;
            this.buttonVisibility.cancel = true;
           this.buttonVisibility.postDocuments = false;
           this.buttonVisibility.mailingSent = true;
          // this.buttonVisibility.mailingSentOpen = false;
           this.buttonVisibility.hold = true;
           this.buttonVisibility.reOpen = false;
           this.buttonVisibility.addComments = true;
           this.buttonVisibility.uploadFiles = false;
           this.buttonVisibility.viewuploadedFiles = this.canEditSections?true:false;
           this.isDisabled = true;
           this.postDisabled = this.canEditSections?false:true;
          // this.dptProcessDisabled = true;
           this.isShowOwnerDisable = this.canEditSections?false:true;
           this.isShowOwnerField = true;

        }else if(status =='Mailing Sent - Closed'){
            this.buttonVisibility.save = false;
            this.buttonVisibility.exit = true;
            this.buttonVisibility.saveSubmit = false; 
            this.buttonVisibility.discard = false;
            this.buttonVisibility.cancel = false;
            this.buttonVisibility.postDocuments = false;
            this.buttonVisibility.mailingSent = false;
           // this.buttonVisibility.mailingSentOpen = false;
            this.buttonVisibility.hold = false;
            this.buttonVisibility.reOpen = false;
            this.buttonVisibility.addComments = true;
            this.buttonVisibility.uploadFiles = false;
            this.buttonVisibility.viewuploadedFiles = this.canEditSections?true:false;
            this.isDisabled = true;
            this.postDisabled = true;
          //  this.dptProcessDisabled = true;
            this.isShowOwnerDisable = true;
            this.isShowOwnerField = true;
        }
        else if(status == 'Mailing Sent - Hold'){
            this.buttonVisibility.save = true;
            this.buttonVisibility.exit = true;
            this.buttonVisibility.saveSubmit = false; 
            this.buttonVisibility.discard = false;
            this.buttonVisibility.cancel = true;
           this.buttonVisibility.postDocuments = false;
           this.buttonVisibility.mailingSent = false;
          // this.buttonVisibility.mailingSentOpen = false;
           this.buttonVisibility.hold = false;
           this.buttonVisibility.reOpen = true;
           this.buttonVisibility.addComments = true;
           this.buttonVisibility.uploadFiles = false;
           this.buttonVisibility.viewuploadedFiles = this.canEditSections?true:false;
           this.isDisabled = true;
           this.postDisabled = this.canEditSections?false:true;
          // this.dptProcessDisabled = true;
           this.isShowOwnerDisable = this.canEditSections?false:true;
           this.isShowOwnerField = true;

        }else if(status =='Cancelled'){
            
                this.buttonVisibility.exit = true;
                this.buttonVisibility.save = false;
                this.buttonVisibility.saveSubmit = false; 
                this.buttonVisibility.discard = false;
                this.buttonVisibility.cancel = false;
                this.buttonVisibility.postDocuments = false;
                this.buttonVisibility.mailingSent = false;
               // this.buttonVisibility.mailingSentOpen = false;
                this.buttonVisibility.reOpen = false;
                this.buttonVisibility.addComments = true;
                this.buttonVisibility.uploadFiles = false;
                this.buttonVisibility.viewuploadedFiles = false;
                this.buttonVisibility.hold = false;
                this.isDisabled = true;
                this.postDisabled = true;
               // this.dptProcessDisabled = true;
                this.isShowOwnerDisable = true;
        }
      //  this.displayUploadFile = this.buttonVisibility.uploadFiles;
    }
    this.displayUploadFile = this.buttonVisibility.uploadFiles;
    if( this.isDisabled == true){
         this.template.querySelector("c-multi-custom-lookup").toDisableSeMultipicklistValues();
     }
    }

    handleExit(){
       const urlLink = this.canEditSections ? '/lightning/n/Intake_Form_admin' : '/lightning/n/Intake_Form';
       this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: urlLink
            }
        });
    }
    get acceptedFormats() {
        //return ['.pdf', '.png', '.xlsx', '.txt', '.log'];
        return ['application/pdf', 
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', 
        'application/x-zip-compressed',
        'application/vnd.ms-excel',
        'text/csv'];
    }

   get priorityLevelOptions(){
    return [
        { label: '1 - Urgent', value: '1 - Urgent' },
        { label: '2 - Complete Today', value: '2 - Complete Today' },
        { label: '3 - Can be Done Next Day',value:'3 - Can be Done Next Day' }
    ];
    }
    get PortalTypeOptions(){
        return [
            { label: 'KKR LP Portal', value: 'KKR LP Portal' },
            { label: 'iCapital Direct Investing', value: 'iCapital Direct Investing' }
        ];
    }
    get options() {
        
        return [
            { label: 'Yes', value: 'Yes' },
            { label: 'No', value: 'No' },
        ];
    }
    get requestTypeOptions(){
        return [
            {label:'Posting Only',value:'Posting Only'},
            {label:'Mailing Only',value:'Mailing Only'},
            {label:'Posting + Mailing',value:'Posting + Mailing'}
        ]
    }
    showToast(title, message, variant){
        const event = new ShowToastEvent({
            title : title,
            message : message,
            variant : variant
        });
        this.dispatchEvent(event);
    }
    handlerSelectedContacts(event){
        this.selectedContacts = event.detail.selectedContacts;
        console.log('@@@selectedContacts:'+this.selectedContacts);
    }
    handlerSelectedWatchers(event){
        this.selectedWatchers = event.detail.selectedWatchers;
        console.log('@@@selected groups:'+this.selectedWatchers);
    }
    handleNavigation(){
       this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.lstOfCases[0].Id,
                objectApiName: 'Case',
                actionName: 'view',
            },
        });
    }

   getDocumentSubTypeOptions(documentTypeValue) {
        var docOptions = [];
        var docOptionsTemp = [];
            for(var k=0;k<this.adminConsoleList.length;k++){
                if(this.adminConsoleList[k].Department__c != undefined){
                if(this.adminConsoleList[k].Department__c.includes(this.department) && this.adminConsoleList[k].DocumentType_Name__c == documentTypeValue){
                    //docOptions.push({ label: this.adminConsoleList[k].Document_SubType_Name__c, value: this.adminConsoleList[k].Document_SubType_Name__c })
                    docOptionsTemp.push(this.adminConsoleList[k].Document_SubType_Name__c);
                }
                }
            }
            docOptionsTemp.sort();
            if(docOptionsTemp.length > 0 ){
                for(var k=0;k<docOptionsTemp.length;k++){
                    docOptions.push({ label: docOptionsTemp[k], value: docOptionsTemp[k] })
                }
            }
            this.documentSubTypeOptions = docOptions.filter((item, index, self) => index === self.findIndex(t => (t.label === item.label || t.value === item.value)));
            if(this.documentSubTypeOptions.length === 1){
                this["documentSubType"] = this.documentSubTypeOptions[0].value;
                this.showPostalType = true;
                this.getPostalTypeOptions(this["documentSubType"]);
            }
    }

    getPostalTypeOptions(documentSubTypeValue) {
        var docOptions = [];
        var docOptionsTemp = [];
           // var docForMailTempOptions = [];
            for(var k=0;k<this.adminConsoleList.length;k++){
                if(this.adminConsoleList[k].Department__c != undefined){
                if(this.adminConsoleList[k].Department__c.includes(this.department) && this.adminConsoleList[k].DocumentType_Name__c == this.documentType && this.adminConsoleList[k].Document_SubType_Name__c == documentSubTypeValue){
                    //docOptions.push({ label: this.adminConsoleList[k].Rio_Mailing_Template_Name__c, value: this.adminConsoleList[k].Rio_Mailing_Template_Name__c })
                     docOptionsTemp.push(this.adminConsoleList[k].Rio_Mailing_Template_Name__c);
                }
                
            this.showRequestType = true;
        }
    }
        docOptionsTemp.sort();
        for(var k=0;k < docOptionsTemp.length;k++){
            docOptions.push({ label: docOptionsTemp[k], value: docOptionsTemp[k] }) 
        }
        this.postalTypeOptions = docOptions.filter((item, index, self) => index === self.findIndex(t => (t.label === item.label || t.value === item.value)));
        if(this.postalTypeOptions.length === 1){
            this["postalType"] = this.postalTypeOptions[0].value;
            this.showPostalType = true;
            this.handlePostalType(this["postalType"],'no');
            this.showLevel = true;
           // this.handleMailingTemplateChange(this["postalType"]);
        }

    }


handleMailingTemplateChange(changedValue){
            var docOptions = [];
            var levOptions = [];
            this.mailingTemplate = changedValue;
            for(var k=0;k<this.adminConsoleList.length;k++){
                if(this.adminConsoleList[k].Department__c != undefined){
                if(this.adminConsoleList[k].Department__c.includes(this.department) && this.adminConsoleList[k].DocumentType_Name__c == this.documentType
                   && this.adminConsoleList[k].Document_SubType_Name__c == this.documentSubType &&
                   this.adminConsoleList[k].Rio_Mailing_Template_Name__c == this.postalType
                   && this.adminConsoleList[k].Rio_Mailing_Template_s__c == changedValue && this.adminConsoleList[k].Rio_Mailing_Template_s__c != undefined){
                        //docOptions.push({ label: this.adminConsoleList[k].Rio_Mailing_Template_s__c, value: this.adminConsoleList[k].Rio_Mailing_Template_s__c })
                        this.fieldRequirements = {
                            isDueDateRequired: this.adminConsoleList[k].Due_Date__c,
                            isEffectiveDateRequired: this.adminConsoleList[k].Effective_Date__c,
                            isMeetingDateRequired: this.adminConsoleList[k].Meeting_Date__c,
                            isSubjectLineRequired: this.adminConsoleList[k].Subject_Line__c,
                            isTitleRequired: this.adminConsoleList[k].Title__c,
                            isContactDetailsRequired: this.adminConsoleList[k].Contact_Details__c,
                            isReportDateRequired: this.adminConsoleList[k].Report_Date__c,
                            isFreeTextRequired: this.adminConsoleList[k].Free_Text__c,
                            isPeriodDateRequired: this.adminConsoleList[k].Period_Date__c,
                            isPortCoNameRequired: this.adminConsoleList[k].PortCo_Name__c,
                            isProductNameRequired: this.adminConsoleList[k].Product_Name__c,
                            isDealNameRequired: this.adminConsoleList[k].Deal_Name__c,
                            isPrivateFootNoteRequired: this.adminConsoleList[k].Private_Footnote__c,
                            isOptOutLaunguageRequired: this.adminConsoleList[k].Opt_Out_Language__c,
                            isAmountCalledRequired: this.adminConsoleList[k].Amount_Called__c,
                            isRequlatoryDisclousureRequired: this.adminConsoleList[k].Regulatory_Disclosure__c,
                            isAmountReceivedRequired: this.adminConsoleList[k].Amount_Received__c,
                            isAmountUnderOverFundedRequired: this.adminConsoleList[k].Amount_Under_Over_funded__c,
                            isCommitmentCurrencyRequired: this.adminConsoleList[k].Commitment_Currency__c,
                            isBankRequired: this.adminConsoleList[k].Bank__c,
                            isLast4AccountRequired: this.adminConsoleList[k].Last_4_Account__c,
                            isFundsRequired: this.adminConsoleList[k].Fund_Name__c,
                            isInvestorsRequired: this.adminConsoleList[k].Investor__c,
                        }
                        
                    }
                    console.log('this.fieldRequirements ',this.fieldRequirements.isCommitmentCurrencyRequired);
    
                    if(this.adminConsoleList[k].Department__c.includes(this.department) && this.adminConsoleList[k].DocumentType_Name__c == this.documentType 
                        && this.adminConsoleList[k].Document_SubType_Name__c == this.documentSubType && 
                         this.adminConsoleList[k].Rio_Mailing_Template_Name__c == this.postalType &&
                        this.adminConsoleList[k].Rio_Mailing_Template_s__c == changedValue){
                            this.requestType = this.adminConsoleList[k].Request_Type__c;
                            this.level = this.adminConsoleList[k].Level__c; ;
                            levOptions.push({ label: this.adminConsoleList[k].Level__c, value: this.adminConsoleList[k].Level__c})

                        }
                    this.levelOptions = levOptions.filter((item, index, self) => index === self.findIndex(t => (t.label === item.label || t.value === item.value)));
                    
                }
            }
             this.handleattachementFileRequired();
            console.log('this.fieldRequirements ',JSON.stringify(this.fieldRequirements));
           
            
        }

        handlePostalType(changedValue,oneTimeload){
            var docForMailTempOptions = [];
            var levOptions = [];
            for(var k=0;k<this.adminConsoleList.length;k++){
                    if(this.adminConsoleList[k].Department__c != undefined){
            if(this.adminConsoleList[k].Department__c.includes(this.department) && this.adminConsoleList[k].DocumentType_Name__c == this.documentType 
                && this.adminConsoleList[k].Document_SubType_Name__c == this.documentSubType && this.adminConsoleList[k].Rio_Mailing_Template_Name__c == changedValue){
                   docForMailTempOptions.push({label: this.adminConsoleList[k].Rio_Mailing_Template_s__c, value: this.adminConsoleList[k].Rio_Mailing_Template_s__c })
                   this.mailingInformationVisible = this.adminConsoleList[k].Mailing_Information_Section__c;
                     levOptions.push({ label: this.adminConsoleList[k].Level__c, value: this.adminConsoleList[k].Level__c});
                   this.level = this.adminConsoleList[k].Level__c; 
                }
                this.levelOptions = levOptions.filter((item, index, self) => index === self.findIndex(t => (t.label === item.label || t.value === item.value)));

                if(this.mailingInformationVisible === false){
                    if(this.adminConsoleList[k].Department__c.includes(this.department) && this.adminConsoleList[k].DocumentType_Name__c == this.documentType 
                    && this.adminConsoleList[k].Document_SubType_Name__c == this.documentSubType && (this.adminConsoleList[k].Rio_Mailing_Template_s__c == '' || this.adminConsoleList[k].Rio_Mailing_Template_s__c == undefined)){
                        this.requestType = this.adminConsoleList[k].Request_Type__c;
                        //this.fieldRequirements.isFundsRequired = this.adminConsoleList[k].Fund_Name__c;
                       // this.fieldRequirements. isInvestorsRequired = this.adminConsoleList[k].Investor__c;
                    }
  
                }
               
            } 
        }
        this.mailingTempOptions = docForMailTempOptions.filter((item, index, self) => 
                            index === self.findIndex(t => 
                            ((t.label && t.label.trim() !== '') && t.label === item.label) || 
                            ((t.value && t.value.trim() !== '') && t.value === item.value)
                            )
                            );    
               if(this.mailingTempOptions.length === 1){
                    this["mailingTemplate"] = this.mailingTempOptions[0].value;
                    this.handleMailingTemplateChange(this["mailingTemplate"]);
                }
                console.log('mailingInformationVisible :',this.mailingInformationVisible);
       // if(this.postalType != '' && this.postalType != null && oneTimeload != 'yes'){
        if(this.postalType != '' && this.postalType != null && oneTimeload == 'no'){
            this.requestName = this.postalType;
            //this.requestName = this.requestNamefromCase;
            if(this.privatefootnote == 'Yes'){
                this.requestName = this.requestName + ' - Private footnote'
            }
            if(this.optOutLanguage == 'Yes'){
                this.requestName = this.requestName + ' - OptOutLanguage'
            }
            if(this.regulatoryDisclosure == 'Yes'){
                this.requestName = this.requestName + ' - RegulatoryDisclosure'
            }
        }
        if(this.requestNamefromCase != '' && oneTimeload == 'yes'){
            //if(this.requestNamefromCase != ''){
                this.requestName = this.requestNamefromCase;
               // this.requestNamefromCase = '';
        }
        
        console.log('this.fieldRequirements ',JSON.stringify(this.fieldRequirements));
        this.handleattachementFileRequired();
    }

    handleattachementFileRequired(){
        if( this.requestType === 'Posting Only' ||  this.requestType === 'Posting + Mailing' ){
            if(this.inquiryId){
                 getUploadedFileData({caseId : this.inquiryId})
                        .then((result) => {
                            this.uploadedFileData = result;
                            if(this.uploadedFileData.length > 0) {
                                this.fieldRequirements.isAttachementFileLinkRequired = false;
                            }
                            else{
                                 this.fieldRequirements.isAttachementFileLinkRequired = true;
                            }
                        }) 
                }
                else{
                        if(this.uploadData.length > 0){
                            this.fieldRequirements.isAttachementFileLinkRequired = false;  
                        }else{
                            this.fieldRequirements.isAttachementFileLinkRequired = true;
                        }
                }
       }
        if(this.requestType == 'Mailing Only') {
            this.fieldRequirements.isAttachementsRequired = false;
            this.fieldRequirements.isAttachementFileLinkRequired = false;
        }

    }

    handleBatchUrls(batchURLS) {
    const urls = batchURLS.split(/[\n,; ]+/);
    let batchIds = '';
    let count = 0;

    urls.forEach(url => {
        if (url.startsWith('http')) {
            const lastNumber = url.match(/\d+$/);
            if (lastNumber) {
                batchIds += lastNumber[0] + ',';
                count++;
            }
        }
    });

    this.batchIDs = batchIds.slice(0, -1);
    this.batchUrlCount = count;

    console.log('Batch URL count:', this.batchUrlCount);
}
isUrlCountMatching = false;
handleCampaignUrls(campaignURLS) {
    const urls = campaignURLS.split(/[\n,; ]+/)
        .filter(url => url.startsWith('http'));

    const campaignCount = urls.length;
    const batchCount = this.batchUrlCount || 0;

    console.log('Campaign URL count:', campaignCount);
    console.log('Batch URL count (stored):', batchCount);

    this.isUrlCountMatching = (campaignCount === batchCount);
}


    handleAttachFile(changedValue) {
       
        if(changedValue != '' && changedValue != undefined){
                 this.fieldRequirements.isAttachementsRequired = false;
             }
             else if(this.fileData.length <=0 && this.requestType != 'Mailing Only'){
                 this.fieldRequirements.isAttachementsRequired = true;
             }
    }

    resetFieldRequirementField() {
      var  localFieldRequirements = {
        isDueDateRequired: false,
        isEffectiveDateRequired: false,
        isMeetingDateRequired: false,
        isSubjectLineRequired: false,
        isTitleRequired: false,
        isContactDetailsRequired: false,
        isReportDateRequired: false,
        isFreeTextRequired: false,
        isPeriodDateRequired: false,
        isPortCoNameRequired: false,
        isProductNameRequired: false,
        isDealNameRequired: false,
        isPrivateFootNoteRequired: false,
        isOptOutLaunguageRequired: false,
        isAmountCalledRequired: false,
        isRequlatoryDisclousureRequired: false,
        isAmountReceivedRequired: false,
        isAmountUnderOverFundedRequired: false,
        isCommitmentCurrencyRequired: false,
        isBankRequired: false,
        isLast4AccountRequired: false,
        isAttachementsRequired: false,
        isAttachementFileLinkRequired: false,
        isFundsRequired: false,
        isInvestorsRequired: false

    };
    this.fieldRequirements = localFieldRequirements;
    }

    resetFormData(fieldOrder) {
         //Reset field value when value is changed for the fields Requested For + Request Type + document type + document sub type + postal type + mailing type
            if(fieldOrder <= 5) {
                this.privatefootnote='No';
                this.regulatoryDisclosure=undefined;
                if(this.regulatoryDisclosure == undefined){
                     this.requestName = this.postalType;
                }
                this.optOutLanguage=undefined;
                this.cutUps='No';
                this["dueDate"]=undefined;
                this["contactDetails"]='';
                this["subjectLine"]='';
                this["meetingDate"]=null;
                this["effeciveDate"]=null;
                this["title"]= '';
                this["freeText"]='';
                this["reportDate"]=null;
                this["periodDate"]=null;
                this["productName"]='';
                this["amountCalled"]='';
                this["amountReceived"]='';
                this["commitmentCurrency"]='';
                this["last4Account"]='';
                this["portCoName"]='';
                this["dealName"]='';
                this["amountUnderOverfunded"]='';
                this["bank"]='';
               // this["level"]=null;
               //Reset field value when value is changed for the fields Requested For
                if(fieldOrder <= -1) {
                        this.documentType = '';
                        this.showDocumentSubType = false;
                        this.requestType = '';
                    }

                //Reset field value when value is changed for the fields Requested For + Request Type
                 if(fieldOrder <= 0) {
                        this.documentType = '';
                        this.showDocumentSubType = false;
                        //this.requestType = '';
                        
                    }
                ///Reset field value when value is changed for the fields Requested For + Request Type + document type
                if(fieldOrder <= 1) {
                    this.documentSubType ='';
                    this.showPostalType= false;
                    this.showLevel = false;
                    this["level"]=null;
                    
                    //this.requestType = '';
                }
                
                //Reset field value when value is changed for the fields Requested For + Request Type + document type + document sub type
                if(fieldOrder <= 2) {
                    this.postalType = '';
                    this.mailingTemplate='';
                    this.mailingInformationVisible = false;
                    this.requestName = '';
                    
                }
                
                //Reset field value when value is changed for the fields Requested For + Request Type + document type + document sub type + postal type
                if(fieldOrder <= 3) {
                    this.mailingTemplate='';
                    this.mailingInformationVisible = false;
                    this.requestName = '';
                    this.resetFieldRequirementField();
                }
            }
    }
    
    setMinDate(){
        const today = new Date();
        const year = today.getFullYear();
        const month = String(today.getMonth()+1).padStart(2,'0');
        const day = String(today.getDate()).padStart(2,'0');
        this.minDate = `${year}-${month}-${day}`;
        console.log('this.minDate ',this.minDate);
    }
    AgreeTermsClose(){
        this.showAgreeTermsOpen = false;
    }
    handleConfirm(){
         if (this.isMailingSent) {
        console.log('Mailing confirmation path triggered');
        this.isMailingSent = false;
        this.isUrlCountMatching = true;
        this.handleMailingSent();
        this.showAgreeTermsOpen = false;
        return; 
    }
        if(this.isSaveSubmitAction){
            this.confirm = true;
            this.handleSaveSubmit();
        }
        else{
            this.statusField = 'Cancelled';
           // this.handleCancel();
            this.saveData();
        }
        this.showAgreeTermsOpen = false;

    }  
    handleDateChange(event){
        var requestDue = this.requestDueDate 
        this.requestDueDate = event.target.value;
        if(event.target.value >= this.minDate){
        }
        else{
            setTimeout(() =>{
                this.requestDueDate = requestDue;
            },1); 
            this.showToast('Error','You cannot select past date','Error'); 
        }
    }
@track isFileInputDisabled = false;
    @track uploadedFilesCheck = [];
    
    openfileUpload(event) {
        console.log('---! line 2465');
        const uploadedFiles = event.target.files;
        const fileSizeAllowed = uploadFileSize * 1024 * 1024;
        const numFilesAllowed = numberOfFiles;
       // const numFilesAllowed = 5;
        var fileSizeExceeded = false;
       // const originalLength = this.uploadedFilesCheck.length;
       // if((this.uploadData.length + this.uploadedFileData.length + uploadedFiles.length) > numFilesAllowed) {
        if(uploadedFiles.length > numFilesAllowed){
            this.showToast('Error','You are not allowed to upload more than ' +numFilesAllowed +' files at once, please Upload again.','error');
        } else if (this.validFileFormats(uploadedFiles)) {
            this.showToast('Error','You are only allowed upload pdf, xlsx, zip formats.','error'); 
        }
        else { 
            var showComment = false;
            if(this.comments){
                if(this.comments.trim().length > 0){
                    showComment = true;
                }
            }
            if(this.saveLabel == 'Save Comment' && showComment){
                this.isSaveDisable = false;
            }
            else if(this.saveLabel == 'Save'){
                this.isSaveDisable = false;
            }
              this.showDeleteAll=true;
              // this.isSaveDisable = false;
               this.documentCtr = Date.now();
               Array.from(uploadedFiles).forEach((file) => {
                   this.uploadedFilesCheck.push(this.documentCtr + '_' + file.name);
               });
               if(this.uploadedFilesCheck.length > numFilesAllowed){
                    Array.from(uploadedFiles).forEach((file) => {
                        const fileIndex = this.uploadedFilesCheck.indexOf(this.documentCtr + '_' + file.name);
                        if (fileIndex > -1) {
                            this.uploadedFilesCheck.splice(fileIndex, 1);
                        }
                    });
                   this.showToast('Error','You are not allowed to upload more than ' +numFilesAllowed +' files at once, please Upload again.','error');
               }
               else{
                    Array.from(uploadedFiles).forEach((file) => {
                        if(file.size <= fileSizeAllowed) {
                            
                            
                            this.fileData.push(this.documentCtr + '_' + file.name);
                            this.uploadData.push({
                                fileNm : file.name,
                                docId : this.documentCtr + '_' + file.name,
                                uploadStatus : 'None',
                                file : file,
                                isAttach : this.addAttachementClicked,
                                formId : this.formId
                            });

                          
                        } else {
                            fileSizeExceeded = true;
                        }   
                    });
               }
        }
        if(fileSizeExceeded) {
            this.showToast('Error','You are not allowed upload file size greater than '+uploadFileSize +' MB','error');
        }
        this.getUploadedFiles();
    }

    validFileFormats(lcUploadedFiles) {
        for (let i = 0; i < lcUploadedFiles.length; i++) {
            if (!this.acceptedFormats.includes(lcUploadedFiles[i].type)) {
                return true; // Return true if any record not matches the file type
            }
        }
        return false; // Return true if no record matches the file type
    }
    


handleUploadFiles() {
    var fileNames = [];
    var localUploadFiles = this.uploadData;
    var localUploadFilesToUpload = [];
    Array.from(localUploadFiles).forEach((file) => {
        if(file.uploadStatus === 'None' && file.status != 'Failed') {
            fileNames.push(file.file.name);
            localUploadFilesToUpload.push(file);
        }
    });
    const maxRetries = 3;
    var mapUrlsTemp;
    const responseBodyArray = [];
    var errorFiles = [];
    getFileUploadURLs({ documentIds : this.fileData})
        .then((result) => {
        if(result && Object.keys(result).length !== 0){
            console.log('Map URL ', JSON.stringify(result));
            mapUrlsTemp = result;
            var mapUrls = new Map();
            for (let [key, value] of Object.entries(mapUrlsTemp)) {
                mapUrls.set(key, value);
            }

            const uploadFile = (file, retries = maxRetries) => {
                const signedUrl = mapUrls.get(file.docId);
                if(!signedUrl){
                    console.log(`No signed URL found for file : ${file.file.name}`);
                    return Promise.reject(new Error(`No signed URL found for file : ${file.file.name}`));
                }
                if(file.uploadStatus === 'Uploaded') {
                    return;
                }
                return fetch(signedUrl, {
                    method: 'PUT',
                    body: file.file,
                    headers: {
    'Content-Type': file.file.type
  },
                })
                .then(response => {
                    if (!response.ok) {
                        throw new Error(`Failed to upload file: ${file.file.name}`);
                    }
                    file.uploadStatus = 'Uploaded';
                    this.logResponse([{url:signedUrl,statusText : file.file.name+' Uploaded', statusCode: 200}]);
                    return response;
                })
                .catch(error => {
                    this.logResponse([{url : signedUrl,
                                            statusText : 'File upload JS callout error '+error,
                                            statusCode : null,
                                     }]);
                    if (retries > 0) {
                        console.warn(`Retrying upload for file: ${file.file.name}. Attempts left: ${retries}`);
                        return uploadFile(file, retries - 1);
                    } else {
                        throw error;
                    }
                });
            };
            //var errorFiles = [];
            const uploadNextFile = (index) => {
                if (index < localUploadFilesToUpload.length) {
                    uploadFile(localUploadFilesToUpload[index])
                        .then((responseBody) => {
                            if(responseBody !== '') {
                                responseBodyArray.push({
                                                    url : responseBody.url,
                                                    statusText : responseBody.statusText,
                                                    statusCode : responseBody.status});
                                    }
                            
                            console.log(`Successfully uploaded file: ${localUploadFilesToUpload[index].file.name}`);
                            localUploadFilesToUpload[index].status = 'Success'

                           // this.showToast('Success','Files Uploaded Successfully','Success');
                            successUploadfile({caseId: this.inquiryId, docId:localUploadFilesToUpload[index].docId})
                            uploadNextFile(index + 1);
                        })
                        .catch(error => {
                            console.log('HymaError '+error);
                            
                            this.logResponse([{statusText : 'Upload Next File JS Error ' +error}]);
                            errorFiles.push(localUploadFilesToUpload[index]);
                            errorUploadfile({caseId: this.inquiryId, docId: localUploadFilesToUpload[index].docId, error: error.message})
                            setTimeout(() =>{  
                                if(this.inquiryId) {
                                    getUploadedFileData({caseId : this.inquiryId})
                                    .then((result) => {
                                        this.uploadedFileData = result;
                                        if(this.uploadedFileData.length > 0) {
                                            this.fieldRequirements.isAttachementFileLinkRequired = false;
                                        }
                                    })
                                }
                            },1000); 
                            localUploadFilesToUpload[index].status = 'Failed'
                            uploadNextFile(index + 1);
                        });
                } else {
                    this.uploadSpinner = false;
                    if(errorFiles.length > 0){
                        var err = '';
                        var erroFile = ''
                        for(var m=0;m<errorFiles.length;m++){
                            err = err + ''+ errorFiles[m].fileNm + ',';
                            erroFile = erroFile + ''+ errorFiles[m].docId + ',';
                        }
                        if (err.endsWith(',')) {
                            err = err.slice(0, -1);
                        }
                        this.showToast('Error',err + ' files are not uploaded successfully, please reupload ','Error');
                        var fils = [];
                        var uploadFiles = [];
                        for(var i=0; i<this.uploadData.length; i++) { 
                            if(this.uploadData[i].status != 'Failed'){
                                this.uploadData[i].isAttach = false;
                                uploadFiles.push(this.uploadData[i])
                            }
                        }
                        for(var i=0; i<this.fil.length; i++) { 
                            if(!erroFile.includes(this.fil[i].docId)){
                                fils.push(this.fil[i])
                            }
                        }
                        this.fil = fils;
                        this.uploadData = uploadFiles;
                    }
                    
                    this.uploadData = this.uploadData;
                    console.log('All files uploaded successfully!'+JSON.stringify(this.uploadData));
                    this.showToast('Success','All files uploaded successfully!','Success');
                    this.uploadSpinner = false;
                    if(err != '' && this.comments){
                       setTimeout(() =>{
                            this.isShowModal = false;
                        },1000); 
                    }
                }
            };

            uploadNextFile(0);
        }
        else{
            //Here we have to modify
        this.showToast('Error',' files are not uploaded successfully, please reupload ','Error');
         this.logResponse([{statusText : 'Error in Uploading files'}]);
         this.uploadSpinner = false;
        // this.isShowModal = false;
        this.fil = [];
        this.uploadData = [];
        }
        })
        .catch(error => {
            this.showToast('Error',' files are not uploaded successfully, please reupload ','Error');
            console.error('Error uploading files:', error);
            this.logResponse([{statusText : 'Upload Next File JS Error ' +error}]);
            this.uploadSpinner = false;
            this.fil = [];
            this.uploadData = [];
        });
}

logResponse(responseBodyArray){
    if(this.commentId != '' && this.commentId != undefined){
        this.formId = this.commentId;
    }
    return processLogResponse({ listLogs: responseBodyArray, caseId: this.inquiryId,formId : this.formId })
    .then((res) => {
     //   this.formId = '';
        this.commentId = '';
        console.log('Logged the response');
    })
    .catch(error => {
        console.log('Error logging the response :', error);
    })
}

async startDeleteAll() {
	 // const resultAcc  = await getaccesstoken();
    if(this.deleteSelectedRows.length > 0 ){
        this.showFilesTable = false;
        this.isDeleteAll = true;
        this.isDownloadAll = true;
        //get list of docId
        const deletedDocIds = this.deleteSelectedRows.map(item => item.docId);
        console.log('---! deletedDocIds'+JSON.stringify(deletedDocIds));
        console.log('---! this.fileData'+JSON.stringify(this.fileData));
        console.log('---! this.fil'+JSON.stringify(this.fil));
        const filteredFiles = this.fileData.filter(item => !deletedDocIds.includes(item));
        this.fileData = filteredFiles;
        console.log('---!this.fileData'+JSON.stringify(this.fileData));
        let filteredFil = this.fil.filter(item => !deletedDocIds.includes(item.docId));
        this.fil = []
        for(let i=0;i<filteredFil.length;i++) {
            filteredFil[i].id = i+1;
            this.fil.push(filteredFil[i]);
        }
        console.log('---! this.fil'+JSON.stringify( this.fil));
        let filteredUploadData =this.uploadData.filter(item=>!deletedDocIds.includes(item.docId));
        this.uploadData=[];
        for(let i=0;i<filteredUploadData.length;i++) {
            filteredUploadData[i].id = i+1;
            this.uploadData.push(filteredUploadData[i]);
        }

          this.removeDeletedFiles();
        
        try{
                
                const result = await startDeleteAll({ file: deletedDocIds});
                if(result){
                    this.showToast('Success','Files Deleted Successfully!','Success');
                    this.showFilesTable = true;
                    this.showDownloadAll = true;
                    this.deleteSelectedRows=[];
                    this.downloadselectedRows = [];
                    this.getUploadedFiles();
                }
                else{
                    throw new Error('While deleting showing an error');
                }
                
        } catch (error) {
            console.error('Error:', error);
                // document.getElementById('status').innerHTML = 'Error: ' + error.message;
        }
    } else {
        this.showToast('Error','Please select the files','Error');
    }


}



isDownloading = false;
async startDownload() {
	 // const resultAcc  = await getaccesstoken();
     this.isDownloading = true;
      const files = [];
	  console.log('downloadselectedRows ' +JSON.stringify(this.downloadselectedRows));
      
            for(var k=0;k<this.downloadselectedRows.length;k++){
            files.push(this.downloadselectedRows[k].fileId+'/'+this.downloadselectedRows[k].fileName)
            }
            console.log('files ' +JSON.stringify(files));
        try{
            const result = await startZipCreationJob({ file: files});
            if(result){
                    const response = JSON.parse(result);
                    let jobId = response.jobId;
                    let status = response.status;
                    console.log('jobId '+jobId);
                    console.log('status '+status);
                    this.downloadAll(jobId);
            }
            else{
                throw new Error('No result from getDownloadZip');
            }
            
            } catch (error) {
            console.error('Error:', error);
            // document.getElementById('status').innerHTML = 'Error: ' + error.message;
            }
   // }

}

downloadAll(Id){
   getDownloadFileZip({files : this.downloadselectedRows,jobId : Id})
    .then((results) => {
        console.log('getDownloadFileZip****' + results);
    if(results != ''){
        let result = JSON.parse(results);
        let jobIds = result.jobId;
        let status = result.status;
            // Step 2: Poll for the job status
            //  const statusDiv = this.template.querySelector('#status'); // Use LWC's template querying method
            if(status == 'pending'){
                setTimeout(() => {
                this.downloadAll(jobIds)
                },3000);
                
            }
            // Step 3: Handle the completed job status
            if (status === 'completed') {
                const zipUrl = result.url;
                setTimeout(() => {
                this[NavigationMixin.Navigate]({
                                        "type": "standard__webPage",
                                        "attributes": {
                                            "url": zipUrl
                                        }
                                    }); 
                this.isDownloading = false;
                },1000);
                //this.showToast('Success','Files Downloaded Successfully!','Success');
            }
        }
        // } else{
            // throw new Error('No result from getDownloadFileZip');
        //}
    })
    .catch((err =>{
        console.log('Error is getting getDownloadFileZip ',err);
    }))
}
uploadSpinner = false;
handleSaveFileUpload(){
    console.log('this.fileData ',JSON.stringify(this.fileData));
      this.uploadSpinner = true;
    this.saveComments();  
  setTimeout(() =>{ 
    if(this.fileData.length > 0 && (this.showAddAttachmentButton == false && this.fil.length > 0 && this.showEnterComments) || (this.showEnterComments == false)){
        createIntakeFormFileRecords({documentIds : this.fileData, caseId : this.inquiryId, commentsId: this.commentId})
        .then(result =>{
            this.deleteSelectedRows=[];
            this.downloadselectedRows = [];
            var fils = this.fil;
            this.showFilesTable = false;
             if(this.columns.length == 4){
            this.columns.splice(2, 0, {initialWidth: 160, label: 'Created Date', fieldName: 'createdDate', type: 'date',
                typeAttributes: {  
                    day: 'numeric',  
                    month: 'numeric',  
                    year: 'numeric',  
                    hour: '2-digit',  
                    minute: '2-digit',  
                    second: '2-digit',  
                    hour12: true}
            });
        }
            setTimeout(() =>{
                for(var i=0; i<this.uploadData.length; i++) {
                    this.uploadData[i].isUpload = true
                    this.uploadData[i].isAttach = false;
                    for(var k=0;k<result.length;k++){
                        if(result[k].Document_Id__c == this.uploadData[i].docId){
                            this.uploadData[i].fileId = result[k].Id;
                             this.uploadData[i].createdDate = result[k].CreatedDate;

                        }
                    }
                }
                for(var i=0; i<fils.length; i++) {
                    for(var k=0;k<result.length;k++){
                        if(result[k].Document_Id__c == fils[i].docId){
                            fils[i].DownloadDisabled = false;
                            if(this.addAttachementClicked==true){
                                fils[i].DeleteDisabled = true;
                            } else {
                                fils[i].DeleteDisabled = false;
                            }
                            
                            fils[i].isAttach = false;
                            fils[i].fileId = result[k].Id;
                            fils[i].createdDate = result[k].CreatedDate;
                        }
                    }
                }
                this.showFilesTable = true;
                this.fil = fils; 
                
                this.uploadedFilesCheck = [];
                this.handleUploadFiles();
                this.isSaveDisable = true;
                if(this.comments) {
                    this.uploadData = [];
                    this.getComments();
                    

                }
               this.isDeleteAll = true;
               this.isDownloadAll = true;
            },0);
        })
        .catch(error => {
            this.uploadSpinner = false;
        console.log('****' + error);
        })
    }
    else{
        this.uploadSpinner = false;
        if(this.comments) {
            this.getComments();
            this.isShowModal = false;   
            
        }
    }

  },2000);
   
     
  
}
}