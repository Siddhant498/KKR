import { LightningElement,api,track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import updateExternalRecord from '@salesforce/apex/ExternalObjectIntegration.updateExternalRecord';
export default class ExternalIntegrationTableDataFromSearch extends LightningElement {
    @api recordId;
    @api companiesFromSearchComponent=[];
    @api companyFoundFromMainComponent;
    @track uniqueList = [];
    dataToBeDisplayed;
    externalIdFromButton;

    connectedCallback(){
        console.log('Entered inside connected callback');
        console.log('this.companyFoundFromMainComponent: '+ JSON.stringify(this.companyFoundFromMainComponent));
        console.log('this.companiesFromSearchComponent: '+ JSON.stringify(this.companiesFromSearchComponent));
        if(this.companyFoundFromMainComponent && (this.companiesFromSearchComponent===undefined|| this.companiesFromSearchComponent.length===0)){
            console.log('Entered inside for the maincomponent if statement');
            this.displayRecordWithMainComponentOnTable(this.companyFoundFromMainComponent); 
        }else if(this.companyFoundFromMainComponent && this.companiesFromSearchComponent.length>0){
            console.log('Entered inside comparison if statement');
            if(this.companiesFromSearchComponent.length===1){
                let mainExtId = this.companyFoundFromMainComponent.ExternalId;
                let searchExtId = this.companiesFromSearchComponent[0].ExternalId
                if(mainExtId===searchExtId){
                    console.log('Entered inside next if statement for displayRecordWithMainComponentOnTable');
                    this.displayRecordWithMainComponentOnTable(this.companyFoundFromMainComponent);
                }else{
                    this.displayRecordFromSCWithMC(this.companiesFromSearchComponent, this.companyFoundFromMainComponent);
                }
            }else{
                this.displayRecordFromSCWithMC(this.companiesFromSearchComponent, this.companyFoundFromMainComponent);
            }
        }else if(!this.companyFoundFromMainComponent && this.companiesFromSearchComponent.length>0){
            // console.log('Entered inside');
            this.displayRecordFromSC(this.companiesFromSearchComponent);
        }
        //Check if the results came from main component and search component

        //Check if the total number of companies from search component > 0
        // console.log('Companies From Search: '+ JSON.stringify(this.companiesFromSearchComponent));
        // console.log('Company from Main Component: '+ JSON.stringify(this.companyFoundFromMainComponent));
    }

    renderedCallback(){
        
    }

    displayRecordWithMainComponentOnTable(data){
        console.log('Data before: '+ JSON.stringify(data));
        const tempObject = Object.assign({},data);
        let tempArray = [];
        tempArray.push(tempObject);
        tempArray.forEach(record=>{
            record.linkedData = 'Linked';
            record.linkToDetails = window.location.origin + '/' + record.Id;
            record.linkClass = 'isDisabled slds-button slds-button_brand slds-button_success';
            record.rowClass='colorClass'
        })
        console.log('Data after: '+ JSON.stringify(tempArray));
        this.dataToBeDisplayed = tempArray;
    }


    displayRecordFromSCWithMC(data,mainData){
        // console.log('Main Data: '+ JSON.stringify(mainData));
        const tempObject = Object.assign({},mainData);
        const dataArray = data.map(record=>{
            let newObject = Object.assign({},record);
            return newObject;
        });
        // console.log('Data Array: '+ JSON.stringify(dataArray));
        let tempArray = [];
        tempArray.push(tempObject);
        tempArray.push(...dataArray);
        // console.log('Temp array: '+ JSON.stringify(tempArray));
        tempArray.forEach(record=>{
            let mainExtId = mainData.ExternalId;
            let recordExtId = record.ExternalId;
            if(mainExtId===recordExtId){
                record.linkedData = 'Linked';
                record.linkToDetails = window.location.origin + '/' + record.Id;
                record.linkClass = 'isDisabled slds-button slds-button_brand slds-button_success';
                record.rowClass='colorClass'
            }else{
                record.linkedData = 'Switch';
                record.linkToDetails = window.location.origin + '/' + record.Id;
                record.linkClass = 'slds-button slds-button_brand';
            }
        });
        const arr = tempArray;
        // console.log('ARRAY: '+ JSON.stringify(arr));
        const uniqueIds = [];
        this.uniqueList = arr.filter(element => {
            // console.log('Element: '+ JSON.stringify(element));
            const isDuplicate = uniqueIds.includes(element.Id);
            if (!isDuplicate) {
                uniqueIds.push(element.Id);
                return true;
            }
            return false;
        });
        console.log(JSON.stringify(this.uniqueList))
        this.dataToBeDisplayed = this.uniqueList;
        // console.log('Data after: '+ JSON.stringify(tempArray));
    }

    displayRecordFromSC(data){
        const dataArray = data.map(record=>{
            let newObject = Object.assign({},record);
            return newObject;
        });
        // console.log('Data Array: '+ JSON.stringify(dataArray));
        let tempArray = [];
        tempArray.push(...dataArray);
        // console.log('Temp array: '+ JSON.stringify(tempArray));
        tempArray.forEach(record=>{
            record.linkedData = 'Link';
            record.linkToDetails = window.location.origin + '/' + record.Id;
            record.linkClass = 'slds-button slds-button_brand';
        });
        this.dataToBeDisplayed = tempArray;
        // console.log('Data after: '+ JSON.stringify(tempArray));
    }


    linkData(event){
        // console.log('Clicked');
        // console.log('Data ExternalId: '+ JSON.stringify(event.currentTarget.dataset.externalId));
        // console.log('Data Company Name: '+ JSON.stringify(event.currentTarget.dataset.companyname));
        // console.log('Data Name: '+ JSON.stringify(event.currentTarget.dataset.name));
        if(event.currentTarget.dataset.name==='Link'){
            let msg = 'Linking ' + event.currentTarget.dataset.companyname + '.....';
            // console.log('Inside Link Data');
            const data = {
                ExternalId: event.currentTarget.dataset.externalid,
                Name__c: event.currentTarget.dataset.companyname,
                Name:event.currentTarget.dataset.name,
                msg:msg
            };
            this.updateRecord(data);
        }else if(event.currentTarget.dataset.name==='Switch'){
            let msg = 'Switching to ' + event.currentTarget.dataset.companyname + '.....';
            const data={
                oldExternalId: this.companyFoundFromMainComponent.ExternalId,
                ExternalId: event.currentTarget.dataset.externalid,
                Name__c: event.currentTarget.dataset.companyname,
                Name:event.currentTarget.dataset.name,
                msg:msg
            };
            // console.log('JSON DATA: '+ JSON.stringify(data))
            this.updateRecord(data);
        }
    }

    updateRecord(data){
        let dataToSendForCallout = data;
        // console.log('Inside updateRecord');
        this.externalIdFromButton = data.ExternalId;
        // console.log('ExternalID inside updateRecord: '+ this.externalIdFromButton);
        //Call the custom event to show spinner
        const showSpinner = new CustomEvent('showspinner',{
            detail:{
                msg:data.msg
            }
        });
        this.dispatchEvent(showSpinner);
        //Using the External Id and Name, update the account record.
        updateExternalRecord({externalId:this.externalIdFromButton,recordId:this.recordId}).then(result=>{
            if(result==='SUCCESS'){
                // console.log('SUCCESS');
                //Call the custom event to stop spinner
                const stopSpinner = new CustomEvent('stopspinner');
                this.dispatchEvent(stopSpinner);
                //Show a toast stating that the record was unlinked.
                var message = data.Name__c + ' ' + 'account has been linked successfully!';
                this.showToast('Success!',message,'success');
                //Refresh the record automatically.
                this.showHideComponents(data.Name,this.externalIdFromButton);
                //Perform the callout. (Add the oldExternalId to the callout method)
                this.performCallout(dataToSendForCallout);
            }else{
                const stopSpinner = new CustomEvent('stopspinner');
                this.dispatchEvent(stopSpinner);
                this.showToast('Error!',result,'error');
            }
        })
    }

    performCallout(data){
        let body = {};
        if(data.Name==='Link'){
            body={
                allOrNone:false,
                records:[{
                    attributes:{
                        type:'Account'
                    },
                    id:data.ExternalId,
                    Polaris_Company__c:this.recordId
                }]
            };
        }else if(data.Name==='Switch'){
            body={
                allOrNone:false,
                records:[{
                    attributes:{
                        type:'Account'
                    },
                    id:data.ExternalId,
                    Polaris_Company__c:this.recordId
                },{
                    attributes:{
                        type:'Account'
                    },
                    id:data.oldExternalId,
                    Polaris_Company__c:null
                }]
            };
        }

        const performCalloutEvent = new CustomEvent('performcallout',{
            detail:{
                body:body
            }
        });
        this.dispatchEvent(performCalloutEvent);
    }

    showToast(title,message,variant){
        this.dispatchEvent(new ShowToastEvent({
            title:title,
            message: message,
            variant: variant
        }))
    }

    showHideComponents(name,externalId){
        //Create a custom event to refresh the page.
        const showHideComponents = new CustomEvent('showhidecomponents',{
            detail:{
                name:name,
                externalId:externalId
            }
        });
        this.dispatchEvent(showHideComponents);
    }

    get accounts(){
        return this.dataToBeDisplayed? this.dataToBeDisplayed:this.companiesFromSearchComponent;
    }


}