import { LightningElement, wire, api,track } from 'lwc';
import {getRecord} from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getExternalObjectInfo from '@salesforce/apex/ExternalObjectIntegration.getExternalObjectInfo';
import getTheNewExternalRecordInfo from '@salesforce/apex/ExternalObjectIntegration.getTheNewExternalRecordInfo';
import searchForExternalRecords from '@salesforce/apex/ExternalObjectIntegration.searchForExternalRecords';
import getRecordsForSearchComponent from '@salesforce/apex/ExternalObjectIntegration.getRecordsForSearchComponent';
import compositeCalloutToExternalSource from '@salesforce/apex/ExternalObjectIntegration.compositeCalloutToExternalSource';

import { NavigationMixin } from 'lightning/navigation';
import ACCOUNT_NAME from '@salesforce/schema/Account.Name';
import ACCOUNT_WEBSITE from '@salesforce/schema/Account.Website';
import ACCOUNT_ID from '@salesforce/schema/Account.Id';
import ACCOUNT_BILLINGCOUNTRY from '@salesforce/schema/Account.HQ_Country__c';
import ACCOUNT_NGT_COMPANY from '@salesforce/schema/Account.NGT_Company__c';
import ACCOUNT_EXTERNAL_RELATIONSHIP_UNLINK from '@salesforce/schema/Account.EXT_Unlink__c';

//To be removed.
// import CONSUMER_KEY from '@salesforce/label/c.NGT_Consumer_Key';
// import CONSUMER_SECRET from '@salesforce/label/c.NGT_Consumer_Secret';
// import USERNAME from '@salesforce/label/c.NGT_Username';
// import PASSWORD from '@salesforce/label/c.NGT_Password';

const FIELDS = [ACCOUNT_ID,ACCOUNT_NAME,ACCOUNT_WEBSITE,ACCOUNT_BILLINGCOUNTRY,ACCOUNT_NGT_COMPANY,ACCOUNT_EXTERNAL_RELATIONSHIP_UNLINK];

export default class ExternalIntegrationMainComponent extends NavigationMixin(LightningElement) {

    //<---------Variables SECTION-------------->
    @api recordId;

    get boxSize(){
        return this.boxSizeOnBaseComponent? this.boxSizeOnBaseComponent:this.boxSizeOnSearchComponent;
    }

    // <---Variables for BASE COMPONENT---->    
    // Setting the value to "True" on load

    showBaseComponent = true;
    showButton = true;
    titleName = 'Associated Companies in NGT CRM';
    buttonNameToSearch;
    // noMatchFound = false;
    boxSizeOnBaseComponent = '100px';

    // <---Variables for SEARCH COMPONENT---->
    showSearchComponent = false;
    boxSizeOnSearchComponent;

    // <--Variables for the SPINNER COMPONENT---->
    showSpinner = false;
    @track spinnerText;

    //<---Variables for TABLE COMPONENT with NGT Data ONLY----->
    @track companyName;
    @track website;
    @track billingCountry;
    unlinkRelationship;
    @track companyRecordWithExtRecordFromApex={};
    showTableComponentWithExternalObject = false;

    //<---Variables for TABLE COMPONENT with NGT Data and Other Company records--->
    @track companyRecordForSearchComponent;
    @track companiesFromSearchComponent;
    @track recordPlaceHolder;
    showTableFromSearchComponent=false;

    //<---Variable to show if no results were found--->
    messageFound = false;
    msgForNotFound;
    messageForLikelyMatch;
    msgForLikelyMatch;

    //<---Variable for callout --->
    @track urlToAuthenticate;

