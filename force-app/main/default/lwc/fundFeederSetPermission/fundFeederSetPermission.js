import { LightningElement,api,track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { CloseActionScreenEvent } from 'lightning/actions';
import getFundDetails from '@salesforce/apex/FundFeederSetPermissionController.getFundDetails';
import getInvestorDetails from '@salesforce/apex/FundFeederSetPermissionController.getInvestorDetails';
import buildPermissionData from '@salesforce/apex/FundFeederSetPermissionController.buildPermissionData'; 
import deletePermissionData from '@salesforce/apex/FundFeederSetPermissionController.deletePermissionData';
import checkUFIRecExistWithinvestorList from '@salesforce/apex/FundFeederSetPermissionController.checkUFIRecExistWithinvestorList';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
const subHeaderVals = ['Investors'];
export default class FundFeederSetPermission extends NavigationMixin(LightningElement) {
    @api recordId;
    @api objectApiName;
    @track fundData = [];
    @track investorList = [];
    @track investorTotalList = [];
    @track headerResultsMap=new Map();
    @track headerVal = [];
    @track subHdrData =[];
    @track invDatas = [];
    @track options = [];
    @track optionsType = new Map();
    @track value = '';
    @track type = '';
    @track isBoolean = false;
    @track showNoInvestorsMessage = false; 
    @track searchValue = '';
    @track isSpinner = false;
    @track showData = false;
    isModelOpen = false;
    invCon = false;
    delConfirm = false;
    modelMessage = '';
    missingInvestors;    
    filtInv = false;
    filteredInvestors = [];
    get booelanOptions() {  
        return [
           // { label: 'All', value: '' },
            { label: 'Active', value: 'true' },
            { label: 'Inactive', value: 'false' },
            
           
        ];
    }
    connectedCallback(){
        setTimeout(() => {
           this.loadInvestorData();
            this.loadFundData();
        },10);
        
        this.options.push({label: 'Name',value:'name'});
        this.options.push({label: 'IRIS ID',value:'irsId'});
        this.options.push({label: 'Company',value:'company'});
        this.options.push({label: 'Investor Type',value:'Investortype'});
        this.options.push({label: 'Active Investor',value:'active'});
          
        this.optionsType.set('name','Text');
        this.optionsType.set('irsId','Text');
        this.optionsType.set('company','Text');
        this.optionsType.set('Investortype','Text');
        this.optionsType.set('active','boolean');
    
        this.value = 'name';
        this.type = this.optionsType.get(this.value);
         
    }
    handleInvSearch(event){
        this.showData = true;
        var values = event.target.value;
        let search = values?.toLowerCase();
        if(search != '' && search != undefined){
            var newheaderRes = this.investorList.filter(obj => obj[this.value]?.toLowerCase().includes(search));
            this.headerResultsMap.set('Investors', newheaderRes);
        }
        else{
             this.showData = false;
             this.headerResultsMap.set('Investors', this.investorList);   
             this.headerResultsMap.get('Investors').forEach(opt => opt.selected = false);
        }
        
        
        for(var h=0;h<this.headerVal.length;h++){
            for(var k=0;k<this.headerVal[h].subHdr.length;k++){
                if(this.headerVal[h].subHdr[k].headerName == 'Investors'){
                    this.headerVal[h].subHdr[k].headerData = this.headerResultsMap.has('Investors') ? this.headerResultsMap.get('Investors') : null
                }
            }
        } 
    }
    
    handleInvestorChange(event){
        var values = event.target.value;
        this.value = values;
        this.type = this.optionsType.get(values);
        this.showData = false;
        this.isBoolean = true;
        var ischeck = false
        this.headerResultsMap.get('Investors').forEach(opt => opt.selected = false);
        if(this.type == 'boolean'){
            this.showData = true;
            this.isBoolean = true;
        }
        else{
            ischeck = true;
            this.isBoolean = false;
        }
        this.headerResultsMap.set('Investors', this.investorList);
        
         for(var h=0;h<this.headerVal.length;h++){
            for(var k=0;k<this.headerVal[h].subHdr.length;k++){
                if(this.headerVal[h].subHdr[k].headerName == 'Investors'){
                    this.headerVal[h].subHdr[k].search = '';
                    this.headerVal[h].subHdr[k].headerData = this.headerResultsMap.has('Investors') ? this.headerResultsMap.get('Investors') : null
                }
            }
        }
        if(ischeck){this.isBoolean = true}
        setTimeout(() => {
            if(ischeck){this.isBoolean = false}
           this.searchValue = '';
        },10);
    }
    loadInvestorData(){
        getInvestorDetails({ fundId: this.recordId })
        .then(result => {
            if (result && result.length > 0){
                this.investorList = result.map(i => ({
                    nameStr: i.Name + ',' + i.IRIS_ID__c,
                    selected: false,
                    company : i.CT_PE__Account__r.Name,
                    active: ''+i.CT_PE__Account__r.Is_Active__c,
                    name : i.Name,
                    irsId : i.IRIS_ID__c,
                    Investortype : i.Investor_Type__c,
                    Id: i.Id
                }));
                this.headerResultsMap.set('Investors', this.investorList);
                var invMap = new Map();
                invMap.set('Investors',true);
                    subHeaderVals.forEach((v) => {
                    this.subHdrData.push({
                        Id: v,
                        headerName: v,
                        displaySearch : invMap.get(v),
                        search: '',
                        filterName: 'Search ' + v,
                        headerData: this.headerResultsMap.has(v) ? this.headerResultsMap.get(v) : null
                    });
                });  
                this.headerVal.push({
                                Id: 'Combo Boxes',
                                subHdr: this.subHdrData,
                                size: 12/this.subHdrData.length
                    
                        
                }); 
            }
            else {
                this.showNoInvestorsMessage = true;
            }   
        })
        .catch(error => {
            console.error('Error loading investor data: ' + error);
        });
    }
    loadFundData() {
         getFundDetails({ fundId: this.recordId })
            .then(result => {
            if (result) {
                this.fundData = [{
                    Name: result.Name,
                    RioId: result.PCMS_ID__c,
                    Id: result.Id
                }];
            }
        })
        .catch(error => {
            console.error('Error loading fund data: ' + error);
        });
    }
    toggle(event) {
        let varName = event.currentTarget.dataset.var;
        let cId = event.currentTarget.dataset.id;
        var investorList = this.investorTotalList;
        this.investorTotalList=[];
        this.investerId = cId;   
        if (this.headerResultsMap.has(varName)) {
        
            if (varName.includes('Investors')) {
                this.headerResultsMap.get('Investors').filter(opt => opt.Id == cId).map(opt => opt.selected = !opt.selected);
                this.headerResultsMap.set('Investors', this.headerResultsMap.get('Investors'));
                
            } 
            let totaljson;
            for(var h=0;h<this.headerVal.length;h++){
                for(var k=0;k<this.headerVal[h].subHdr.length;k++){
                    if(this.headerVal[h].subHdr[k].headerName == varName){
                        this.headerVal[h].subHdr[k].headerData = this.headerResultsMap.has(varName) ? this.headerResultsMap.get(varName) : null
                         totaljson = JSON.parse(JSON.stringify(this.headerVal[h].subHdr[k].headerData));
                    }
                }
            } 
             totaljson.forEach(jsonVal => {
                console.log(jsonVal.selected);
                if(jsonVal.selected){
                    this.investorTotalList.push(jsonVal.Id);
                }   
            }); 
            if(this.investorTotalList.length > 5){
                this.investorTotalList = investorList;
                if (varName.includes('Investors')) {
                    this.headerResultsMap.get('Investors').filter(opt => opt.Id == cId).map(opt => opt.selected = !opt.selected);
                    this.headerResultsMap.set('Investors', this.headerResultsMap.get('Investors'));
                } 
                const event = new ShowToastEvent({
                    title: 'Error',
                    message: 'You are not allowed to select more than 5 investors',
                    variant: 'error'
                });
                this.dispatchEvent(event);
            }
            console.log(totaljson);
            console.log(this.investorTotalList);
        }
    }
    
    buildPermissionData(){
        console.log('before investor ids',JSON.stringify(this.investorTotalList));
        this.isSpinner = true;
        buildPermissionData({ fundId: this.recordId, investerList: JSON.stringify(this.investorTotalList)})
        .then(result => {
            this.isSpinner = false;
            this.toastMessage = result;
                var mode = 'dismissble';
                if(result.toastMsg == 'Permission records are being saved'){
                    mode = 'sticky'
                }
                const evt = new ShowToastEvent({ 
                    title: 'Information',
                    message: result.toastMsg,
                    variant: result.toastVariant,
                    mode: mode,
                    
                });
                this.dispatchEvent(evt);
                setTimeout(() => {
                this.handleCancel();
                },2000);
            //}    
               
        })
        .catch(error => {
            this.isSpinner = false;
            console.error('Error loading investor data: ' + error);
        });
    }
    deletePermissionData() {
        console.log('---! Investor Data : '+JSON.stringify(this.investorTotalList));
        this.isSpinner = true;
        this.invConf = false;
        checkUFIRecExistWithinvestorList({fundId: this.recordId, investorList: JSON.stringify(this.investorTotalList)}).then(data =>{
            console.log({data});
            if(Object.keys(data).length > 0){
                this.missingInvestors = Object.keys(data);
                this.isSpinner = false;
                this.invConf = true;
                this.isModelOpen = true;
                this.modelMessage = `<b> ${Object.values(data).join(', ')} </b> investors has no permissions to delete.` ;
            } else {
                if(this.investorTotalList.length === 0) {
                    this.isSpinner = false;
                    const evt = new ShowToastEvent({ 
                        title: 'Information',
                        message: 'Please select at least one investor.',
                        variant: 'error',
                        mode: 'dismissble',
                        
                    });
                    this.dispatchEvent(evt);
                    setTimeout(() => {
                    this.handleCancel();
                    },2000);
                }
                else {
                    this.deletePermissionDataHelper(this.investorTotalList);
                }
            }
        }).catch(error=>{
            this.isSpinner = false;
            console.error('Error loading investor data: ' + error);
        });
    }

    hideModalBox(){
         this.isModelOpen = false;
    }

    handleConfirm(){
        console.log('missingInvestors' + JSON.stringify(this.missingInvestors))        
        this.isSpinner = true;
        if(this.invConf == true) {
            this.filtInv = false;
            this.invConf = false;
            this.filteredInvestors = this.investorTotalList.filter(investor => !this.missingInvestors.includes(investor));
            console.log('filteredInvestors' + JSON.stringify(this.filteredInvestors));
            if(this.filteredInvestors.length > 0){
                this.filtInv = true;
                this.deletePermissionDataHelper(this.filteredInvestors);
            }else {
                this.isModelOpen = false;
                this.isSpinner = false;
                let mode = 'sticky';
                const evt = new ShowToastEvent({ 
                        title: 'Information',
                        message: 'Please Select Investors Having Permissions.',
                        variant: 'info',
                        mode: mode,
                        
                    });
                    this.dispatchEvent(evt);
                    setTimeout(() => {
                    this.handleCancel();
                    },2000);
            }
        }
        else {
            this.delConfirm = true;
            if(this.filtInv == true) {
                this.deletePermissionDataHelper(this.filteredInvestors);
            }
            else {
                this.deletePermissionDataHelper(this.investorTotalList);
            }
        }
        
    }

    deletePermissionDataHelper(investorTotalList){
        if(this.delConfirm == false) {
            this.isModelOpen = true;
            this.isSpinner = false;
            this.modelMessage = 'Are you sure you want to delete permissions?';
        }
        else {
            deletePermissionData({fundId: this.recordId, investorList: JSON.stringify(investorTotalList)})
            .then(result=>{
                this.delConfirm = false;
                this.isSpinner = false;
                this.toastMessage = result;
                    var mode = 'dismissble';
                    if(result.toastMsg == 'Permission records are being deleted.'){
                        mode = 'sticky'
                    }
                    const evt = new ShowToastEvent({ 
                        title: 'Information',
                        message: result.toastMsg,
                        variant: result.toastVariant,
                        mode: mode,
                        
                    });
                    this.dispatchEvent(evt);
                    setTimeout(() => {
                    this.handleCancel();
                    },2000);
            })
            .catch(error=>{
                this.isSpinner = false;
                console.error('Error loading investor data: ' + error);
            });
        }
    }
    navigateToFund() {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.recordId,
                objectApiName: this.objectApiName,
                actionName: 'view'
            }
        });
    }
    handleCancel(){
        const closeAction = new CloseActionScreenEvent();
        this.dispatchEvent(closeAction);
    }
    
    selectAll(event) {
        let varName = event.currentTarget.dataset.var;
        this.investorTotalList=[];
        var isError = false;
        if (this.headerResultsMap.has(varName)) {
            if(this.headerResultsMap.get(varName).length <= 5){
                this.headerResultsMap.get(varName).forEach(opt => opt.selected = true);
            }
            else{
                isError = true;
            }
        }
 
        if (varName.includes('Investors')) {
            if(this.headerResultsMap.get('Investors').length <= 5){
                this.headerResultsMap.get('Investors').forEach(opt => opt.selected = true);
                this.headerResultsMap.set('Investors', this.headerResultsMap.get('Investors'));
                this.headerResultsMap.get('Investors').forEach(item => {
                    console.log('item.Id:',item.Id);
                    this.investorTotalList.push(item.Id); 
                });
            }
            else{
                isError = true;
            }
        } 
        
        for(var h=0;h<this.headerVal.length;h++){
            for(var k=0;k<this.headerVal[h].subHdr.length;k++){
                if(this.headerVal[h].subHdr[k].headerName == varName){
                    this.headerVal[h].subHdr[k].headerData = this.headerResultsMap.has(varName) ? this.headerResultsMap.get(varName) : null
                }
            }
        } 
        if(isError == true){
            const event = new ShowToastEvent({
                    title: 'Error',
                    message: 'You are not allowed to select more than 5 investors',
                    variant: 'error'
                });
                this.dispatchEvent(event);
        }
    }
    unselectAll(event) {
        let varName = event.currentTarget.dataset.var;
        this.investorTotalList=[];
        if (this.headerResultsMap.has(varName)) {
            this.headerResultsMap.get(varName).forEach(opt => opt.selected = false);
        }
        if (varName.includes('Investors')) {
           this.headerResultsMap.get('Investors').forEach(opt => opt.selected = false);
           this.headerResultsMap.set('Investors', this.headerResultsMap.get('Investors'));
        } 
         
        for(var h=0;h<this.headerVal.length;h++){
            for(var k=0;k<this.headerVal[h].subHdr.length;k++){
                if(this.headerVal[h].subHdr[k].headerName == varName){
                    this.headerVal[h].subHdr[k].headerData = this.headerResultsMap.has(varName) ? this.headerResultsMap.get(varName) : null
                }
            }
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
            if(varName.includes('Investors')){
                this.headerResultsMap.set('Investors'+'-'+this.RoleName+'-'+this.MainTab, this.invDatas);
            }
            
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
}