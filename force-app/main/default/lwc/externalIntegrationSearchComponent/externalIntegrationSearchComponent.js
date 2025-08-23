import { LightningElement,api } from 'lwc';
import getRecordsForSearchComponent from '@salesforce/apex/ExternalObjectIntegration.getRecordsForSearchComponent';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class ExternalIntegrationSearchComponent extends LightningElement {
    @api titleName
    minLength = 2;
    @api companyName;
    @api website;
    @api billingCountry;
    foundCompanies;

    // connectedCallback(){
    //     // console.log(this.companyName + ' ' + this.website + ' ' + this.billingCountry);
    //     // this.searchForCompanies();
    // }

    inputHandler(event){
        const {name,value} = event.target;
        // console.log(value);
        if(name==='companyName'){
            this.companyName=value;
        }else if(name==='companyWebsite'){
            this.website=value;
        }else if(name==='companyCountry'){
            this.billingCountry = value;
        }
        // console.log('Name: ' + this.companyName + ' Company Country: '+ this.billingCountry)
        if(!this.companyName||!this.website||!this.billingCountry){
            const clearTable = new CustomEvent('cleartable');
            this.dispatchEvent(clearTable);
        }
        if(event.keyCode===13){
            this.searchForCompanies();
        }
    }

    clearHandler(){
        this.companyName='';
        this.website = '';
        this.billingCountry = '';
        this.clearTable();
        this.foundCompanies='Clear';
        // console.log('Found Companies: '+ this.foundCompanies);
        this.showResultsAndHideSpinner(this.foundCompanies,false);
    }

    clearTable(){
        const clearTable = new CustomEvent('cleartable');
        this.dispatchEvent(clearTable);
    }

    searchForCompanies(){
        this.clearTable();
        // console.log(this.companyName.length + ' ' + this.website.length + ' ' + this.billingCountry)
        if(this.companyName.length === 0 && this.website.length === 0 && this.billingCountry.length === 0){
            this.foundCompanies='Nothing found';
            this.showResultsAndHideSpinner(this.foundCompanies,false);
        }else if(this.website.length === 0 && this.companyName.length === 0 && this.billingCountry.length>=1){
            this.foundCompanies='Name/Website missing';
            // console.log('Found Companies: '+ this.foundCompanies);
            this.showResultsAndHideSpinner(this.foundCompanies,false);
        }else if(this.companyName.length >=2 || this.website.length>=2 || this.billingCountry.length >=2){
            //Create a custom event to show the spinner
            // console.log('Inside the If Statement')
            const showSpinner = new CustomEvent('showspinner',{
                detail:{
                    msg:'Searching for NGT Companies.....'
                }
            });
            this.dispatchEvent(showSpinner);
            getRecordsForSearchComponent({name:this.companyName,website:this.website,billingCountry:this.billingCountry}).then(result=>{
                this.foundCompanies = result;
                // console.log('RESULT: '+ JSON.stringify(result));
                // console.log('Found Companies inside if statement: '+ this.foundCompanies);
                this.showResultsAndHideSpinner(this.foundCompanies,false);
            }).catch(error=>{
                this.processErrorMessage(error);
            });
        }else if (!this.companyName && !this.website & !this.billingCountry){
            this.foundCompanies='';
            // console.log('Inside the old If Statement')
            this.showResultsAndHideSpinner(this.foundCompanies,false);
        }else{
            // console.log('Entered here!');
        }
        // console.log('Found Companies: '+ this.foundCompanies);
    }


    //Create another custom event that would pass the companies and turn off the spinner.
    showResultsAndHideSpinner(foundCompanies,showSpinner){
        const showResultsAndHideSpinner = new CustomEvent('showresults',{
            detail:{
                companies:foundCompanies,
                showSpinner:showSpinner
            }
        });
        this.dispatchEvent(showResultsAndHideSpinner);
    }
    

    //Function to show the base component
    showBaseComponent(){
        //Create a custom event
        const showBaseEvent = new CustomEvent('baseopen');
        this.dispatchEvent(showBaseEvent);
    }

    processErrorMessage(message){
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

    showToast(title,message,variant){
        this.dispatchEvent(new ShowToastEvent({
            title:title,
            message: message,
            variant: variant
        }))
    }

}