    //Function to close Base Component and open Search Component
    openSearchComponent(){
        this.showSearchComponent = true;
        this.findLikelyMatches(this.companyName, this.website, this.billingCountry);
        this.showBaseComponent = false;
        this.showTableComponentWithExternalObject = false;
        this.boxSizeOnSearchComponent = '150px';
        this.boxSizeOnBaseComponent = '';
        if(Object.keys(this.companyRecordWithExtRecordFromApex).length === 0 && this.companyRecordWithExtRecordFromApex.constructor === Object){
            this.showTableFromSearchComponent = false;
        }else{
            // console.log('companyRecordWithExtRecordFromApex: ' + this.companyRecordWithExtRecordFromApex);
            
            // this.companyRecordForSearchComponent = this.companyRecordWithExtRecordFromApex;

        }
        // if(this.companyRecordWithExtRecordFromApex && Object.keys(this.companyRecordWithExtRecordFromApex).length>0){
        //     this.showTableFromSearchComponent = true;
        // }else{
        //     this.showTableFromSearchComponent = false;
        // }
    }
    //Function to close Search Component and open Base Component
    openBaseComponent(){
        this.showBaseComponent = true;
        this.showSearchComponent = false;
        this.boxSizeOnBaseComponent = '100px';
        this.boxSizeOnSearchComponent = '';
        this.showTableFromSearchComponent = false;
        this.messageFound = false;
        this.showButton = true;
        this.companiesFromSearchComponent = [];
        // this.companiesFromSearchComponent = null;
        // this.companyRecordForSearchComponent = {};
        // this.noMatchFound = true;
        if(Object.keys(this.companyRecordWithExtRecordFromApex).length === 0 && this.companyRecordWithExtRecordFromApex.constructor === Object){
            this.buttonNameToSearch = 'Search';
        }else{
            this.buttonNameToSearch = 'Switch';
        }
        //Test for James
        this.messageForLikelyMatch = false;
        if(this.companyRecordWithExtRecordFromApex && Object.keys(this.companyRecordWithExtRecordFromApex).length>0){
            this.showTableComponentWithExternalObject = true;
            // this.noMatchFound = false;
        }else{
            this.showTableComponentWithExternalObject = false;
        }
    }

    openSpinnerComponent(event){
        // console.log('msg: '+ event.detail.msg);
        this.spinnerText = event.detail.msg?event.detail.msg:'Searching for NGT Companies....';
        this.showSpinner = true;
    }

    stopSpinnerComponent(){
        this.showSpinner = false;
    }

    showResultsFromSearchComponent(event){
        this.showSpinner = event.detail.showSpinner;
        this.companiesFromSearchComponent = event.detail.companies;
        if(this.companiesFromSearchComponent==='Nothing found'){
           this.messageFound = true;
           this.msgForNotFound = 'Please input search criteria';
           this.buttonNameToSearch = 'Search';
           this.messageForLikelyMatch = false;
        }else if(this.companiesFromSearchComponent === 'Name/Website missing'){
            this.messageFound = true;
            this.msgForNotFound = 'Please input a name / website as well.';
            this.buttonNameToSearch = 'Search';
            this.messageForLikelyMatch = false;
        }else if(this.companiesFromSearchComponent === 'Clear'){
            this.messageFound = false;
            this.msgForNotFound = '';
            this.buttonNameToSearch = 'Search';
            this.messageForLikelyMatch = false;
            this.companyRecordForSearchComponent = null;
        }
        else if(this.companiesFromSearchComponent.length===0){
            if(Object.keys(this.companyRecordWithExtRecordFromApex).length === 0 && this.companyRecordWithExtRecordFromApex.constructor === Object){
                this.messageFound = true;
                this.msgForNotFound = 'No matches found. Please update the criteria, and search again.';
                this.buttonNameToSearch = 'Search';
                this.companyRecordForSearchComponent = null;
                this.showTableFromSearchComponent = false;
                //Test for James
                this.messageForLikelyMatch = false;
            }else{
                this.companyRecordForSearchComponent = this.companyRecordWithExtRecordFromApex;
                this.showTableFromSearchComponent = true;
                this.refreshPage();
            }
        }else{
            this.messageFound = false;
            this.showTableFromSearchComponent = true;
            this.buttonNameToSearch = 'Search';
            // this.noMatchFound = false;
            // //Test for James
            this.messageForLikelyMatch = true;
            this.msgForLikelyMatch = 'To see additional matches, please update the criteria and search again.';
        }
    }

    showHideComponent(event){
        if(event.detail.name==='Unlink'){
            this.showBaseComponent = false;
            this.showButton = true;
            this.buttonNameToSearch = 'Search';
            this.showTableComponentWithExternalObject = false;
            this.companyRecordWithExtRecordFromApex={};
            this.companyRecordForSearchComponent = null;
            // this.noMatchFound = false;
            // this.messageFound = true;
            this.showSearchComponent = true;
            // this.msgForNotFound = 'Please update the criteria, and search again.';
            this.findLikelyMatches(this.companyName,this.website,this.billingCountry);
        }else if((event.detail.name==='Link')||(event.detail.name==='Switch')){
            this.showTableFromSearchComponent = false;
            this.showSearchComponent = false;
            this.showBaseComponent = true;
            // this.noMatchFound = false;
            //Search for the new external record, and update
            getTheNewExternalRecordInfo({externalId:event.detail.externalId}).then(result=>{
                //Update the companyRecordWithExtRecordFromApex field.
                this.companyRecordWithExtRecordFromApex = result;
                this.companyRecordForSearchComponent = result;
                //Make the showTableComponentWithExternalObject available.
                this.showBaseComponent = true;
                this.buttonNameToSearch = 'Switch'
                this.showButton = true;
                this.showTableComponentWithExternalObject = true;
                // this.noMatchFound = false;
                //Test for James
                this.messageForLikelyMatch = false;
            });
        }
    }

