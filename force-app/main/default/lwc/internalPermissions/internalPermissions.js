import { LightningElement, api, wire, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';  
import LightningConfirm from 'lightning/confirm';
import getObjectDetails from '@salesforce/apex/RIO_InternalPermissionsController.getObjectDetails';
import getInvestmentDetails from '@salesforce/apex/RIO_InternalPermissionsController.getInvestmentDetails';
import getPermissionSubTypes from '@salesforce/apex/RIO_InternalPermissionsController.getPermissionSubTypes';
import getRolePermissionsInvFund from '@salesforce/apex/RIO_InternalPermissionsController.getRolePermissionsInvFund';
import SaveRolePermission from '@salesforce/apex/RIO_InternalPermissionsController.SaveRolePermission';
import upsertPermissions from '@salesforce/apex/RIO_InternalPermissionsController.upsertPermissions';
import getCustomLabelData from '@salesforce/apex/RIO_InternalPermissionsController.getCustomLabelData';
import saveBulkActions from '@salesforce/apex/RIO_InternalPermissionsController.saveBulkActions';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';  
import getPermConfigMDTDetails from '@salesforce/apex/RIO_InternalPermissionsController.getPermConfigMDTDetails';
import getMetadataDetails from '@salesforce/apex/RIO_InternalPermissionsController.getMetadataDetails';
import getPermData from '@salesforce/apex/RIO_InternalPermissionsController.getPermData';
import InvestorSearchDetails from '@salesforce/apex/RIO_InternalPermissionsController.InvestorSearchDetails';
import getDynamicSearch from '@salesforce/apex/RIO_InternalPermissionsController.getDynamicSearch';
import getPermissionTypes from '@salesforce/apex/RIO_InternalPermissionsController.getPermissionTypes';
import getUserDetailsData from '@salesforce/apex/RIO_InternalPermissionsController.getUserDetailsData';
import getPermissionSetAssigmentDetails from '@salesforce/apex/RIO_InternalPermissionsController.getPermissionSetAssigmentDetails';
import getRelatedRecordsDetails from '@salesforce/apex/RIO_InternalPermissionsController.getRelatedRecordsDetails';
import { setScreenEnableOrDisable, setBuildQueryForPermisionTypes,getSaveRoleDetails,enableOrDisableSaveButton,getHtmlData,processCompanyContactRecords,processCompanyRelatedRecords,processCompanyInvestorRecords,toggleConRowPermission,deepClone,toggleIndPermission,selections,disableEnableButtons,clearAll,disableEnableButtonsArray, toggleRowContactPermission }  from './internalPermissionsHelper';

const docFldMapSet = {
    "All Portal":"apDocSelected",
    "All Mailing":"amDocSelected",
    "Tax Provider":"tpDocSelected",
}

const mailFldMapSet = {
    "All Portal":"apMailSelected",
    "All Mailing":"amMailSelected",
    "Tax Provider":"tpMailSelected",
}

export default class internalPermissions extends NavigationMixin(LightningElement) {

    @api recordId;
    @api objName;
    @api MainTab;
    @track mainTbNames;
    @track mainAPITbNames = [];
    @track contxtHdrFields;
    @track contxtHdrValDetails;
    @track showModal=false;
    @track defTabName='';
    @track permConfigMetaObj = {};
    @track contxtHeaderValue;
    @track subHdrFields=[];
    @track iconName = '';
    @track subHdrVal=new Map();
    @track RoleName = 'Set';
    @track tableData=[];
    @track permCount;
    @track deleteAll = 'brand';
    @track deleteSelective = 'Neutral';
    @track showData = true;
    @track showDeleteData = false;
    @track delTab = false;   
    @track permVals=[];
    contact;
    error;    
    @track deleteRoleName = '';
    @track invstVariantVal = 'Neutral';
    @track invVariantVal = 'brand';
    @track showConfirmMsg = false;
    invAccNames = '';
    @track headerVal = [];
    @track headerMap=new Map();
    @track isInvestment = false;
    @track answerState = false;
    @track contactOptions = [];
    @track companyOptions = [];
    @track fundOptions = [];
    @track investorOptions = [];
    @track invstmntOptions = [];
    @track investorSetOptions =[];
    @track headerResultsMap=new Map();
    @track fltrDataMap=new Map();
    @track subHdrData = [];
    @track controllerData ;
    @track selPermData = [];
    @track permCat = [];
    @track fltrQuery = '';
    @track filterContactOptions = [];
    @track filterContactOptionsNew = [];
    @track filterCompanyOptions = [];
    @track filterFundOptions = [];
    @track filterInvestorOptions = [];
    @track filterInvestmentOptions = [];
    @track filterInvestorSetOptions =[];
    @track filterPermCategoryOptions = [];
    @track hasDataChanged = false;
    buildPermissionDataExecuted = false;
    @track permissionMainHeader=[];
    @track isFund=true;
    @track permissionMainHeaders=[];
    @track permissionSubHeader=[];  
    @track permissionSubHeaders=[];
    @track permissionAuthDoc = false;
    @track permissionAuthEmail = false;
    @track permissionData = [];
    @track permissionDataMap = new Map();
    @track permissionData1 = [];
    @track permData =[];
    @track inv_Invstmnt_List = [];
    @track invData=[];
    @track fundData=[];
    @track conData=[];
    @track conDatas = []
    @track invstmntData=[];
    @track invstmntDatas=[];
    @track permCatData=[];
    @track permCatDatas=[];
    @track invFundData =[];
    @track comData=[];
    @track comDatas = [];
    invList = [];
    invstmtList = [];
    roleInvList = [];
    fndList = [];
    invSetIds = [];
    fundIds = [];
    investorIds = [];
    showSpinner = true;
    permissionTypeId = {};
    headerNames = [];
    @track contactsDataSet = [];
    pageSize = 50;
    @track pageNumber = 1;
    @track totalRecords = 0;
    @track totalPages = 0;
    @track isPrev = true;
    @track isNext = true;
    @track pageNumberSet = 1;
    @track totalRecordsSet = 0;
    @track totalPagesSet = 0;
    @track isPrevSet = true;
    @track isNextSet = true;
    @track tabConfigurationName = '';
    @track tabConfigurationList = [];
    @track isFundResult = false;
    @track isInvestorResult = false;
    @track isInvstmentResult = false;
    @track showSearchResults = false;
    rowMailStateSet = false;
    rowDocStateSet = false;
	@track tabWidgets = [];
    @track permAllData = [];
    @track isLoading;
    @track isSelect;
    @track contactrowDocState = false;
    @track contactrowMailState = false;
    @track permInt = 0;
    @track toRunDelete = 0;
    @track deleteList = [];
    @track totalPermCount;    
    @track isSaveBulkActionButtonDisable = false;
    @track isDisableSearchSave = true;
    @track isSearchDisabled = false;
    @track showSearch = false;
    @track searchButtonLabel;
    @track permType;
    @track permNames = [];
    @track showPopup = false;
    @track dynamicDeletePermissionCategories = [];
    @track masterInvestorsData;
    @track searchEnabledForName ='';
    @track width;
    @track bindIsScreenReadOnly;
    @track loggedInUser;
    @track loggedInUserAssignedPermissionSets;
    @track maxInvestorsLimit;
    @track contactDataOptions = [];
    @track ShowSaveModal = false;
    objApiName;
    @track searchInvestors = false;
    @track searchContacts = false;
    @track isSearchInvestor = false;
    @track onselect = false;
    @track prevclick ='';
    selectedButtonNamesArray = [];
    @track recCount = 0;
    @track invCount = 0;
    //To get default tab, header details (like Name, Id)
    processCompanyContactRecords =  processCompanyContactRecords.bind(this);
    processCompanyRelatedRecords = processCompanyRelatedRecords.bind(this);
    processCompanyInvestorRecords = processCompanyInvestorRecords.bind(this);
    enableOrDisableSaveButton = enableOrDisableSaveButton.bind(this);
    selections = selections.bind(this);
    toggleConRowPermission = toggleConRowPermission.bind(this);
    toggleIndPermission = toggleIndPermission.bind(this);
    toggleRowContactPermission = toggleRowContactPermission.bind(this);
    disableEnableButtons = disableEnableButtons.bind(this);
    disableEnableButtonsArray = disableEnableButtonsArray.bind(this);
    clearAll = clearAll.bind(this);
    deepClone = deepClone.bind(this);
   connectedCallback() {
        getUserDetailsData()
        .then(result => {
            this.loggedInUser = result;
            if(this.controllerData != undefined && this.loggedInUser != undefined &&  this.loggedInUserAssignedPermissionSets != undefined) { 
                this.bindIsScreenReadOnly = setScreenEnableOrDisable(this.controllerData, this.loggedInUser, this.loggedInUserAssignedPermissionSets);
            }
        })
        .catch(error => {
        });

        getPermissionSetAssigmentDetails()
        .then(result => {
            this.loggedInUserAssignedPermissionSets = result;
            if(this.controllerData != undefined && this.loggedInUser != undefined &&  this.loggedInUserAssignedPermissionSets != undefined) { 
                this.bindIsScreenReadOnly = setScreenEnableOrDisable(this.controllerData, this.loggedInUser, this.loggedInUserAssignedPermissionSets);
            }
           })
        .catch(error => {
        });

        //This is to Increase the Width of the Combobox DropDown on the search Popup ::Starts Here
        const inputAligncenter = document.createElement('style');
        inputAligncenter.innerText = '.slds-combobox_object-switcher .slds-combobox__input{ width: 20.5rem !important;}';
        document.body.appendChild(inputAligncenter);
        getMetadataDetails({ objName: this.objName })
        .then(resultT => {
            this.defTabName = resultT[0].Permission_Default_Tab__c;
            if(this.MainTab == undefined)
            this.MainTab = resultT[0].Permission_Default_Tab__c;
            this.contxtHdrFields = resultT[0].Context_Header_Fields__c;
            this.contxtHdrValDetails = resultT[0].Permission_Context_Header_Label_Fields__c;
            this.mainTbNames = (resultT[0].Permission_Tab_Full_Labels__c).split(';');
            this.iconName = resultT[0].Permission_Tab_Icons__c;
            this.mainTbNames = JSON.parse(resultT[0].Tab_API_Names__c);
           for(var k=0;k< this.mainTbNames.length;k++){
                this.mainAPITbNames.push(this.mainTbNames[0].value);
            }
            if (this.contxtHdrFields != undefined) {
                let subHdrDtls = this.contxtHdrFields.split(";");
                    if (subHdrDtls) {
                    subHdrDtls.forEach(e=>{
                        this.subHdrFields.push({
                            fldName: e,
                            fldVal: this.subHdrVal.get(e)
                        })
                    })
                }
                this.subHdrFields = this.subHdrFields.filter((obj, index, self) => index === self.findIndex((o) => o.fldName === obj.fldName && o.fldVal === obj.fldVal));
            }
           this.getObjectDetailsData();
        })
        .catch(errorT => {
        });
    }
    @track record;
    @track recordList=[];
    @track recordDatas=[];
    @track isRecordResult;
    @track recordOptions =[];
    @track filterRecordOptions = [];
    getObjectDetailsData() {
        getObjectDetails({ recordId: this.recordId, mainTab: this.MainTab, roleName: this.RoleName, objName: this.objName })
        .then(async data => 
        {           
          if(data) {
            this.recordDatas = [];
            if(this.objName == 'Company'){
                this.recordOptions = data;
                let conIds = [];
                for(let i=0;i<data.length;i++){
                    if(data[i].CT_PE__Contact__c != null && !conIds.includes(data[i].CT_PE__Contact__r.Id)){
                        conIds.push(data[i].CT_PE__Contact__r.Id);
                        this.recordDatas.push({
                            nameStr: data[i].CT_PE__Contact__r.Name+','+data[i].CT_PE__Contact__r.Contact_Id__c,
                            selected: true,
                            id: data[i].CT_PE__Contact__r.Id,
                            Name: data[i].CT_PE__Contact__r.Name
                        })
                    }
                }
            }
            else{
                this.record = data[0];
                
                this.recordOptions = [
                    {
                        record: this.record,
                        selected: true,
                        id: this.record.Id
                    }
                    ];
            }
            
            this.contxtHeaderValue = '';
            this.error = undefined;
            this.isRecordResult = true;
            
            this.contxtHeaderValue = '';
            this.filterRecordOptions = [...this.recordOptions];
            if(this.objName == 'Company'){
                if(this.recordOptions.find((e) => e.hasOwnProperty('CKA_ID__c')) != null){
                    this.recordOptions.forEach((i) => {
                        const contextValues = i.Name + ',' + i.CKA_ID__c;
                        this.contxtHeaderValue = contextValues;
                    });
                }
                else{
                    this.recordOptions.forEach((i) => {
                        const contextValues = i['CT_PE__Account__r'].Name + ',' + i['CT_PE__Account__r'].CKA_ID__c;
                        this.contxtHeaderValue = contextValues;
                    });
                }
            }
            else{
                this.filterRecordOptions.forEach((i) => {
                let contxtHeader = this.contxtHdrValDetails.split(';');
                if (contxtHeader) {
                        const contextValues = contxtHeader.map((cntxt) => i.record[cntxt]);
                            this.contxtHeaderValue = contextValues.join(', ');
                        }
                    });
                }
            if(this.objName == 'Company'){
            }else{
                this.recordOptions.forEach((i) => {
                    this.recordDatas.push({
                    nameStr: this.contxtHeaderValue,
                    selected: true,
                    id: i.record.Id,
                    Name: i.record.Name
                    })
                });
            }
            
        if(this.objName == 'Investor'){
           this.invData= [];
           this.invDatas= [];
           this.subHdrVal.set('Investor Company', this.record.CT_PE__Account__r.Name);
           this.investorOptions = Array.from(this.recordDatas).map(i => {
                let obj = { selected: true, investor: i }
                return obj;
           })
           this.filterInvestorOptions = this.investorOptions;
           this.filterInvestorOptions.forEach((i) => {
                this.invData.push({
                    nameStr: i.investor.nameStr,
                    selected: true,
                    id: i.investor.Id,
                    uniqueId: i.investor.Id + '-'+this.MainTab,
                    Name: i.investor.Name
                })
            })
        
            this.investorOptions.forEach((i) => {
                this.invDatas.push({
                    nameStr:  i.investor.nameStr,
                    selected: true,
                    id: i.investor.Id,
                    uniqueId: i.investor.Id + '-'+this.MainTab,
                    Name: i.investor.Name
                })
            })
           this.fltrDataMap.set('Investors' + '-' + this.RoleName + '-' + this.MainTab, this.invData);
           this.headerResultsMap.set('Investors' + '-' + this.RoleName + '-' + this.MainTab, this.invDatas); 
           this.investorOptions.forEach((i) => {
                this.contactString = i.investor.nameStr; 
           });
        }
        else if(this.objName == 'Contact' ){
          this.subHdrVal.set('Contact Company', this.record.Account.Name);
           this.contactOptions = Array.from(this.recordDatas).map(i => {
                let obj = { selected: true, contact: i }
                return obj;
           })
           this.filterContactOptions = this.contactOptions;
           this.conDatas= [];
           this.conData= [];
           this.filterContactOptions.forEach((i) => {
                this.conData.push({
                    nameStr: i.contact.nameStr,
                    selected: true,
                    id: i.contact.id,
                    uniqueId: i.contact.id + '-'+this.MainTab,
                    Name: i.contact.Name
                })
            })
            this.contactOptions.forEach((i) => {
                this.conDatas.push({
                    nameStr: i.contact.nameStr,
                    selected: true,
                    id: i.contact.id,
                    uniqueId: i.contact.id + '-'+this.MainTab,
                    Name: i.contact.Name
                })
            })
             this.contactOptions.forEach((i) => {
                this.contactString = i.contact.nameStr; 
           });
           this.fltrDataMap.set('Contacts' + '-' + this.RoleName + '-' + this.MainTab, this.conData);
           this.headerResultsMap.set('Contacts' + '-' + this.RoleName + '-' + this.MainTab, this.conDatas);
        }
        else if(this.objName == 'Fund'){
            this.fundData= [...this.recordDatas];
            this.fltrDataMap.set('Funds' + '-' + this.RoleName + '-' + this.MainTab, this.fundData);
            this.headerResultsMap.set('Funds' + '-' + this.RoleName + '-' + this.MainTab, this.fundData);
        }
        else if(this.objName == 'Company'){
           await this.processCompanyContactRecords();
        }
          }
        })
        .catch (errorTT => 
        {
         
        });
    }

    //To get the PageSize from the Custom Lable:::Page_Size_Internal_Permissions
    @wire(getCustomLabelData,{})
    customlabelType(result){
        if(result.data){
            this.pageSize = result.data;
        }
    }

    //To get the Permission Tab Config Names from Metadata
    @wire(getPermissionSubTypes, { mainTab: '$MainTab', roleName: '$RoleName'  })
    PermiType(result) {     
    if (result.data) {
        this.permInt = 0;
        this.toRunDelete = 0;
        this.tableData = [];
        this.controllerData = result.data;
        this.tabConfigurationName = '';
        this.tabConfigurationList = [];
       this.getRelatedRecordsDetailsData();     
        if (this.controllerData !== undefined) {
                this.tabWidgets = this.controllerData.tabWidgets;
                this.deleteTab = this.controllerData.deleteTab;
                this.isSelect = this.controllerData.isSelected;
                if (!this.deleteTab) {
                    const roleMatch = this.controllerData.tabWidgets.find(tab => tab.includes(this.RoleName));
                    if (roleMatch) {
                        this.tabConfigurationName = roleMatch;
                    }
                } else {
                    this.tabConfigurationList = [...this.controllerData.tabWidgets];
                    this.showData = false;
                }
            }
            if(this.loggedInUser != undefined && this.loggedInUserAssignedPermissionSets != undefined) {
                this.bindIsScreenReadOnly = setScreenEnableOrDisable(this.controllerData, this.loggedInUser, this.loggedInUserAssignedPermissionSets);
            }
        }
    }
    @track isSearchVisible = false;
    @track isSearchVisible2 = false;
    @track searchVisibleText;
    @track searchVisibleText2;
    @track InvSearchConfig2;
    @track InvSearchConfig; 
    @track permTypes = []; 
    @track permTypeSet = false;
    @track dynamicDataTableHeaders = new Map();
    getByValue(map, searchValue) {
        for (let [key, value] of map.entries()) {
            if (value === searchValue)
            return key;
        }
    }
    //Building the combox and its related data using the Perm tab configs metadata from above
    @wire(getPermConfigMDTDetails, {widget : '$tabWidgets'})
    headerDetails(result) {
        if (this.objName != 'Company') { 
            this.isSearchInvestor = false;
        }
        let subHeaderVals;
        let invToggData;
        let investmntToggleMap = new Map();
        let isFunds = true;
        let toggLabels;
        this.permVals =[];
let invToggLabels=[];
        this.filterPermCategoryOptions=[];
        this.permCatData=[];
        this.permCatDatas=[];
        if(result.data) {
             setTimeout(() => {
                this.subHdrData = [];
                this.headerVal = [];
                this.permAllData = result.data;
                if(this.deleteTab) {
                    for(let i = 0; i<result.data.length; i++) {
                        this.permVals.push({
                            selected: true,
                            nameStr: result.data[i].Sub_Tab__c,
                            id: i
                        })
                    }
                    this.filterPermCategoryOptions = this.permVals;
                    this.permCatData = [];
                    this.filterPermCategoryOptions.forEach((i) => {
                        this.permCatData.push({
                            nameStr: i.nameStr,
                            selected: i.selected,
                            id: i.id
                        })
                    })
                    this.permCatDatas = [];
                    this.filterPermCategoryOptions.forEach((i) => {
                        this.permCatDatas.push({
                            nameStr: i.nameStr,
                            selected: i.selected,
                            id: i.id
                        })
                    })
                this.fltrDataMap.set('Permission Categories'+'-'+this.RoleName+'-'+this.MainTab, this.permVals);
                this.headerResultsMap.set('Permission Categories'+'-'+this.RoleName+'-'+this.MainTab, this.permCatDatas);
                }
                result.data.forEach((i) => {
                if(this.RoleName == i.Sub_Tab__c )
                this.permType = i.Permission_Type__c;
                const permSelections = i.Permission_Selections__c.split(',');
                let permDoc = false;
                let permEmail = false;
                for(var m=0;m< permSelections.length;m++){
                    if(permSelections[m] === 'Document'){
                        permDoc = true;
                    }
                    if(permSelections[m] === 'Email'){
                        permEmail = true;
                    }
                }
                if(this.deleteTab){
                    var permissionHeaders = i.Permission_Main_Header__c.split(',');
                    this.dynamicDataTableHeaders.set( i.Sub_Tab__c  , permissionHeaders );
                    var params = [];
                    for(var m=0;m < permissionHeaders.length;m++){
                        params.push({permName :permissionHeaders[m], docCount : 0,mailCount : 0,permId : ''})
                    }
                    this.tableData.push({
                    Name: i.Sub_Tab__c,
                    permHeaders: params,
                    permissionDoc: permDoc,
                    permissionMail: permEmail,

                    })
                    this.subHdrData = [];
                    this.showSpinner = false;
                }
                isFunds = i.Is_Fund__c;
                subHeaderVals = i.Headers__c?.split(';');
                invToggData = i.Investment_Toggle__c?.split(';');
                const toggLabels = i.Toggle_Button_Labels__c?.split(';');
                const invToggLabels = toggLabels?.map(t => ({ Name: t })) || [];
                if (invToggData) {
                    invToggData.forEach((invT) => {
                      const key = `${invT.substring(0, invT.indexOf('_'))}-${this.RoleName}-${this.MainTab}`;
                      const value = invT.substring(invT.indexOf('_') + 1) === 'true';
                      investmntToggleMap.set(key, value);
                    });
                }
                let masterInvestorsDataT = this.masterInvestorsData;
                let splicedHeaders = i.Headers__c?.split(';');
                let headerSearchMap = new Map();
                for(let headerIndex = 0; headerIndex < i.Headers__c?.split(';').length ; headerIndex ++) { // con, inv
                    const headerElement = i.Headers__c?.split(';')[headerIndex];
                        let splicedRelatedObjectDynamicList = i.Related_Object_Dynamic_List__c?.split(';'); // Contact_ContactList;Contact_Investor_Set_Edit_Add   
                        headerSearchMap.set(headerElement,splicedRelatedObjectDynamicList[headerIndex]); // // Contacts , Contact_ContactList
                        
                } 
                let dynamictext;
                if(masterInvestorsDataT != undefined && headerSearchMap != undefined) 
                {
                    let key = this.getByValue(headerSearchMap, masterInvestorsDataT.MasterLabel);
                    let localIsSearch = key != undefined && key != '' ? true : false ;

                    if(localIsSearch) 
                    {
                        dynamictext = masterInvestorsDataT.searchText;

                    }
                }
                let index= 0;
                if(this.objName == 'Investor'){
                    this.searchContacts = true;
                    index = splicedHeaders.indexOf('Investors');
                    if (index > -1) {
                        splicedHeaders.splice(index, 1);
                    }
                }else if(this.objName == 'Company'){
                    index = 1;
                    }
                else{
                    index = splicedHeaders.indexOf('Contacts');
                    this.searchInvestors = true;
                    if (index > -1) {
                        splicedHeaders.splice(index, 1);
                    }
                }
                for(let Index = 0; Index < result.data.length; Index++) {
                    const element = result.data[Index];
                    let RelatedObjectDynamicList = element.Related_Object_Dynamic_List__c;
                    if(masterInvestorsDataT != undefined && element != null && element.Related_Object_Dynamic_List__c != null && element.Related_Object_Dynamic_List__c.length > 0  && RelatedObjectDynamicList.includes(masterInvestorsDataT.MasterLabel)) 
                    {
                        this.isSearchVisible = masterInvestorsDataT.isSearchVisible;
                        this.isSearchVisible2 = masterInvestorsDataT.isParentSearchVisible;
                        this.searchVisibleText = masterInvestorsDataT.searchText;
                        this.searchVisibleText2 = masterInvestorsDataT.parentsearchText;
                        this.InvSearchConfig = masterInvestorsDataT.SearchConfig;
                        this.InvSearchConfig2 = masterInvestorsDataT.parentSearchConfig;
                        break;
                    }
                }
                if(subHeaderVals) {
                    subHeaderVals.forEach((v) => {
                        this.RoleName =  this.deleteTab ? 'Set' : this.RoleName;   
                        if(this.objName == 'Company'){
                            let popupEnabled = (v != 'Contacts') ? this.isSearchVisible : this.isSearchVisible2;
                            let popupButtontext = (v != 'Contacts') ? this.searchVisibleText : this.searchVisibleText2;
                            this.subHdrData.push({
                                Id:v+'-'+this.RoleName+'-'+this.MainTab,
                                headerName: v,
                                search : '',
                                filterName: 'Filter '+v,
                                filterVar: 'filter'+v+'Options',
                                subVar: v+'-'+this.RoleName+'-'+this.MainTab+'1',
                                dtVar: v+'-'+this.RoleName+'-'+this.MainTab,
                                headerData: this.headerResultsMap.has(v+'-'+this.RoleName+'-'+this.MainTab) ? this.headerResultsMap.get(v+'-'+this.RoleName+'-'+this.MainTab) : null,
                                invTogg: investmntToggleMap.has(v+'-'+this.RoleName+'-'+this.MainTab) ? investmntToggleMap.get(v+'-'+this.RoleName+'-'+this.MainTab) : false,
                                isSearchVisible : popupEnabled,
                                searchVisibleText : popupButtontext,
                                buttonIdentifier : v + i.Id
                            })
                        }else{
                            this.subHdrData.push({
                                Id:v+'-'+this.RoleName+'-'+this.MainTab,
                                headerName: v,
                                search : '',
                                filterName: 'Filter '+v,
                                filterVar: 'filter'+v+'Options',
                                subVar: v+'-'+this.RoleName+'-'+this.MainTab+'1',
                                dtVar: v+'-'+this.RoleName+'-'+this.MainTab,
                                headerData: this.headerResultsMap.has(v+'-'+this.RoleName+'-'+this.MainTab) ? this.headerResultsMap.get(v+'-'+this.RoleName+'-'+this.MainTab) : null,
                                invTogg: investmntToggleMap.has(v+'-'+this.RoleName+'-'+this.MainTab) ? investmntToggleMap.get(v+'-'+this.RoleName+'-'+this.MainTab) : false,
                                isSearchVisible : splicedHeaders.includes(v) ? this.isSearchVisible : false,
                                searchVisibleText : splicedHeaders.includes(v) ? this.searchVisibleText : '',
                                buttonIdentifier : v                 
                        });
                    }
                    })
                    }
                this.headerVal.push({
                    Id: i.Id,
                    tabNm: i.Sub_Tab__c,
                    subHdr: this.subHdrData,
                    size: 12/(this.subHdrData.length),
                    invstTogg : i.Investment_Toggle_Needed__c,
                    toggLabel: invToggLabels,
                    isLoading: false
                
                });
                for(let h of this.headerVal){
                    for(let s of h.subHdr){
                        console.log('SH data::', JSON.parse(JSON.stringify(s.headerData)) );
                    }
                }
                this.subHdrData = [];
                this.permVals = [];
                this.showSpinner = false;
                console.log('headerMap ::', this.headerResultsMap.entries());
                
                this.buildPermissionData();
            })
            if(this.deleteTab) {
                this.headerVal = this.headerVal.filter(obj => obj.tabNm === 'Set');
            }
            if(this.deleteTab){  
                this.showSpinner = true;
                this.permissionDataMap = new Map();
                this.permList = [];
                this.permMainList = [];
                this.DeletebuildPermissionData();  
            } 
            },6000);
        }  
    }
    @track recordList;
    @track allrecordList;
    @track filterRecordOptionsList;
    getRelatedRecordsDetailsData() {
        getRelatedRecordsDetails({ recordId: this.recordId, roleName : this.RoleName, mainTab : this.MainTab ,objName : this.objName})
        .then(async (data) => {
            if (data) {
                this.invAccNames = '';
                if(data.DeletePermissionsCategoryMapping != undefined && data.DeletePermissionsCategoryMapping != '') {
                    this.dynamicDeletePermissionCategories = data.DeletePermissionsCategoryMapping?.split(";");
                }
                this.masterInvestorsData = data;
                if(data.isSearchVisible) {
                    this.showSearch = true;
                    this.searchButtonLabel = data.searchText;
                }
                if(data.isSearchVisible2){
                    this.showSearch = true;
                    this.searchButtonLabel2 = data.searchText2;
                }
                if(data.recordsList != undefined){
                    if (this.objName == 'Contact') {
                        this.isInvestorResult = data.isWhole;
                        this.investorOptions = Array.from(data.recordsList).map(i => {
                            let obj = { selected: true, investor: i }
                            this.investorIds.push(i.Id);
                                if(i.CT_PE__Account__c != null && !this.invAccNames.includes(i.CT_PE__Account__r.Name)) {                
                                    this.invAccNames = this.invAccNames ? this.invAccNames + '; ' + i.CT_PE__Account__r.Name + ', ' + i.IRIS_ID__c : i.CT_PE__Account__r.Name + ', ' + i.IRIS_ID__c;
                                }
                                
                            return obj;
                        });
                        this.subHdrVal.set('Investor Company', this.invAccNames);
                    }
                    if (this.objName == 'Investor') {
                        this.isContactResult = data.isWhole;
                        this.contactOptions = Array.from(data.recordsList).map(i => {
                            let obj = { selected:true, contact: i }
                            this.investorIds.push(i.Id);
                            
                            if(i.Account != null && !this.invAccNames.includes(i.Account.Name)) {         
                                this.invAccNames = this.invAccNames ? this.invAccNames + '; ' + i.Account.Name + ', ' + i.Contact_Id__c :i.Account.Name +  ', ' + i.Contact_Id__c;
                            }
                            this.subHdrVal.set('Contact Company', this.invAccNames);
                            return obj;
                        });
                    }
                    if (this.objName == 'Company') {

                        await this.processCompanyRelatedRecords(data);
                        console.log('this.investorIds'+this.investorIds);
                    }
                }
                var AllInvOptions = [];
                if(data.allRecordsList != undefined){
                    AllInvOptions = Array.from(data.allRecordsList).map(i => {
                        let obj;
                        if (this.objName == 'Contact' ) {
                            obj = { selected: true, investor: i }
                        } else if (this.objName == 'Investor') {
                            obj = { selected: this.isSelect, contact: i }
                        }
                        else if(this.objName == 'Company'){
                            obj = { selected: true, investor: i.CT_PE__Account_Vehicle__r }
                        }
                        return obj;
                    });
                }
                this.subHdrFields = [];
                if (this.objName == 'Contact' || this.objName == 'Company') {
                this.filterInvestorOptions = [...AllInvOptions];
                } else if (this.objName == 'Investor') {
                this.filterContactOptions = [...AllInvOptions];
                }
                this.subHdrFields = [];
                if(this.contxtHdrFields != undefined) {
                    let subHdrDtls = this.contxtHdrFields.split(';');
                    if(subHdrDtls) {
                        subHdrDtls.forEach((fld) => {
                            this.subHdrFields.push({
                                fldName: fld,
                                fldVal: this.subHdrVal.get(fld)
                            })
                        })
                    }
                }
                if (this.objName == 'Contact') {
                    this.invData = [];
                    this.invDatas = [];
                    this.filterInvestorOptions.forEach((i) => {
                        this.invData.push({
                            nameStr: i.investor.Name+', '+i.investor.IRIS_ID__c,
                            selected: i.selected,
                            id: i.investor.Id,
                            uniqueId: i.investor.Id + '-'+this.MainTab,
                            Name: i.investor.Name
                        })
                    })
                    this.investorOptions.forEach((i) => {
                        this.invDatas.push({
                            nameStr: i.investor.Name+', '+i.investor.IRIS_ID__c,
                            selected: true,
                            id: i.investor.Id,
                            uniqueId: i.investor.Id + '-'+this.MainTab,
                            Name: i.investor.Name
                        })
                    })                   
                    this.fltrDataMap.set('Investors'+'-'+this.RoleName+'-'+this.MainTab, this.invData);
                    this.headerResultsMap.set('Investors'+'-'+this.RoleName+'-'+this.MainTab, this.invDatas);
                } 
                 if (this.objName == 'Investor') {
                    this.conDatas = [];
                    this.conData = [];
                    for(var m=0;m<this.contactOptions.length;m++){
                        this.filterContactOptions.forEach((i) => {
                            if(i.contact.Id == this.contactOptions[m].contact.Id){
                                i.selected = true;
                            }
                        });
                    }
                    this.filterContactOptions.forEach((i) => {
                        this.conData.push({
                            nameStr: i.contact.Name+', '+i.contact.Contact_Id__c,
                            selected: i.selected,
                            id: i.contact.Id,
                            uniqueId: i.contact.Id + '-'+this.MainTab,
                            Name: i.contact.Name
                        })
                    })
                
                    this.contactOptions.forEach((i) => {
                        this.conDatas.push({
                            nameStr: i.contact.Name+', '+i.contact.Contact_Id__c,
                            selected: true,
                            id: i.contact.Id,
                            uniqueId: i.contact.Id + '-'+this.MainTab,
                            Name: i.contact.Name
                        })
                    })     
                    this.fltrDataMap.set('Contacts'+'-'+this.RoleName+'-'+this.MainTab, this.conData);
                    this.headerResultsMap.set('Contacts'+'-'+this.RoleName+'-'+this.MainTab, this.conDatas);
                }
                if(this.objName == 'Company'){
                    this.processCompanyInvestorRecords();
                }
                this.loadPermissionData();            
            }
        });

    }
    // //To get the Investments Data by passing the relevant dynamic query metadata Name
    getInvestments() {
        this.invstmntOptions=[];
        this.filterInvestmentOptions=[];
        getInvestmentDetails({ ContactID: this.recordId, roleName : this.RoleName, mainTab : this.MainTab ,objName : this.objName,investorsList: this.investorIds, fundsList: this.fundIds })
            .then((result) => {
                this.isInvstmentResult = result.isWhole;
                result.InvestmentList.forEach(i => {
                    let obj = { selected: this.isSelect, invstmnt: i }
                    this.invstmntOptions.push(obj);
                });
                var AllInvOptions = Array.from(result.AllInvestmentsList).map(i => {
                let obj = { selected: this.isSelect, invstmnt: i }
                    return obj;
                });               
                this.invstmntData = [];
                this.invstmntDatas = [];              
                this.filterInvestmentOptions = [...AllInvOptions];                
                this.filterInvestmentOptions.forEach((i) => {
                    this.invstmntData.push({
                        nameStr: (i.invstmnt.CT_PE__Account_Vehicle__c !== undefined) ? i.invstmnt.Name+', '+i.invstmnt.CT_PE__Account_Vehicle__r.Name : i.invstmnt.Name,
                        selected: this.isSelect,
                        id: i.invstmnt.Id,
                        uniqueId: i.invstmnt.Id + '-'+this.MainTab,
                        Name: i.invstmnt.Name
                    })
                })
                this.invstmntOptions.forEach((i) => {
                    this.invstmntDatas.push({
                        nameStr: (i.invstmnt.CT_PE__Account_Vehicle__c !== undefined) ? i.invstmnt.Name+', '+i.invstmnt.CT_PE__Account_Vehicle__r.Name : i.invstmnt.Name,
                        selected: this.isSelect,
                        id: i.invstmnt.Id,
                        uniqueId: i.invstmnt.Id + '-'+this.MainTab,
                        Name: i.invstmnt.Name
                    })    
                })
                this.fltrDataMap.set('Investments'+'-'+this.RoleName+'-'+this.MainTab, this.invstmntData);               
                this.headerResultsMap.set('Investments'+'-'+this.RoleName+'-'+this.MainTab, this.invstmntDatas);
                this.handleInvestmentToggle('Investments');
                this.isInvestment = true;
                this.buildPermissionData();
            })
            .catch((error) => {
                this.error = error;
            });
    }

    //Triggered when Load Permissions button is clicked
    loadPermissionData() {
        if (this.fundOptions.length && this.investorOptions.length && this.contact) {
            if(!this.buildPermissionDataExecuted){
              this.buildPermissionDataExecuted = true;
                 setTimeout(() => {
                    this.buildPermissionData();
                },2000);
            }
        }
    }
    //To build the Permission Data when Load Permission button is clicked 
    //To form the data for Delete Permissions Popup
    @track sourceData = [];
    @track permList = [];
    @track permMainList = [];
    @track conPerData = []
    buildPermissionData() {
        if(!this.deleteTab)
        this.showSpinner = true;
        let invDataMap = {};
        this.inv_Invstmnt_List = [];
        
        if(!this.isInvestment) {
            this.filterInvestorOptions.forEach(i => {
                if(i.selected){
                this.invList.push(i.investor.Id);
                }
            });
           this.inv_Invstmnt_List = this.filterInvestorOptions;
        }
        else if(this.isInvestment){
            this.filterInvestmentOptions.forEach(i => {
                if(i.selected){
                this.invstmtList.push(i.invstmnt.Id);
                }
            });
            this.inv_Invstmnt_List = this.filterInvestmentOptions;
        }
        var conOptions = [];
        if(this.objName == 'Investor'){
            conOptions = this.inv_Invstmnt_List;
        }
        var contactList = [];
        if(this.deleteTab){
            if(this.objName == 'Investor'){
                    var contactList = this.filterContactOptions;
                    this.contactDataOptions = [];
                    for(var m=0;m<contactList.length;m++){
                        if(contactList[m].selected == true)
                        this.contactDataOptions.push({
                        Id: contactList[m].contact.Id,
                        Name : contactList[m].contact.Name,
                        contactrowDocState : false,
                        selected : contactList[m].selected,
                        contactrowMailState : false});
                    }
                    this.inv_Invstmnt_List = this.contactDataOptions;
                }
                this.contactDataOptions = conOptions;
        }
        else{ if(this.objName == 'Investor'){      
            var contactList = this.headerResultsMap.get('Contacts'+'-'+this.RoleName+'-'+this.MainTab);
            this.contactDataOptions = [];
            if(contactList != undefined){
                for(var m=0;m<contactList.length;m++){
                    if(contactList[m].selected == true)
                    this.contactDataOptions.push({
                    Id: contactList[m].id,
                    uniqueId : contactList[m].uniqueId,
                    Name : contactList[m].nameStr,
                    contactrowDocState : false,
                    selected : contactList[m].selected,
                    contactrowMailState : false});
                }
                this.inv_Invstmnt_List = this.contactDataOptions;
            }       
        }
        this.contactDataOptions = conOptions;
    }
       if(this.objName == 'Company' || this.objName == 'Contact'){
            var contactList = this.headerResultsMap.get('Contacts'+'-'+this.RoleName+'-'+this.MainTab);
            this.contactDataOptions = [];
            if(contactList != undefined){
                for(var m=0;m<contactList.length;m++){
                    if(contactList[m].selected == true)
                    this.contactDataOptions.push({
                                    Id: contactList[m].id,
                                    uniqueId : contactList[m].uniqueId,
                                    Name : contactList[m].nameStr,
                                    contactrowDocState : false,
                                    selected : contactList[m].selected,
                                    contactrowMailState : false});
                                }
            }       
        }
        console.log('this.tabConfigurationName'+this.tabConfigurationName);
        getRolePermissionsInvFund({ contactId: this.recordId, objectName : this.objName,tabName : this.tabConfigurationName })
            .then((result) => {
                this.isShow = true;
                this.permissionData = [];
                this.sourceData = [];
                this.permData = [];
                this.conPerData = [];
                this.permissionSubHeader= [];
                if(result.CustomData == undefined){
                    return;
                }
                var permHeader = result.CustomData.Permission_Sub_Header__c.split(',');
                for(var m=0;m< permHeader.length;m++){
                    if(permHeader[m].includes('Investor') && this.isInvestment){
                        this.permissionSubHeader.push('Investments');
                    }
                    else{
                        this.permissionSubHeader.push(permHeader[m]);
                    }
                }
                this.isFund = result.CustomData.Is_Fund__c;
                this.permissionSubHeaders = [];
                 this.permissionMainHeader = [];
                 for(var per=0;per < result.CustomData.Permission_Main_Header__c.split(',').length;per++){
                     this.permissionMainHeader.push(result.CustomData.Permission_Main_Header__c.split(',')[per]);
                     this.permissionSubHeaders.push({Name:result.CustomData.Permission_Main_Header__c.split(',')[per],mailValue:false,docValue:false});
                 }
                 var delpermTypes = result.CustomData.Permission_Type__c.split(';');
                 for(var m=0;m<delpermTypes.length;m++){
                     this.permList.push(delpermTypes[m])
                 }
                 for(var m=0;m<this.permissionMainHeader.length;m++){
                     this.permMainList.push(this.permissionMainHeader[m])
                 }
                this.buildPermTypes(this.permType.split(';'),this.permissionMainHeader);
                var permissionAuths = result.CustomData.Permission_Selections__c.split(',');
                this.permissionAuthDoc = false;
                this.permissionAuthEmail = false;
                for(var m=0;m< permissionAuths.length;m++){
                    if(permissionAuths[m] == 'Document'){
                        this.permissionAuthDoc = true;
                    }
                    if(permissionAuths[m] == 'Email'){
                        this.permissionAuthEmail = true;
                    }
                }
                var perms = [];
                if(!this.isFund){ 
                         result.permissionList.forEach(permSF => {

                                let key = permSF.CT_PE__Account_Vehicle__c+'-'+permSF.CT_PE__Permission_Type__r.Name +'-'+ permSF.CT_PE__Contact__c;
                                if(this.objName == 'Investor'){
                                    key = permSF.CT_PE__Contact__c+'-'+permSF.CT_PE__Permission_Type__r.Name +'-'+ permSF.CT_PE__Account_Vehicle__c;
                                }
                                if(this.isInvestment && permSF.CT_PE__Investment__c != undefined &&  permSF.CT_PE__Permission_Type__c != undefined) {
                                    key = permSF.CT_PE__Investment__c+'-'+permSF.CT_PE__Permission_Type__r.Name +'-'+ permSF.CT_PE__Contact__c;
                                    if(this.objName == 'Investor'){
                                        key = permSF.CT_PE__Contact__c+'-'+permSF.CT_PE__Permission_Type__r.Name +'-'+ permSF.CT_PE__Investment__c;
                                    }
                                }  
                                invDataMap[key] = permSF;
                            }); 

                       this.contactDataOptions.forEach(cons =>{
                           var permsubs = [];
                           var con = cons;
                           if(this.objName == 'Investor'){
                               con = cons.investor;
                               con.Id = con.id;
                           }
                           for(var z=0;z<this.permissionSubHeaders.length;z++){
                               var childPermSub = {docval: false,mailval :false,docId : '',mailId:'',permName: this.permissionSubHeaders[z].Name, contacId : con.Id +'_'+this.permissionSubHeaders[z].Name}
                               
                               permsubs.push(childPermSub);
                           }
                           let conPerm = {
                                           permissionData : [],
                                           rowDocState : false,
                                           rowMailState : false,
                                           condocId : 'newcon-'+Date.now()+Math.floor(Math.random() * 10000),
                                           contact :  con,
                                           permissionSubHeaders : permsubs
                                         }
                        var permissionDataList = [];
                       this.inv_Invstmnt_List.forEach(inv => {  
                        var invs = inv.investor;
                        if(this.isInvestment){
                            invs = inv.invstmnt;
                        }
                        if(this.objName == 'Investor'){
                            invs = inv;
                        }                 
                        if(inv.selected) {
                            
                            let newPerm = {
                                        childPermissions : [],
                                        rowDocState: false,
                                        rowMailState: false,
                                        
                                    }
                            var childPermissions= [];
                            for(var per=0;per < this.permissionSubHeaders.length;per++){
                                let PKey = '';
                                var invIds = '';
                                var InvNames = '';
                                var invField = '';
                                
                                if(!this.isInvestment){
                                     PKey = invs.Id+'-'+this.permissionSubHeaders[per].Name + '-'+con.Id;
                                     invIds = invs.Id;
                                     InvNames = invs.Name;
                                     invField = 'CT_PE__Account_Vehicle__c';
                                }
                                else{
                                     PKey = invs.Id+'-'+this.permissionSubHeaders[per].Name+ '-'+con.Id;
                                     invIds = invs.Id;
                                     InvNames = invs.Name;
                                     invField = 'CT_PE__Investment__c';
                                }
                                
                                var childPerm = {docValue: false,mailValue :false,docId : '',mailId:'',permName: this.permissionSubHeaders[per].Name}
                                
                                let apPerm = invDataMap[PKey] ? invDataMap[PKey] : {CT_PE__Status__c:'Inactive',Id:'new-'+Date.now()+Math.floor(Math.random() * 10000)};
                             
                                if (apPerm) {
                                    childPerm.docId = apPerm.Id;
                                    if(this.permissionAuthDoc){
                                        childPerm.docValue = apPerm.CT_PE__Status__c == 'Active';
                                    }
                                    if(this.permissionAuthEmail){
                                        childPerm.mailValue = apPerm.Alert_on_Mailing__c;
                                        if(childPerm.mailValue != true){
                                            childPerm.mailValue = false;
                                        }
                                    }
                                    if(this.permissionDataMap.get(this.deleteRoleName + '-' + childPerm.permName) != undefined)
                                    perms = this.permissionDataMap.get(this.deleteRoleName + '-' + childPerm.permName)

                                    perms.push({permId : apPerm.Id,mailValue : childPerm.mailValue,docValue : childPerm.docValue,permName: childPerm.permName,uniqueKeyValue : invIds,uniqueKeyLabel : InvNames,uniqueKeyField : invField})
                                    this.permissionDataMap.set(this.deleteRoleName + '-' + childPerm.permName,perms);
                                }
                                childPermissions.push(childPerm);

                            }
                            newPerm.childPermissions = childPermissions;
                            if(this.isInvestment) {
                                newPerm.investor = invs.Name + ','+ invs.CT_PE__Account_Vehicle__r.Name + ' - '+ invs.CT_PE__Fund_Vehicle__r.Name;
                                newPerm.investorId = invs.CT_PE__Account_Vehicle__c;
                                newPerm.fundId = invs.CT_PE__Fund_Vehicle__c;

                                newPerm.investmentId = inv.invstmnt.Id;
                                
                            }
                            else if(!this.isInvestment){
                               if(this.objName == 'Investor'){
                                   newPerm.investor = invs.Name;
                               }
                               else{
                                   newPerm.investor = invs.Name+','+invs.IRIS_ID__c;
                               }
                               if(this.objName != 'Investor')
                               newPerm.account = invs.CT_PE__Account__c;
                               newPerm.investorId = invs.Id;
                            }
                            this.permissionData.push(newPerm);
                            permissionDataList.push(newPerm);
                        }
                    });
                        conPerm.permissionData = permissionDataList;
                        this.conPerData.push(conPerm)
                        this.permData.push(conPerm);
                       });
                    this.permCount = this.permissionData.length-1;  
                    this.totalRecords  = 0;                
                    	 if(this.permData != undefined) {
                         for (let i = 0; i < this.permData.length; i++) {
                            this.totalRecords += this.permData[i].permissionData.length;
                        }

                        this.totalPages = Math.ceil(this.totalRecords / this.pageSize);
                         }
                    this.getRolePermRecords();
                    this.sourceData = this.deepClone(this.permData);
                }
                else{ 
                    result.permissionList.forEach(permSF => {
                    let key = permSF.CT_PE__Account_Vehicle__c+'-'+permSF.CT_PE_Fund_Vehicle__c+'-'+permSF.CT_PE__Permission_Type__r.Name;
                    invDataMap[key] = permSF;
                    });
                  
                    this.filterFundOptions.forEach(fn => {
                        if(fn.selected){
                            this.filterInvestorOptions.forEach(inv => {
                                if(inv.selected) {
                                let newPerm = {
                                        fund: fn.fund.Name,
                                        investor: inv.investor.Name,
                                        fundId:fn.fund.Id,
                                        investorId:inv.investor.id,
                                        childPermissions : [],
                                        rowDocState: false,
                                        rowMailState: false,
                                    }
                                var childPermissions= [];
                                var checkActive = false;
                                for(var per=0;per < this.permissionSubHeaders.length;per++){
                                    let PKey = inv.investor.id+'-'+fn.fund.Id+'-'+this.permissionSubHeaders[per].Name;
                                    
                                    var childPerm = {docValue: false,mailValue :false,docId : '',mailId:'',permName: this.permissionSubHeaders[per].Name}
                                    let apPerm = invDataMap[PKey] ? invDataMap[PKey] : {CT_PE__Status__c:'Inactive',Id:'new-'+Date.now()+Math.floor(Math.random() * 10000)};
                                 
                                    if (apPerm) {
                                        childPerm.docId = apPerm.Id;
                                        if(this.permissionAuthDoc){
                                            childPerm.docValue = apPerm.CT_PE__Status__c == 'Active';
                                            if(childPerm.docValue == true)
                                            checkActive = true;
                                        }
                                        if(this.permissionAuthEmail){
                                            childPerm.mailValue = apPerm.Alert_on_Mailing__c;
                                            if(childPerm.mailValue == true){
                                            checkActive = true;
                                            }
                                            else{
                                                childPerm.mailValue = false;
                                            }
                                        }
                                        if(!apPerm.Id.includes('new')){
                                            perms.push({permId : apPerm.Id,mailValue : childPerm.mailValue,docValue : childPerm.docValue,permName: childPerm.permName,uniqueKeyValue : fn.fund.Id+';'+inv.investor.id,uniqueKeyLabel : fn.fund.Name+';'+inv.investor.Name,uniqueKeyField : 'CT_PE_Fund_Vehicle__c;CT_PE__Account_Vehicle__c'})
                                         
                                            this.permissionDataMap.set(this.deleteRoleName + '-' + childPerm.permName,perms);
                                        }
                                    }
                                    
                                    childPermissions.push(childPerm);
                                }
                                newPerm.childPermissions = childPermissions;
                                console.log('result.CustomData.Check_Active_Status__c'+result.CustomData.Check_Active_Status__c);
                                if(result.CustomData.Check_Active_Status__c == false || (result.CustomData.Check_Active_Status__c == true && checkActive == true)){
                                    this.permissionData.push(newPerm);
                                    this.permData.push(newPerm);
                                    console.log('this.permData1224'+this.permData);
                                }

                                }
                            });
                        }
                    });    
                }
                for(var k=0;k<this.tableData.length;k++){
                        for(var per=0;per< this.tableData[k].permHeaders.length;per++){
                            if(this.permissionDataMap.get(this.tableData[k].Name + '-' + this.tableData[k].permHeaders[per].permName)){
                                var DataList = this.permissionDataMap.get(this.tableData[k].Name + '-' + this.tableData[k].permHeaders[per].permName);
                                this.tableData[k].permHeaders[per].docCount = 0
                                this.tableData[k].permHeaders[per].mailCount = 0;
                                for(var n=0;n<DataList.length;n++){
                                    if(DataList[n].permName == this.tableData[k].permHeaders[per].permName){
                                        if(DataList[n].docValue)
                                        this.tableData[k].permHeaders[per].docCount = this.tableData[k].permHeaders[per].docCount + 1;

                                        if(DataList[n].mailValue)
                                        this.tableData[k].permHeaders[per].mailCount = this.tableData[k].permHeaders[per].mailCount + 1;
        
                                    }
                                }
                            }

                        }

                    }
                    var count = 0;
                    for (var k = 0; k < this.tableData.length; k++) {
                            for (var i = 0; i < this.tableData[k].permHeaders.length; i++) {
                                if(this.tableData[k].permHeaders[i].docCount > 0){
                                    count += this.tableData[k].permHeaders[i].docCount;
                                }
                                else if(this.tableData[k].permHeaders[i].mailCount > 0){
                                    count += this.tableData[k].permHeaders[i].mailCount;
                                }
                            }
                    }
                    this.totalPermCount = count;
                this.selections();
                this.sourceData = this.deepClone(this.permData);
                 
            })
            .catch((error) => {
            })
           .finally(() => {
                    if(!this.deleteTab)
                    this.showSpinner = false;
                    this.hasDataChanged = true;
                    this.hasDataChanged = this.enableOrDisableSaveButton(this.sourceData,this.permData);
                    this.hasDataChanged = !this.hasDataChanged;
            });
    }

    //This Method is to get the PermissionTypes and PermissionNames
    buildPermTypes(types,permNames){
        getPermissionTypes({names:permNames,types:types})
        .then( result => {
            this.permTypes = [];
            this.permissionMainHeader = [];
            for(var k=0;k<types.length;k++){
            Object.keys(result.permTypesMap).forEach( pt => {
                
                    if(types[k] == pt){
                        this.permTypes.push({
                            name:pt,
                            size: result.permTypesMap[pt].length
                        });
                        this.permissionMainHeader = [...this.permissionMainHeader,...result.permTypesMap[pt] ];
                    }
                
            });
                }
            this.permTypeSet = this.permTypes.length > 1;
            this.permissionTypeId = result.permIdMap;
            const headerLength = this.permissionMainHeader.length;
            this.width = `width: ${Math.floor(70 / headerLength)}%;`; 
        })
        .catch(err => console.log('buildPermTypes err', err))
    }
    
    @track deleteRoleName = '';
    //To get the Whole Permission Data when we click on the Delete Tab
    DeletebuildPermissionData(){
        if(this.permAllData[this.toRunDelete] != undefined){
            this.deleteRoleName = this.permAllData[this.toRunDelete].Sub_Tab__c; 
            const permSelections = this.permAllData[this.toRunDelete].Permission_Selections__c.split(',');
            let permDoc = false;
            let permEmail = false;
            
            for(var m=0;m< permSelections.length;m++){
            if(permSelections[m] === 'Document'){
                permDoc = true;
            }
            if(permSelections[m] === 'Email'){
                permEmail = true;
            }
            }
            if(this.deleteTab){
                var permissionHeaders = this.permAllData[this.toRunDelete].Permission_Main_Header__c.split(',');
                var params = [];
                for(var m=0;m < permissionHeaders.length;m++){
                    params.push({permName :permissionHeaders[m], docCount : 0,mailCount : 0,permId : '' })
                }  
                for(var n=0;n<this.tabConfigurationList.length;n++){
                    if(this.tabConfigurationList[n].includes(this.permAllData[this.toRunDelete].Sub_Tab__c))
                    this.tabConfigurationName = this.tabConfigurationList[n];
                }
                 getRelatedRecordsDetails({ recordId: this.recordId, roleName : this.permAllData[this.toRunDelete].Sub_Tab__c, mainTab : this.MainTab ,objName : this.objName})
        .then((data) => {
            if (data) {
                this.masterInvestorsData = data;
                if(data.recordsList != undefined){
                    if (this.objName == 'Contact') {
						this.investorOptions = Array.from(data.recordsList).map(i => {
						let obj = { selected: true, investor: i }
						return obj;
                });
                }
                if (this.objName == 'Investor') {
					this.contactOptions = Array.from(data.recordsList).map(i => {
						let obj = { selected:true, contact: i }
						return obj;
					});
                }
                }
                var AllInvOptions = [];
                if(data.recordsList != undefined){
                    AllInvOptions = Array.from(data.recordsList).map(i => {
                        let obj;
                        if (this.objName == 'Contact') {
                            obj = { selected: true, investor: i }
                        } else if (this.objName == 'Investor') {
                            obj = { selected: true, contact: i }
                        }
                    return obj;
                });
                }
                
                if (this.objName == 'Contact') {
                    this.filterInvestorOptions = [...AllInvOptions];
                } else if (this.objName == 'Investor') {
                    this.filterContactOptions = [...AllInvOptions];
                    this.filterContactOptionsNew = [...AllInvOptions];
                    
                }
                this.showSpinner = true;
                this.buildPermissionData();        
            }
        });                                                                                     
            }
        }
        else{
            this.showSpinner = false;
        }    
    }

    //Called when Review and Save Button is clicked
    //Gets Perm Data in Delete Selective button based on the selections
    //Opens up the Popup Modal      
    handleReviewAndSave(){
        if( this.deleteAll != 'brand'){
            let fundIds=[];
            let invIds=[];
            var fnIdsStr = '';
            var invIdsStr = '';
            var permCatStr= '';
            this.permCat =[];        
            this.invFundData =[];
            this.fltrQuery ='';
            if(this.isInvestment) {
                this.filterInvestmentOptions.forEach(inv => {
                if(inv.selected) 
                    {
                        invIds.push(inv.invstmnt.Id);
                    }
                });
            } 
            else {
               if(this.objName == 'Investor'){
                this.filterContactOptionsNew.forEach(inv => {
                        if(inv.selected) {
                            invIds.push(inv.contact.Id);
                        }
                        invIdsStr = "'" + invIds.join("','") + "'";
                        invIdsStr = "(" + invIdsStr + ")";
                    })
                }else {
                this.filterInvestorOptions.forEach(inv => {
                    if(inv.selected) {
                        invIds.push(inv.investor.Id);
                    }
                    invIdsStr = "'" + invIds.join("','") + "'";
                    invIdsStr = "(" + invIdsStr + ")";
                })
                this.filterFundOptions.forEach(fn => {
                    if(fn.selected){
                        fundIds.push(fn.fund.Id);
                    }                
                    fnIdsStr = "'" + fundIds.join("','") + "'";
                    fnIdsStr = "(" + fnIdsStr + ")";
                })
            }
        }
        
            this.filterPermCategoryOptions.forEach(pc => {
                if(pc.selected) {
                    this.permCat.push(pc.nameStr); 
                }            
                permCatStr = "'" + this.permCat.join("','") + "'";
                permCatStr = "(" + permCatStr + ")";
            });
            if(this.permCat.length <= 0) {
                this.showErrorToast('Please select at least One Permission Category.'); 
                return;
            }

            if(invIds.length <= 0) { 
                if(this.objName == 'Investor'){
                    this.showErrorToast('Please select at least One Contact.'); 
                }else{
                    this.showErrorToast('Please select at least One Investor.'); 
                }
                return;
            }
            
            var st = '\'Active\'';
            var conId = '\'' + this.recordId + '\'';
            const objApiName = this.objName === 'Investor' ?  'CT_PE__Account_Vehicle__c' : 'CT_PE__Contact__c';
            let concatenateQuery = ` ${objApiName} = ${conId} AND CT_PE__Status__c = ${st} `;
            let appendQueries = [];
            let dynamicPermissionCategories = this.dynamicDeletePermissionCategories;
            const resultMap = new Map();
            for (const pair of dynamicPermissionCategories) {
                const [key, value] = pair.split(':');
                resultMap.set(key, value);
            }

            let finalDynamicQuery = '';
            for(let Index = 0; Index < this.permCat.length; Index ++) {
                const selectedPermissionCategory = this.permCat[Index]; // Set

                let tableRowHeaders = setBuildQueryForPermisionTypes(this.dynamicDataTableHeaders, selectedPermissionCategory);
                if(invIdsStr != '') {
                    let query;
                let query1 = ` ${tableRowHeaders}  AND CT_PE__Permission_Type__r.Type__c in ('Internal Set','Role') `;         
                let query2 = ` ${tableRowHeaders}  AND CT_PE__Permission_Type__r.Type__c in ('Role, No Fund') `;          
                if(invIdsStr != '' && this.objName === 'Investor') {
                    if(selectedPermissionCategory == 'Set'){
                        query = ` ${query1} AND (CT_PE__Contact__c in  ${invIdsStr} )`;
                    }else if(selectedPermissionCategory == 'Solicitations Portal'){
                        query = ` ${query2} AND (CT_PE__Contact__c in  ${invIdsStr} )`;
                    }
                }else if(invIdsStr != '' && this.objName === 'Contact'){
                        if(selectedPermissionCategory == 'Set'){
                            query = ` ${query1} AND (CT_PE__Account_Vehicle__c in  ${invIdsStr} )`;
                        }else if(selectedPermissionCategory == 'Solicitations Portal'){
                            query = ` ${query2} AND (CT_PE__Account_Vehicle__c in  ${invIdsStr} )`;
                        }
                    }        
                
                appendQueries.push(query);
                }
            }
            if(appendQueries.length > 0 ) {
                for(let Index = 0; Index < appendQueries.length; Index ++) {
                    finalDynamicQuery = finalDynamicQuery +  ` ( ${appendQueries[Index]} ) OR `;
                }
            }
           
            finalDynamicQuery = finalDynamicQuery.substring(0, finalDynamicQuery.length - 3);
            this.fltrQuery = concatenateQuery + ' AND '+ ' ( '+ finalDynamicQuery + ' ) ';
            getPermData({ContactID: this.recordId, fundIds : fundIds,  invIds : invIds, permCategories : this.permCat, isInvestment : this.isInvestment, queryString : this.fltrQuery })
                .then((result) => {
                        this.selPermData = [...result];
                    if(this.showDeleteData) {
                        this.handleSelData();
                    }
                    this.showModal = true;
            }).catch(error => {
               
            });
        } else {
            this.showModal = true;
        }
        
    }

    //called when Cancel is clicked in Handle& Review Modal
    handleCancel(){
        this.showModal = false;
        this.setSelectedRows =[];
    }

    //Called when Delete All button is clicked in Delete Permissions Tab
    handleDeleteAll() {
        this.toRunDelete = 0;
         this.showSpinner = true;
        this.permissionDataMap = new Map();
        this.permList = [];
        this.permMainList = [];
        this.DeletebuildPermissionData(); 
        this.deleteAll = 'brand';
        this.deleteSelective = 'Neutral';
        this.showDeleteData = false;
        this.showData = false;   
    }
    
    //Called when Delete Selective button is clicked in Delete Permissions Tab
    handleSelective(event) {
        let varName = event.currentTarget.dataset.var;
        this.RoleName = event.target.label == 'Delete Selective' ? 'Set' : this.RoleName;
        this.deleteAll = 'Neutral';
        this.deleteSelective = 'brand';
        this.showData = false;
        this.isInvestment = false;
        this.showDeleteData = true;
        for(var h=0;h<this.headerVal.length;h++){
            if(this.headerVal[h].tabNm == this.RoleName){
                for(var k=0;k<this.headerVal[h].subHdr.length;k++){
                    let varName = this.headerVal[h].subHdr[k].dtVar;
                    if(varName == 'Contacts-Set-Delete_Permissions_Investor' || varName == 'Investors-Set-Delete_Permissions_Contact' ||
                     varName == 'Permission Categories-Set-Delete_Permissions_Investor' || varName == 'Permission Categories-Set-Delete_Permissions_Contact'){
                        this.headerResultsMap.get(varName).forEach(opt => opt.selected = true);
                        this.headerVal[h].subHdr[k].headerData = this.headerResultsMap.get(varName);
                    }
                }
            }
        }        
        this.filterPermCategoryOptions.map(item => !item.selected ? item.selected = true:false);
        this.getRelatedRecordsDetailsData();
        this.buildPermissionData();
    }

    @track selectiveDeletePermission = [];

    //Gets Perm Data Count in Delete Selective button based on the selections
    //Disables SaveBulkAction button is the total count<=0
    handleSelData() {
        this.selectiveDeletePermission = [];
        for(var k=0;k<this.tableData.length;k++){
            for(var per=0;per< this.tableData[k].permHeaders.length;per++){
                if(this.selPermData !== undefined){
                    var DataList = this.selPermData;
                    this.tableData[k].permHeaders[per].docCount = 0
                    this.tableData[k].permHeaders[per].mailCount = 0;
                    if(this.permCat.length > 0) {
                        for(var n=0;n<DataList.length;n++){
                            if (this.objName === 'Investor' ) {
                                if(DataList[n].CT_PE__Permission_Type__r.Name == this.tableData[k].permHeaders[per].permName 
                                    && !this.selectiveDeletePermission.includes(DataList[n].CT_PE__Contact__c+'~'+DataList[n].CT_PE__Permission_Type__r.Name)
                                ) {
                                    this.tableData[k].permHeaders[per].docCount = this.tableData[k].permHeaders[per].docCount + 1;
                                    this.selectiveDeletePermission.push(DataList[n].CT_PE__Contact__c +'~'+DataList[n].CT_PE__Permission_Type__r.Name);
                                    if(DataList[n].Alert_on_Mailing__c) {
                                        this.tableData[k].permHeaders[per].mailCount = this.tableData[k].permHeaders[per].mailCount + 1;
                                    }
                                }
                            } else {
                            if(DataList[n].CT_PE__Permission_Type__r.Name == this.tableData[k].permHeaders[per].permName 
                                    && !this.selectiveDeletePermission.includes(DataList[n].CT_PE__Account_Vehicle__c+'~'+DataList[n].CT_PE__Permission_Type__r.Name)
                            ) {
                                this.tableData[k].permHeaders[per].docCount = this.tableData[k].permHeaders[per].docCount + 1;
                                this.selectiveDeletePermission.push(DataList[n].CT_PE__Account_Vehicle__c +'~'+DataList[n].CT_PE__Permission_Type__r.Name);
                                if(DataList[n].Alert_on_Mailing__c) {
                                    this.tableData[k].permHeaders[per].mailCount = this.tableData[k].permHeaders[per].mailCount + 1;
                                }
                            }
                        }
                        }
                    }
                }
            }
        }
        let skipExistingFund = [];
        var count = 0;
        for (var k = 0; k < this.selPermData.length; k++) {
            if (this.objName === 'Investor' ) {
                if(!skipExistingFund.includes(this.selPermData[k].CT_PE__Contact__c+'~'+this.selPermData[k].CT_PE__Permission_Type__r.Name)){
                    skipExistingFund.push(this.selPermData[k].CT_PE__Contact__c+'~'+this.selPermData[k].CT_PE__Permission_Type__r.Name);
                    count = count + 1;
                }
            } else {
                if(!skipExistingFund.includes(this.selPermData[k].CT_PE__Account_Vehicle__c+'~'+this.selPermData[k].CT_PE__Permission_Type__r.Name)){
                    skipExistingFund.push(this.selPermData[k].CT_PE__Account_Vehicle__c+'~'+this.selPermData[k].CT_PE__Permission_Type__r.Name);
                    count = count + 1;
                }
            }
        }
        this.totalPermCount = count;        
        this.isSaveBulkActionButtonDisable = this.totalPermCount > 0 ? false : true;
    }

    //Called when Save Permissions Button is clicked Inserts/Updates data into Permission object
    async saveRolePermissionDynamic(){
        if (this.objName == 'Company') { 
            this.disableEnableButtonsArray(this.selectedButtonNamesArray, false);
        } else  {
            this.isSearchInvestor = false;
        }
        let invFld = (this.isInvestment ? "CT_PE__Investment__c" : "CT_PE__Account_Vehicle__c");
        if(this.objName == 'Investor'){
            invFld = 'CT_PE__Contact__c'
        }
        var hasMail = false;
        if(this.permissionAuthEmail == true){
            hasMail = true;
        }
        this.showSpinner = true;
        let permissionDataToSave = [];  
        permissionDataToSave = getSaveRoleDetails(this.recordId, this.permissionTypeId,this.permissionData,this.recordOptions,this.objName,this.isInvestment ,hasMail,invFld) 
        console.log('permissionDataToSavelength'+permissionDataToSave.length);
        if(permissionDataToSave.length) {
            SaveRolePermission({dataToUpsert:permissionDataToSave,objName: this.objName})
            .then((result) => {
                this.showSpinner = false;
                if(result.response === 'ok'){
                    this.recCount = 0;
                    this.invCount = 0;
                    this.showSuccessToast('Permission records saved successfully');
                    this.buildPermissionData();
                }
                else if(result.response == 'Chunk Records'){                
                    this.recCount = 0;
                    this.invCount = 0;
                    this.showSpinner = true;
                    this.upsertPermissionMethod(0,result.permissionsList)
                }
                else{
                    this.showSpinner = false;
                    this.showErrorToast(result.response);
                    this.buildPermissionData();
                }
        })
        .catch(err => {
            console.log('Error',err);           
        });           
        }
    }

    upsertPermissionMethod(k,permissionsList){
        this.ShowSaveModal = true;
		upsertPermissions({ lstToUpsert: permissionsList[k].lstToUpsert })
		.then((results) => {
			if (results === 'ok') {
				if (k === (permissionsList.length-1)) {
                    this.showSpinner = false;
                    this.ShowSaveModal = false;
					this.showSuccessToast('Permission records saved successfully');
					this.buildPermissionData();
				}
				else{
					this.upsertPermissionMethod(k+1,permissionsList)
				}
				  
			} else {
                this.showSpinner = false;
                this.ShowSaveModal = false;
				this.showErrorToast(results);
				this.buildPermissionData();
			}			
		});
	}
    showSuccessToast(message){
        const evt = new ShowToastEvent({
            title: 'Success',
            message: message,
            variant: 'success',
            mode: 'pester'
        });
        this.dispatchEvent(evt);
    }
    //To show Error Toast Message
    showErrorToast(message){
        const evt = new ShowToastEvent({
            title: 'Error',
            message: message,
            variant: 'Error',
            mode: 'pester'
        });
        this.dispatchEvent(evt);
    }
    toggleRowPermissionSet(event) {
        let pdid = event.target.dataset.id;
        this.permissionData1.filter(pd => pd.Id == pdid).map(pd => {
            let val = !event.target.selected;
            Object.values(docFldMapSet).forEach(fld => pd[fld] = val);
        });
        event.target.selected = !event.target.selected;
    }
    @api contactString = '';
    selectAll(event) {
        let varName = event.currentTarget.dataset.var;
        if (this.headerResultsMap.has(varName)) {
            this.headerResultsMap.get(varName).forEach(opt => opt.selected = true);
        }
        if(varName.includes('Contacts') && varName.includes('Investor')){
            this.filterContactOptionsNew.forEach((i) => {
                this.contactOptions.forEach((k) => {
                    if (i.contact.Id == k.contact.Id) {
                        i.selected = true
                        this.fltrDataMap.get(varName).filter(opt => opt.id == i.contact.Id).map(opt => opt.selected = false);
                    }
                })
            })
        }
        else if (varName.includes('Contacts')) {
            this.filterContactOptions.forEach((i) => {
                this.contactOptions.forEach((k) => {
                    if (i.contact.Id == k.contact.Id) {
                        i.selected = true
                        this.fltrDataMap.get(varName).filter(opt => opt.id == i.contact.Id).map(opt => opt.selected = true);
                    }
                })
            })
        } else if (varName.includes('Funds')) {
            this.filterFundOptions.forEach((i) => {
                this.fundOptions.forEach((k) => {
                    if(i.fund.Id == k.fund.Id){
                        i.selected = true
                        this.fltrDataMap.get(varName).filter(opt => opt.id == i.fund.Id).map(opt => opt.selected = true);
                    }
                })
            })
        }
        else if (varName.includes('Investors')) {
            this.filterInvestorOptions.forEach((i) => {
                this.investorOptions.forEach((k) => {
                    if(i.investor.Id == k.investor.Id){
                        i.selected = true
                        this.fltrDataMap.get(varName).filter(opt => opt.id == i.investor.Id).map(opt => opt.selected = true );
                    }
                })
            })
        }
        else if (varName.includes('Investments')) {
            this.filterInvestmentOptions.forEach((i) => {
                this.invstmntOptions.forEach((k) => {
                    if(i.invstmnt.Id == k.invstmnt.Id){
                        i.selected = true
                        this.fltrDataMap.get(varName).filter(opt => opt.id == i.invstmnt.Id).map(opt => opt.selected = true );
                    }
                })
            })
        }
        else if (varName.includes('Permission Categories')) {
            this.filterPermCategoryOptions.forEach((i) => {
                this.permCatData.forEach((k) => {
                    if(i.Id == k.Id){
                        i.selected = true
                        this.fltrDataMap.get(varName).filter(opt => opt.id == i.Id).map(opt => opt.selected = true );
                    }
                })
            })
        }  
        this.getData(varName);
    }

    unselectAll(event) {
        let varName = event.currentTarget.dataset.var;
        if (this.headerResultsMap.has(varName)) {
            this.headerResultsMap.get(varName).forEach(opt => opt.selected = false);
        }
        if(varName.includes('Contacts') && varName.includes('Investor')){
            this.filterContactOptionsNew.forEach((i) => {
                this.contactOptions.forEach((k) => {
                    if (i.contact.Id == k.contact.Id) {
                        i.selected = false
                        this.fltrDataMap.get(varName).filter(opt => opt.id == i.contact.Id).map(opt => opt.selected = false);
                    }
                })
            })
        }
        else if (varName.includes('Contacts')) {
           this.filterContactOptions.forEach((i) => {
            this.contactOptions.forEach((k) => {
                if (i.contact.Id == k.contact.Id) {
                    i.selected = false
                    this.fltrDataMap.get(varName).filter(opt => opt.id == i.contact.Id).map(opt => opt.selected = false);
                }
            })
        })
        } else if (varName.includes('Funds')) {
            this.filterFundOptions.forEach((i) => {
                this.fundOptions.forEach((k) => {
                    if(i.fund.Id == k.fund.Id){
                        i.selected = false
                        this.fltrDataMap.get(varName).filter(opt => opt.id == i.fund.Id).map(opt => opt.selected = false);
                    }
                })
            })
        }
        else if (varName.includes('Investors')) {
            this.filterInvestorOptions.forEach((i) => {
                this.investorOptions.forEach((k) => {
                    if(i.investor.Id == k.investor.Id){
                        i.selected = false
                        this.fltrDataMap.get(varName).filter(opt => opt.id == i.investor.Id).map(opt => opt.selected = false);
                    }
                })
            })
        }        
        else if (varName.includes('Investments')) {
            this.filterInvestmentOptions.forEach((i) => {
                this.invstmntOptions.forEach((k) => {
                    if(i.invstmnt.Id == k.invstmnt.Id){
                        i.selected = false
                        this.fltrDataMap.get(varName).filter(opt => opt.id == i.invstmnt.Id).map(opt => opt.selected = false );
                    }
                })
            })
        }
        else if (varName.includes('Permission Categories')) {
            this.filterPermCategoryOptions.forEach((i) => {
                this.permCatData.forEach((k) => {
                    if(i.Id == k.Id){
                        i.selected = false
                        this.fltrDataMap.get(varName).filter(opt => opt.id == i.Id).map(opt => opt.selected = false );
                    }
                })
            })
        }
        this.getData(varName);
    }

    toggle(event) {
        let varName = event.currentTarget.dataset.var;
        let cId = event.currentTarget.dataset.id;
        
        if (this.headerResultsMap.has(varName)) {
            this.headerResultsMap.get(varName).filter(opt => opt.id == cId).map(opt => opt.selected = !opt.selected);
            if(varName.includes('Contacts') && varName.includes('Delete')){
                
                this.filterContactOptionsNew.filter(opt => opt.contact.Id == cId).map(opt => opt.selected = !opt.selected);
            }
            else if (varName.includes('Contacts')) {
                this.filterContactOptions.filter(opt => opt.contact.Id == cId).map(opt => opt.selected = !opt.selected);      
            } else if (varName.includes('Funds')) {
                this.filterFundOptions.filter(opt => opt.fund.Id == cId).map(opt => opt.selected = !opt.selected);
            }
            else if (varName.includes('Investors')) {
                this.filterInvestorOptions.filter(opt => opt.investor.Id == cId).map(opt => opt.selected = !opt.selected);
            }
            else if (varName.includes('Investments')) {
                this.filterInvestmentOptions.filter(opt => opt.invstmnt.Id == cId).map(opt => opt.selected = !opt.selected);
            }
            else if (varName.includes('Permission Categories')) {
                this.filterPermCategoryOptions.filter(opt => opt.id == cId).map(opt => opt.selected = !opt.selected);
            }   
            this.getData(varName); 
        }
    }

    getData(varName){
        var search = '';
        var datas = this.fltrDataMap.get(varName);
        var newheaderRes = this.fltrDataMap.get(varName).filter(obj => obj.Name?.toLowerCase().includes(search));
        this.headerResultsMap.set(varName, newheaderRes);
        var isSearch = false;
        for(var h=0;h<this.headerVal.length;h++){
            if(this.headerVal[h].tabNm == this.RoleName){
                for(var k=0;k<this.headerVal[h].subHdr.length;k++){
                    if(this.headerVal[h].subHdr[k].dtVar == varName && this.headerVal[h].subHdr[k].search == ''){
                        isSearch = true;
                        this.headerVal[h].subHdr[k].headerData = this.headerResultsMap.has(varName) ? this.headerResultsMap.get(varName) : null
                    }
                }
            }
        }
       if(isSearch == true){
            search = '';
            if (varName.includes('Contacts')) 
                this.headerResultsMap.set('Contacts' + '-' + this.RoleName + '-' + this.MainTab, this.conDatas);
            if(varName.includes('Funds'))
                this.headerResultsMap.set('Funds'+'-'+this.RoleName+'-'+this.MainTab, this.fundDatas);
            if(varName.includes('Investors'))
                this.headerResultsMap.set('Investors'+'-'+this.RoleName+'-'+this.MainTab, this.invDatas);
            if(varName.includes('Investments'))
                this.headerResultsMap.set('Investments'+'-'+this.RoleName+'-'+this.MainTab, this.invstmntDatas);
            if(varName.includes('Permission Categories'))
                this.headerResultsMap.set('Permission Categories'+'-'+this.RoleName+'-'+this.MainTab, this.permCatDatas);
            for(var h=0;h<this.headerVal.length;h++){
                if(this.headerVal[h].tabNm == this.RoleName){
                    for(var k=0;k<this.headerVal[h].subHdr.length;k++){
                        
                        if(this.headerVal[h].subHdr[k].dtVar == varName && this.headerVal[h].subHdr[k].search == ''){
                            this.headerVal[h].subHdr[k].headerData = this.headerResultsMap.has(varName) ? this.headerResultsMap.get(varName) : null
                        }
                    }
                }
            }
        }
    }

    handleSearch(event) {
        let varName = event.currentTarget.dataset.var;
        let search = event.currentTarget.value?.toLowerCase();
        let index = event.currentTarget.dataset.parent;
        let childindex = event.currentTarget.dataset.child;
        if( this.headerVal[index] != undefined){
        this.headerVal[index].subHdr[childindex].search = search;
        }
        setTimeout(() => {
            var newheaderRes = this.fltrDataMap.get(varName).filter(obj => obj.nameStr?.toLowerCase().includes(search));
            if(varName.includes('Contacts') && varName.includes('Delete')){
                        var newheaderRes = this.headerResultsMap.get(varName).filter(obj => obj.nameStr?.toLowerCase().includes(search));
            }
        if(search == ''){
            if (varName.includes('Contacts') && varName.includes('Delete')) { 
                this.filterContactOptionsNew.forEach((i) => {
                    this.conDatas.filter(opt => opt.id == i.contact.Id).map(opt => opt.selected = i.selected);
                    if (i.selected) {
                        const result = this.conDatas.filter(opt => opt.id == i.contact.Id);
                        if (result == false) {
                            this.conDatas.push({
                                nameStr: i.contact.Name+', '+i.contact.Contact_Id__c,
                                selected: true,
                                id: i.contact.Id,
                                uniqueId: i.contact.Id + '-'+this.MainTab,
                                Name: i.contact.Name
                            });
                        }
                    }
                });
                this.headerResultsMap.set('Contacts' + '-' + this.RoleName + '-' + this.MainTab, this.conDatas);
            }
            else if (varName.includes('Contacts')) {
                this.filterContactOptions.forEach((i) => {
                    this.conDatas.filter(opt => opt.id == i.contact.Id).map(opt => opt.selected = i.selected);
                    if (i.selected) {
                        const result = this.conDatas.filter(opt => opt.id == i.contact.Id);
                        if (result == false && i.contact.Id != undefined) {
                            this.conDatas.push({
                                nameStr: i.contact.Name+', '+i.contact.Contact_Id__c,
                                selected: true,
                                id: i.contact.Id,
                                uniqueId: i.contact.Id + '-'+this.MainTab,
                                Name: i.contact.Name
                            });
                        }
                    }
                });
                this.headerResultsMap.set('Contacts' + '-' + this.RoleName + '-' + this.MainTab, this.conDatas);
            }
            if(varName.includes('Funds')){
                this.headerResultsMap.set('Funds'+'-'+this.RoleName+'-'+this.MainTab, this.fundDatas); 
            }
            if(varName.includes('Investors')){
                this.filterInvestorOptions.forEach((i) => {
                    this.invDatas.filter(opt => opt.id == i.investor.Id).map(opt => opt.selected = i.selected);
                    if (i.selected) {
                        const result = this.invDatas.filter(opt => opt.id == i.investor.Id);
                        if (result == false) {
                            this.invDatas.push({
                                nameStr: i.investor.Name+', '+i.investor.IRIS_ID__c,
                                selected: true,
                                id: i.investor.Id,
                                uniqueId: i.investor.Id + '-'+this.MainTab,
                                Name: i.investor.Name
                            });
                        }
                    }
                });
                this.headerResultsMap.set('Investors'+'-'+this.RoleName+'-'+this.MainTab, this.invDatas);
            }
            if(varName.includes('Investments')){
                this.headerResultsMap.set('Investments'+'-'+this.RoleName+'-'+this.MainTab, this.invstmntDatas);
            }
            if(varName.includes('Permission Categories')){
                this.headerResultsMap.set('Permission Categories'+'-'+this.RoleName+'-'+this.MainTab, this.permCatDatas);
            }
            if(this.isFundResult == true || this.isInvestorResult == true || this.isInvstmentResult == true || this.isContactResult == true) 
            this.showSearchResults = false;
        }
        else{
            this.headerResultsMap.set(varName, newheaderRes);
            if(this.isFundResult == true || this.isInvestorResult == true || this.isInvstmentResult == true || this.isContactResult == true)
            this.showSearchResults = true;
        }
        for(var h=0;h<this.headerVal.length;h++){
            if(this.headerVal[h].tabNm == this.RoleName){
                for(var k=0;k<this.headerVal[h].subHdr.length;k++){
                    if(this.headerVal[h].subHdr[k].dtVar == varName){
                        this.headerVal[h].subHdr[k].showSearchResults = this.showSearchResults;
                        this.headerVal[h].subHdr[k].headerData = this.headerResultsMap.has(varName) ? this.headerResultsMap.get(varName) : null 
                    }
                }
            }
        }
        },500); 
    }

    getRolePermRecords() {
        if (this.permData !== undefined) {
            this.isNext = (this.pageNumber >= this.totalPages);
            this.isPrev = (this.pageNumber <= 1);

            let start = (this.pageNumber - 1) * this.pageSize;
            let end = this.pageSize * this.pageNumber;

            console.log('start:', start, 'end:', end);

            // Gather the records from permissionData in permData, but only slice the required number of records
            let recordCount = 0;
			this.permissionData = [];
            console.log('this.permData:', JSON.stringify(this.permData));
            for (let i = 0; i < this.permData.length; i++) {
                const permDataRecords = this.permData[i].permissionData;
                
				
				var permissionDataList = [];
                for (let j = 0; j < permDataRecords.length; j++) {
                    if (recordCount >= start && recordCount < end) {
                        permissionDataList.push(permDataRecords[j]);	
                    }
                    console.log('recordCount'+ recordCount);
					recordCount++;
                }
                if (permissionDataList.length > 0) {
                        var permRecords = JSON.parse(JSON.stringify(this.permData[i]));
                        permRecords.permissionData = permissionDataList;
                        this.permissionData.push(permRecords);
                    }
                
                
            }
            console.log('Displaying Records:', JSON.stringify(this.permissionData));
        }
    }

    handleAnswerButtonClick() {
        this.answerState = !this.answerState;
    }

    handleAnswerButtonDisabledClick() {
        this.answerStateDisabled = !this.answerStateDisabled;
    }

    handleNextAction() {
        if (this.pageNumber < this.totalPages) {
            this.pageNumber = this.pageNumber + 1;
            this.getRolePermRecords();
        }
    } 
   
    handlePrevAction() {
        if (this.pageNumber > 1) {
            this.pageNumber = this.pageNumber - 1;
            this.getRolePermRecords();
        }       
    }

    firstPage() {
        this.pageNumber = 1;
        this.getRolePermRecords();
    }
    lastPage() {
        this.pageNumber = this.totalPages;
        this.getRolePermRecords();
    }

    handleInvstmntClick() {
        if (!this.isInvestment) {
            this.invstVariantVal = 'brand';
            this.invVariantVal = 'Neutral';
            this.getInvestments();
        }
    }

    handleInvClick() {
        if (this.isInvestment) {
            this.invstVariantVal = 'Neutral';
            this.invVariantVal = 'brand';
            this.handleInvestmentToggle('Investors');
            this.isInvestment = false;
            this.buildPermissionData();
        }   
    }

    async handleClearAll() {
        const result = await LightningConfirm.open({
            message: 'Are you sure you want to clear all Permissions on this page?',
            variant: 'headerless',
            label: 'this is the aria-label value',
        });
        this.clearAll(result);
    }

    clearConRowPermissions(event){
        let pdid = event.target.dataset.id;
        let parentIndex = event.target.dataset.index;
        
        var permissions = this.permissionData;
        for(var child=0;child<permissions[parentIndex].permissionData.length;child++){
            for(var per=0; per <permissions[parentIndex].permissionData[child].childPermissions.length;per++){
                this.permissionData[parentIndex].permissionData[child].childPermissions[per]['docValue'] = false;
                this.permissionData[parentIndex].permissionData[child].childPermissions[per]['mailValue'] = false;
            }
        }
        this.permissionData[parentIndex].rowDocState = false;
        this.permissionData[parentIndex].rowMailState = false;
        this.onselect = true;
        
        this.selections();
        this.hasDataChanged = this.enableOrDisableSaveButton(this.sourceData,this.permData);;
        this.hasDataChanged = !this.hasDataChanged;
    }

    clearRowPermissions(event) {
        let pdid = event.target.dataset.id;
        let parentIndex = event.target.dataset.index;
        let child = event.target.dataset.child;
        
        var permissions = this.permissionData;
        for(var per=0; per <permissions[parentIndex].permissionData[child].childPermissions.length;per++){
            this.permissionData[parentIndex].permissionData[child].childPermissions[per]['docValue'] = false;
            this.permissionData[parentIndex].permissionData[child].childPermissions[per]['mailValue'] = false;
        }
        this.permissionData[parentIndex].rowDocState = false;
        this.permissionData[parentIndex].rowMailState = false;
        this.onselect = true;
        this.selections();
        this.hasDataChanged = this.enableOrDisableSaveButton(this.sourceData,this.permData);
        this.hasDataChanged = !this.hasDataChanged;
    }

    handleInvestmentToggle(hdrName) {
        for(var h=0;h<this.headerVal.length;h++){
            if(this.headerVal[h].tabNm == this.RoleName){
                for(var k=0;k<this.headerVal[h].subHdr.length;k++){
                    if(this.headerVal[h].subHdr[k].headerName == "Investors" || this.headerVal[h].subHdr[k].headerName == "Investments"){
                        this.headerVal[h].subHdr[k].headerName = hdrName;
                        this.headerVal[h].subHdr[k].search = '';
                        this.headerVal[h].subHdr[k].filterName = 'Filter '+hdrName;
                        this.headerVal[h].subHdr[k].filterVar = 'filter'+hdrName+'Options';
                        this.headerVal[h].subHdr[k].subVar = hdrName+'-'+this.RoleName+'-'+this.MainTab+'1';
                        this.headerVal[h].subHdr[k].dtVar = hdrName+'-'+this.RoleName+'-'+this.MainTab;
                        this.headerVal[h].subHdr[k].headerData = this.headerResultsMap.has(hdrName+'-'+this.RoleName+'-'+this.MainTab) ? this.headerResultsMap.get(hdrName+'-'+this.RoleName+'-'+this.MainTab) : null;
                    }
                }
            }
        }
    }
    navigateToContact() {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.recordId,
                objectApiName: this.objName,
                actionName: 'view'
            }
        });
    }
    toggleAelectAllPermission(event) {
        let parentIndex = event.target.dataset.id;
        let fld = event.target.dataset.name;   
        var permissions = this.permissionData;
        var permSubHeader = this.permissionSubHeaders;
        for(var per=0; per <permissions.length;per++){
            for(var n=0;n<permissions[per].permissionData.length;n++){
                if(!event.target.selected){
                    permissions[per].permissionData[n].childPermissions[parentIndex][fld] = true;
                    permSubHeader[parentIndex][fld] = true;            
                    if(fld == 'mailValue'){
                        permissions[per].permissionData[n].childPermissions[parentIndex]['docValue']  = true;
                        permSubHeader[parentIndex]['docValue'] = true;                   
                    }          
                }
                else{
                   permissions[per].permissionData[n].childPermissions[parentIndex][fld] = false;
                    permSubHeader[parentIndex][fld] = false;
                    if(fld == 'docValue'){
                        permissions[per].permissionData[n].childPermissions[parentIndex]['mailValue']  = false;
                        permSubHeader[parentIndex]['mailValue'] = false;                   
                    }
                }
            }
        }   
        this.permissionData = permissions;
        this.permissionSubHeaders = permSubHeader;
        this.onselect = true;
        
        this.selections();  
        this.hasDataChanged = this.enableOrDisableSaveButton(this.sourceData,this.permData);
        this.hasDataChanged = !this.hasDataChanged;
    }
    @track isShow = true;
    getTabName(event){
        this.recCount = 0;
        this.invCount = 0;
        var label = event.target.label;
        this.RoleName = label;
        this.showSpinner = true;
        this.isInvestment = false;
        this.invstVariantVal = 'Neutral';
        this.invVariantVal = 'brand';
        if(this.MainTab == 'Delete Permissions')
            this.RoleName = 'Set';
        this.pageNumber = 1;
        this.getRolePermRecords();
        this.hasDataChanged = false;
        this.getObjectDetailsData(); 
        
    }
    getMainTabName(event){
        var label = event.target.value;
        this.MainTab = label;      
        this.isShow = false;
        this.showSpinner = true;
        this.isInvestment = false;
        this.invstVariantVal = 'Neutral';
        this.invVariantVal = 'brand';
        if(label != 'Delete Permissions') {
            this.showDeleteData = false;
            this.showData = true;
        }
        else {
            this.deleteAll = 'brand';            
            this.deleteSelective = 'Neutral';
        }
    }

    toggleIndividualPermission(event) {
        let pdid = event.target.dataset.id;
        let fld = event.target.dataset.fld;
        let parentIndex = event.target.dataset.index;
        let chilIndex = event.target.dataset.child;
        let chilPermIndex = event.target.dataset.childperm;
       if(!event.target.selected){
           this.permissionData[parentIndex].permissionData[chilPermIndex].childPermissions[chilIndex][fld] = true;
           if(fld == 'mailValue')
               this.permissionData[parentIndex].permissionData[chilPermIndex].childPermissions[chilIndex]['docValue'] = true;
       }
       else{
           this.permissionData[parentIndex].permissionData[chilPermIndex].childPermissions[chilIndex][fld] = false;
           if(fld == 'docValue')
               this.permissionData[parentIndex].permissionData[chilPermIndex].childPermissions[chilIndex]['mailValue'] = false;
        }
        this.onselect = true;
        
        this.selections();  
        this.hasDataChanged = this.enableOrDisableSaveButton(this.sourceData,this.permData);
        this.hasDataChanged = !this.hasDataChanged;
    }

    toggleConIndPermission(event){
        this.toggleIndPermission(event);
    }

    toggleRowPermission(event) {
        let parentIndex = event.target.dataset.id;
        let chInd = event.target.dataset.child;
        let fld = event.target.dataset.fld;
        let allfld = event.target.dataset.flds;
        let conflds = event.target.dataset.conflds;      
        var permissions = this.permissionData;
        for(var per=0; per <permissions[parentIndex].permissionData[chInd].childPermissions.length;per++){
            if(!event.target.selected){
                permissions[parentIndex].permissionData[chInd].childPermissions[per][fld] = true;
                if(fld == 'mailValue'){
                    this.permissionData[parentIndex].permissionData[chInd].childPermissions[per]['docValue'] = true;
                }
            }
            else{
                permissions[parentIndex].permissionData[chInd].childPermissions[per][fld] = false;
                if(fld == 'docValue'){
                    this.permissionData[parentIndex].permissionData[chInd].childPermissions[per]['mailValue'] = false;
                }
            }
        }   
        this.permissionData = permissions;
        this.onselect = true;
        
        this.selections(); 
        this.hasDataChanged = this.enableOrDisableSaveButton(this.sourceData,this.permData);
        this.hasDataChanged = !this.hasDataChanged;
    }
    toggleContactRowPermission(event){
        this.toggleConRowPermission(event);
    }
    toggleRowContactPermission(event) {
        this.toggleRowContactPermission(event);
    }
    
    handleSaveBulkActions(){
        var permissionLists = [];
        var uniqueKey = [];
        var permissionstring = '';
        if(!this.showDeleteData) {
            for(var k=0;k<this.tableData.length;k++){
                for(var per=0;per< this.tableData[k].permHeaders.length;per++){
                    if(this.permissionDataMap.get(this.tableData[k].Name + '-' + this.tableData[k].permHeaders[per].permName)){
                        var DataList = this.permissionDataMap.get(this.tableData[k].Name + '-' + this.tableData[k].permHeaders[per].permName);
                        for(var n=0;n<DataList.length;n++){
                            if(DataList[n].permName == this.tableData[k].permHeaders[per].permName && !uniqueKey.includes(DataList[n].uniqueKeyValue)){
                                permissionLists.push({uniqueKeyValue : DataList[n].uniqueKeyValue,uniqueKeyLabel : DataList[n].uniqueKeyLabel,uniqueKeyField : DataList[n].uniqueKeyField})
                                uniqueKey.push(DataList[n].uniqueKeyValue);
                            }
                        }
                    }
                }
            }
        var count = 0;
        for (var k = 0; k < this.tableData.length; k++) {
            for (var i = 0; i < this.tableData[k].permHeaders.length; i++) {
                    if(this.tableData[k].permHeaders[i].docCount > 0){
                    count += this.tableData[k].permHeaders[i].docCount;
                    }
                    else if(this.tableData[k].permHeaders[i].mailCount > 0){
                        count += this.tableData[k].permHeaders[i].mailCount;
                    }
            }
        }
        this.totalPermCount = count;
        var permissionstring = '';
            if(permissionLists.length > 0){
                permissionstring = JSON.stringify(permissionLists)
            }
        }
            var htmltag = getHtmlData(this.tableData, this.totalPermCount)

        this.saveDelete = [];
        if(this.showDeleteData) {
            for(let Index = 0; Index < this.selPermData.length ; Index ++) {
                this.saveDelete.push({
                    CTPEFundVehicleId : this.selPermData[Index].CT_PE_Fund_Vehicle__c,
                    CTPEFundVehicleName : this.selPermData[Index].CT_PE_Fund_Vehicle__r != undefined ? this.selPermData[Index].CT_PE_Fund_Vehicle__r.Name : '',  
                    CTPEAccountVehicleId : this.selPermData[Index].CT_PE__Account_Vehicle__c,
                    CTPEAccountVehicleName : this.selPermData[Index].CT_PE__Account_Vehicle__r != undefined ? this.selPermData[Index].CT_PE__Account_Vehicle__r.Name : '',
                    AlertonMailing : this.selPermData[Index].Alert_on_Mailing__c,   
                    CTPEPermissionTypeId : this.selPermData[Index].CT_PE__Permission_Type__c,
                    CTPEPermissionType : this.selPermData[Index].CT_PE__Permission_Type__r != undefined ? this.selPermData[Index].CT_PE__Permission_Type__r.Type__c : '',
                    CTPEPermissionTypeName : this.selPermData[Index].CT_PE__Permission_Type__r != undefined ? this.selPermData[Index].CT_PE__Permission_Type__r.Name : '',
                    CTPEInvestmentId : this.selPermData[Index].CT_PE__Investment__c,
                    CTPEInvestmentName : this.selPermData[Index].CT_PE__Investment__r != undefined ? this.selPermData[Index].CT_PE__Investment__r.Name : '',
                    CTPEContactId : this.selPermData[Index].CT_PE__Contact__c,
                    CTPEContactName : this.selPermData[Index].CT_PE__Contact__r != undefined ? this.selPermData[Index].CT_PE__Contact__r.Name : '',
                });
            } 
            this.finalSave = [];
            for(let Index = 0; Index < this.saveDelete.length ; Index ++) {
                let localUniqueKeyField, localUniqueKeyLabel, localUniqueKeyValue;
                const element = this.saveDelete[Index];
                if(this.isInvestment) {
                    localUniqueKeyField = 'CT_PE__Investment__c';
                    localUniqueKeyLabel = element.CTPEInvestmentName;
                    localUniqueKeyValue = element.CTPEInvestmentId;
                }
                else if(this.objName == 'Investor'){
                    localUniqueKeyField = 'CT_PE__Contact__c';
                    localUniqueKeyLabel = element.CTPEContactName;
                    localUniqueKeyValue = element.CTPEContactId;
                }
                else { 
                    localUniqueKeyField = 'CT_PE__Account_Vehicle__c';
                    localUniqueKeyLabel = element.CTPEAccountVehicleName;
                    localUniqueKeyValue = element.CTPEAccountVehicleId;
                }
                this.finalSave.push(
                {
                    UniqueKeyField: localUniqueKeyField,
                    UniqueKeyLabel: localUniqueKeyLabel,
                    UniqueKeyValue: localUniqueKeyValue
                });
            }
            this.uniqueValues = [];
            var result = this.finalSave.reduce((unique, o) => {
                if(!unique.some(obj => obj.UniqueKeyField === o.UniqueKeyField && obj.UniqueKeyLabel === o.UniqueKeyLabel   && obj.UniqueKeyValue === o.UniqueKeyValue)) {
                    this.uniqueValues.push(o);
                }
                return this.uniqueValues;
            },[]);
    
            permissionstring = JSON.stringify(result);
        }
        saveBulkActions({contactString:this.contactString,contactId:this.recordId,deletePermString : permissionstring,summary : htmltag, deleteSel : this.showDeleteData, 
        filterQue : this.fltrQuery,permTypeList: this.permList,permTypeNames: this.permMainList, objName: this.objName})
        .then((response) => {
            this.showModal = false;
            var msg = 'RIO Permission Action saved successfully';
            this.showSuccessToast(msg);
        })
        .catch(err => {
            this.showSpinner = false
        })
    }

    //Building Searh Popup starts Here :: By Hyma
    @track value = '';
    @track search = '';
    @track data = [];
    @track isRecords = false;
    @track options = [];
    @track columns = [];
    @track objQuery='';
    @track isBoolean = false;
    @track skipHandleSelect = false;
    @track searchKeyword = '';
    get booelanOptions() {  
        return [
            { label: 'Active', value: 'true' },
            { label: 'Inactive', value: 'false' }
        ];
    }
    handleInvSearch(e) {
        var search = e.detail.value;
        this.searchKeyword = e.detail.value;
        this.searchVal = search;
        if (search.trim() == '' || search.length < 3 ) {
            window.clearTimeout(this.delayTimeout);
            this.delayTimeout = setTimeout(() => {
            this.isRecords = false;
            this.data = [];
            },100);
        }
        else {
           window.clearTimeout(this.delayTimeout);
            this.delayTimeout = setTimeout(() => {
            this.showSpinner = true;
            var invIds = [];
            if(this.objName == 'Investor'){
                for (var k = 0; k < this.filterContactOptions.length; k++) {
                    invIds.push(this.filterContactOptions[k].contact.Id);
                }
            }else if(this.objName == 'Company'){
                if(this.popupHeading.includes('Contact') ){
                    for (var k = 0; k < this.filterContactOptions.length; k++) {
                        invIds.push(this.filterContactOptions[k].contact.id);

                    }
                }else {
                    for (var k = 0; k < this.investorOptions.length; k++) {
                        invIds.push(this.investorOptions[k].investor.Id); //CT_PE__Account_Vehicle__c
                    }
                }
                }else{
                    for (var k = 0; k < this.investorOptions.length; k++) {
                            invIds.push(this.investorOptions[k].investor.Id);
                }
            }
            console.log('invIds'+invIds);
    let queryFinal = this.objQuery;
    let queryInitial = JSON.parse(this.objQuery);
    if (this.objName == 'Company') {
    let query = queryInitial.query;
    let recordIdString = "'" + this.recordId + "'";
    query = query.replace(':recordId', recordIdString);
    queryInitial.query = query;
    queryFinal = JSON.stringify(queryInitial);
    }
        InvestorSearchDetails({ value: this.value, search: e.detail.value, query: queryFinal, columns: JSON.stringify(this.columns), investorIds: invIds, objName: this.objName })
                .then((response) => {
                    this.showSpinner = false;
                    if (response.length > 0 && (search.length >= 3 && search.trim() != '')) {
                        this.data = response;
                        this.searchMapData[search] = response;
                        this.isRecords = true
                    }
                    else
                        this.isRecords = false
                })       
                .catch(err => { this.showSpinner = false }) },100);
        }
        this.setSelectedRows  =this.setSelectedRowsCopy;
    }

    //Calld when the dropdown options in the combobox changed
    handleInvestorChange(event) {
        this.value = event.detail.value;
        this.isBoolean = false;
        this.search = '';
        for(var m=0;m<this.columns.length;m++){
            if(this.columns[m].fieldName == this.value && this.columns[m].type == 'boolean'){
                this.isBoolean = true;
            }
        }
        if (this.search.trim() != '' && this.search != undefined) {
            this.showSpinner = true;
            var invIds = [];
            for (var k = 0; k < this.investorOptions.length; k++) {
                    invIds.push(this.investorOptions[k].investor.Id);
            }
            InvestorSearchDetails({ value: this.value, search: event.detail.value, query: this.objQuery, columns: JSON.stringify(this.columns), investorIds: invIds, objName: this.objName })
            .then((response) => {
                this.showSpinner = false;
                this.data = response;
            })
            .catch(err => {
                this.showSpinner = false
            })
        }
        else {
            this.isRecords = false;
            this.data = [];
        }
    }

    handleSearchPopup(event) {
        if(this.prevclick ==''){
            this.prevclick = event.target.dataset.name;
        }
        else{
            if(this.prevclick != event.target.dataset.name)
                this.selectedRows =[];this.prevclick = event.target.dataset.name;
        }
        this.isDisableSearchSave = true;
        this.showPopup = true;
        this.showSpinner = true;
        this.isBoolean = false;
        this.search = '';
        this.value = '';  
        this.data = [];
        this.isRecords = false;
        this.searchEnabledForName = event.target.name;
        this.popupHeading = ((event.target.name.includes('Investors-Set-Edit_Add') || event.target.name.includes('Investors-Solicitations Portal')) ? 'Search Internal Investor' : 'Search Internal Contact');
        let configForPopupSearch ='';
        if(this.objName == 'Company'){
            this.selectedButtonName = event.target.dataset.id;
            this.isSearchInvestor = false;
            this.selectedButtonNamesArray.push(event.target.dataset.id);
            configForPopupSearch = (event.target.name.includes('Investors-Set-Edit_Add') || event.target.name.includes('Investors-Solicitations Portal'))?this.InvSearchConfig : this.InvSearchConfig2;
        }else {
            configForPopupSearch = this.InvSearchConfig;
        }

    getDynamicSearch({ masterLabel: configForPopupSearch })
        .then((response) => {
            this.options = response.OptionsFilter;
            this.value = 'Name';
            this.columns = response.OptionsData;
            this.objQuery = JSON.stringify({query:response.query}) ;
            this.showSpinner = false;
            this.maxInvestorsLimit = response.MaxInvestorsLimit;
        })
        .catch(err => {
            this.showSpinner = false
        })
    }
   handlePopupCancel(){
        this.showPopup = false;
        if (this.objName == 'Company') {
           this.disableEnableButtons(this.selectedButtonName, false);
        } else {
            this.isSearchInvestor = false;
        }
        this.selectedRows = [];
        this.setSelectedRows = [];
        this.setSelectedRowsCopy = [];
        this.searchMap = {};
    }
    @track selectedRows;
    @track setSelectedRows =[];
    @track setSelectedRowsCopy = [];
    @track setSelectedRowsCopyDuplicate = [];
    @track searchMap ={};
    @track searchMapData ={};

    handleSelected(event) {
        let searchstr  =this.searchVal;
        if(event.detail.selectedRows)
        { 
            this.searchMap[searchstr] = event.detail.selectedRows;
        }
        this.setSelectedRowsCopy=[];
        for(let key in this.searchMap){
            this.setSelectedRowsCopy = this.setSelectedRowsCopy.concat(this.searchMap[key].map(x=>x.Id));
        }
        if (this.setSelectedRowsCopy && this.setSelectedRowsCopy.length > 0) {
            this.isDisableSearchSave = false;
            let allData =[];
            for(let val of Object.values(this.searchMapData[this.searchKeyword])){
                allData = allData.concat(val);
            }
            this.selectedRows = allData.filter(x=>this.setSelectedRowsCopy.includes(x.Id))
        }
        else {
            this.isDisableSearchSave = true;    
        }
    }
   
 handleOnSearchSave(event) {
    let selectedRecords=[];
    let addData = false;
    Object.values(this.searchMap).forEach(x=>{selectedRecords = selectedRecords.concat(x)});
    if(this.objName == 'Company') {
        if(this.selectedButtonName.includes('Inv')) {
            this.invCount = this.invCount + selectedRecords.length;
            this.disableEnableButtons(this.selectedButtonName, (this.invCount >= 10) ? true : false);
        }
        else if(this.selectedButtonName.includes('Con')) {
            this.recCount = this.recCount + selectedRecords.length;
            this.disableEnableButtons(this.selectedButtonName, (this.recCount >= 10) ? true : false);
        }
        
    }
    else {
        this.recCount = this.recCount + selectedRecords.length;
        this.isSearchInvestor = (this.recCount >= 10) ? true : false;
    }
    if(selectedRecords.length > 0) {
        if(this.objName == 'Company' && this.selectedButtonName.includes('Inv') 
            && this.invCount > this.maxInvestorsLimit) {
                var msg = `You can select only upto ${this.maxInvestorsLimit} investors. Please make the selections accordingly`;
                this.showErrorToast(msg);
                this.invCount = this.invCount - selectedRecords.length;
                addData = true;
        }
        else {
            if(this.recCount > this.maxInvestorsLimit) {
                if(this.objName == 'Contact'){
                var msg = `You can select only upto ${this.maxInvestorsLimit} investors. Please make the selections accordingly`;
                }else{
                    var msg = `You can select only upto ${this.maxInvestorsLimit} contacts. Please make the selections accordingly`;
                }
                this.showErrorToast(msg);
                this.recCount = this.recCount - selectedRecords.length;
                addData = true;
    
            }
        }
        if(addData == false) {
            let existingCollection = this.headerResultsMap.get(this.searchEnabledForName);
            for(let IndexT = 0; IndexT < selectedRecords.length ; IndexT ++) {
                const element = selectedRecords[IndexT];
                const someHaveSameId = existingCollection != undefined ? existingCollection.some(obj => obj.id === element.Id) : false;
                if(!someHaveSameId){
                    existingCollection.push({
                        nameStr:  (this.objName == 'Investor' || (this.objName == 'Company' && this.popupHeading.includes('Contact'))) ? element.Name+', '+element.Contact_Id__c : element.Name+', '+element.IRIS_ID__c,
                        selected: true,
                        id: element.Id,
                        uniqueId: element.Id + '-'+this.MainTab,
                        Name : element.Name
                    });
                    if(this.objName == 'Investor'){
                        let obj =   { 
                            selected: this.isSelect, 
                            contact: {
                                Id:element.Id,
                                Name:element.Name,
                                Contact_Id__c:element.Contact_Id__c,
                                Contact_String__c: '',
                            } 
                        }
                        this.filterContactOptions.push(obj);
                        this.contactOptions.push(obj);
                    }else if(this.objName == 'Company'){
                        if(this.popupHeading.includes('Contact')){
                        let obj =   { 
                            selected: this.isSelect, 
                            contact: {
                                id:element.Id,
                                Name:element.Name,
                                Contact_Id__c:element.Contact_Id__c,
                                Contact_String__c: '',
                                nameStr: element.Name+','+element.Contact_Id__c,
                            } 
                        }
                        this.filterContactOptions.push(obj);
                        }else{
                            let obj =   { 
                            selected: this.isSelect, 
                            investor: {
                                    Id:element.Id,
                                    Name:element.Name,
                                    IRIS_ID__c:element.IRIS_ID__c,
                                    Legal_Name__c: '',
                                    Investor_Name_300__c:element.Name,
                                    CT_PE__Account__c:element.Investor_Name_300__c,
                                } 
                            }
                            this.filterInvestorOptions.push(obj);
                            this.investorOptions.push(obj);
                        }
                    }else{
                        let obj =   { 
                            selected: this.isSelect, 
                            investor: {
                                    Id:element.Id,
                                    Name:element.Name,
                                    IRIS_ID__c:element.IRIS_ID__c,
                                    Legal_Name__c: '',
                                    Investor_Name_300__c:element.Name,
                                    CT_PE__Account__c:element.Investor_Name_300__c,
                            } 
                        }
                    this.filterInvestorOptions.push(obj);
                    this.investorOptions.push(obj);
                    }
                }
            }
            this.headerResultsMap.set(this.searchEnabledForName, existingCollection);
            if(this.objName == 'Company'){
                for(var h=0;h<this.headerVal.length;h++){
                    if(this.headerVal[h].tabNm == this.RoleName){
                        for(var k=0;k<this.headerVal[h].subHdr.length;k++){
                            if(this.headerVal[h].subHdr[k].dtVar == this.searchEnabledForName){
                                this.headerVal[h].subHdr[k].headerData = this.headerResultsMap.has(this.searchEnabledForName) ? this.headerResultsMap.get(this.searchEnabledForName) : null 
                            }
                        }
                    }
                }
            }else{
            }
            this.setSelectedRowsCopyDuplicate = [...this.setSelectedRowsCopyDuplicate,...this.setSelectedRowsCopy];
            this.showPopup = false;
            this.selectedRows = [];
            this.setSelectedRows = [];
            this.setSelectedRowsCopy = [];
            this.searchMap = {};
        }
    }
}
}