    @wire(getRecord,{recordId:'$recordId',fields:FIELDS})
    getAccountInfo({data,error}){
        if(data){
            this.companyName = data.fields.Name.value==null?'':data.fields.Name.value;
            this.website = data.fields.Website.value==null?'':data.fields.Website.value;
            this.billingCountry = data.fields.HQ_Country__c.value==null?'':data.fields.HQ_Country__c.value;
            this.recordWithNGT= data.fields.NGT_Company__c.value?data.fields.NGT_Company__c.value:'';
            this.unlinkRelationship = data.fields.EXT_Unlink__c.value;
            console.log('NGTRecordValue: ' + JSON.stringify(this.recordWithNGT));
            if(this.recordWithNGT && this.recordWithNGT!='2022'){
                console.log('Entered 1');
                this.findExternalRecordFromLinkedRec(this.recordWithNGT);
            }else if(!this.recordWithNGT && this.unlinkRelationship===false){
                console.log('Entered 2');
                this.findExternalRecordUsingParams(this.companyName,this.website,this.billingCountry);
            }else if(!this.recordWithNGT && this.unlinkRelationship === true){
                console.log('Entered 3');
                this.findLikelyMatches(this.companyName,this.website, this.billingCountry);
            }
        }
        if(error){
            this.processErrorMessage(error);
        }
    }

    findExternalRecordFromLinkedRec(externalRecordId){
        if(externalRecordId!=null && !!externalRecordId){
            getExternalObjectInfo({externalId:externalRecordId}).then(result=>{
                if(result){
                    this.companyRecordWithExtRecordFromApex = result;
                    // console.log('RESULT companyRecordWithExtRecordFromApex: ' + JSON.stringify(this.companyRecordWithExtRecordFromApex))
                    // this.companiesFromSearchComponent=[];
                    this.showBaseComponent = true;
                    this.buttonNameToSearch = 'Switch'
                    this.showButton = true;
                    this.showTableComponentWithExternalObject = true;
                    // this.noMatchFound = false;
                    this.messageFound = false;
                    this.showSearchComponent = false;
                    this.messageForLikelyMatch = false;
                    this.showTableFromSearchComponent = false;

                    if(!this.companiesFromSearchComponent){
                        getRecordsForSearchComponent({name:this.companyName,website:this.website,billingCountry:this.billingCountry}).then(result=>{
                            if(result.length>0){
                                console.log('Inside the findExternalRecordFromLinkedRec')
                                console.log('Inside getRecordsForSearchComponent')
                                this.companyRecordForSearchComponent = this.companyRecordWithExtRecordFromApex;
                                this.companiesFromSearchComponent = result;
                                // console.log('Company Records For Search Component: ' + this.companiesFromSearchComponent)
                                this.companyRecordForSearchComponent = this.companyRecordWithExtRecordFromApex;
                                console.log('Company Record For Search Component: ' + this.companyRecordForSearchComponent)
                            }else{
                                console.log('Outside of getRecordsForSearchComponent')
                                this.companyRecordForSearchComponent = this.companyRecordWithExtRecordFromApex;
                                console.log('Company Record For Search Component: ' + this.companyRecordForSearchComponent);
                                console.log('Company Record For companyRecordWithExtRecordFromApex: ' + this.companyRecordWithExtRecordFromApex);
   
                            }
                            // console.log('Company Record With Ext Record: ' + this.companyRecordWithExtRecordFromApex)
                        }).catch(error=>{
                            // console.log('Error: '+ JSON.stringify(error));
                            this.processErrorMessage(error);
                        });
                    }
                    // this.companyRecordForSearchComponent = this.companyRecordWithExtRecordFromApex;
                }
            }).catch(error=>{
                this.processErrorMessage(error);
            })
        }
    }

    findExternalRecordUsingParams(name,website,billingCountry){
        // console.log('Name: '+ name + ' HQ Country: '+ billingCountry + 'Website: ' + website);
        //Search for External Record based on the parameters.
        this.buttonNameToSearch = 'Search';
        searchForExternalRecords({name:name,website:website,billingCountry:billingCountry,recordId:this.recordId}).then(result=>{
            if(result){
                //Save the result to companyRecordWithExtRecordFromApex
                this.companyRecordWithExtRecordFromApex = result;
                this.showBaseComponent = true;
                this.buttonNameToSearch = 'Switch'
                this.showTableComponentWithExternalObject = true;
                // this.noMatchFound = false;
                //Test for James
                this.messageForLikelyMatch = false;
                //Update to external system
                // this.createBodyForExternalCallout();
                //Check if both linked and other companies would be added
                // this.findLikelyMatches(this.companyName,this.website,this.billingCountry);
                
                //Constructing a body to do a callout
                const body={
                        allOrNone:false,
                        records:[{
                        attributes:{
                            type:'Account'
                        },
                        id:this.companyRecordWithExtRecordFromApex.ExternalId,
                        Polaris_Company__c:this.recordId
                    }]
                };
            
                this.performCallout(body);
            }else{
                this.findLikelyMatches(this.companyName,this.website, this.billingCountry);
            }
        }).catch(error=>{
            console.log('Error: '+ JSON.stringify(error));
            this.processErrorMessage(error);
        });
    }

    findLikelyMatches(name,website,billingCountry){
        // console.log('Inside findLikelyMatch -> Name: '+ name + ' HQ Country: '+ billingCountry + 'Website: ' + website);
        getRecordsForSearchComponent({name:name,website:website,billingCountry:billingCountry}).then(result=>{
            if(result.length>0){
                console.log('Result length: ' + result.length);
                this.companiesFromSearchComponent = result;
                this.showBaseComponent = false;
                this.showSearchComponent = true;
                this.showTableFromSearchComponent = true;

                //Test For James
                this.messageFound = false;
                this.messageForLikelyMatch = true;
                this.msgForLikelyMatch = 'To see additional matches, please update the criteria and search again.';
            }else if(Object.keys(this.companyRecordWithExtRecordFromApex).length === 0 && this.companyRecordWithExtRecordFromApex.constructor === Object){
                this.showBaseComponent = false;
                this.showButton = false;
                this.showTableComponentWithExternalObject = false;
                // this.noMatchFound = false;
                this.messageFound = false;
                this.showSearchComponent = true;
                this.messageForLikelyMatch = false;
                this.showTableFromSearchComponent = false;
                this.messageFound = true;
                this.msgForNotFound = 'No matches found. Please update the criteria, and search again.';
            }else{
                // console.log('Outside of getRecordsForSearchComponent')
                this.companyRecordForSearchComponent = this.companyRecordWithExtRecordFromApex;
                // console.log('Company Record For Search Component: ' + JSON.stringify(this.companyRecordForSearchComponent));
                // console.log('Company Record For companyRecordWithExtRecordFromApex: ' + JSON.stringify(this.companyRecordWithExtRecordFromApex));
                this.showTableFromSearchComponent = true;
                this.messageFound = false;
                this.messageForLikelyMatch = true;
                this.msgForLikelyMatch = 'To see additional matches, please update the criteria and search again.';
            }

        }).catch(error=>{
            console.log('Error: '+ JSON.stringify(error));
            this.processErrorMessage(error);
        });
    }

    clearTableHandler(){
        this.showTableFromSearchComponent = false;
        this.companiesFromSearchComponent = false;
    }

    processErrorMessage(message){
        // console.log('Error Message: '+ message);
        let errorMessage = '';
        if(message){
            if(message.body){
                if(Array.isArray(message.body)){
                    errorMessage = message.body.map(e=>e.message).join(', ');
                }else if(typeof message.body.message === 'string'){
                    errorMessage = message.body.message;
                }
            }
        }
        this.showToast('Error!',errorMessage,'error');
    }

    refreshPage(){
        // console.log('Inside the Refresh Page function')
        eval("$A.get('e.force:refreshView').fire();");
    }

    performCallout(data){
        // console.log('BODY TO SEND: '+ JSON.stringify(data));
        let dataToSend = JSON.stringify(data);
        compositeCalloutToExternalSource({body:dataToSend}).then(result=>{
            console.log('Success');
        }).catch(error=>{
            console.log('Error: '+ error);
        }); 
    }

    performCalloutHandler(event){
        let eventToSend = JSON.stringify(event.detail.body);
        compositeCalloutToExternalSource({body:eventToSend}).then(result=>{
            console.log('Success');
        }).catch(error=>{
            console.log('Error');
        });
    }


    showToast(title,message,variant){
        this.dispatchEvent(new ShowToastEvent({
            title:title,
            message: message,
            variant: variant
        }))
    }

}