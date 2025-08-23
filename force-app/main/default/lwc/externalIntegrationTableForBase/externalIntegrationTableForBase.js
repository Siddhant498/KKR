import { LightningElement,api } from 'lwc';
import unlinkExternalRecord from '@salesforce/apex/ExternalObjectIntegration.unlinkExternalRecord';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class ExternalIntegrationTableForBase extends LightningElement {
    @api recordId;
    @api companyFoundFromMainComponent;
    dataToBeDisplayed;

    connectedCallback(){
        this.displayRecordWithMainComponentOnTable(this.companyFoundFromMainComponent);
    }
    renderedCallback(){
        this.refreshPage();
    }

    displayRecordWithMainComponentOnTable(data){
        // console.log('Data before: '+ JSON.stringify(data));
        const tempObject = Object.assign({},data);
        let tempArray = [];
        tempArray.push(tempObject);
        tempArray.forEach(record=>{
            record.linkedData = 'Unlink';
            record.linkToDetails = window.location.origin + '/' + record.Id;
            record.linkClass = 'slds-button slds-button_brand slds-button_destructive';
            record.rowClass='colorClass'
        })
        // console.log('Data after: '+ JSON.stringify(tempArray));
        this.dataToBeDisplayed = tempArray;
        //Call the custom event to refresh the page
        this.refreshPage();

        //Comment the below code, and update from Apex itself.
        // this.performCallout(data.ExternalId,this.recordId);

        // if(!this.body){
        //     this.performCallout(data.ExternalId,this.recordId);
        // }
        
    }

    get accounts(){
        return this.dataToBeDisplayed;
    }

    refreshPage(){
        const refreshPage = new CustomEvent('refreshpage');
        this.dispatchEvent(refreshPage);
    }

    unLinkData(event){
        // event.preventDefault();
        const dataToUnlink = {
            ExternalId: event.currentTarget.dataset.externalid,
            Name__c: event.currentTarget.dataset.companyname,
            Name:event.currentTarget.dataset.name
        }
        this.sendData(dataToUnlink);
    }

    sendData(data){
        //Call the custom event to show spinner
        const showSpinner = new CustomEvent('showspinner',{
            detail:{
                msg:'Unlinking the NGT Company record.....'
            }
        });
        this.dispatchEvent(showSpinner);
        //Using the External Id and Name, update the account record.
        unlinkExternalRecord({recordId:this.recordId}).then(result=>{
            if(result==='SUCCESS'){
                //Call the custom event to stop spinner
                const stopSpinner = new CustomEvent('stopspinner');
                this.dispatchEvent(stopSpinner);
                //Show a toast stating that the record was unlinked.
                var message = data.Name__c + ' ' + 'account has been unlinked successfully!';
                this.showToast('Success!',message,'success');
                //Refresh the record automatically.
                this.showHideComponents(data.Name);
                //Perform the callout.
                this.performCallout(data.ExternalId,null);
            }else{
                const stopSpinner = new CustomEvent('stopspinner');
                this.dispatchEvent(stopSpinner);
                this.showToast('Error!',result,'error');
            }
        })
    }

    performCallout(externalId,recordId){
        const body={
            allOrNone:false,
            records:[{
                attributes:{
                    type:'Account'
                },
                id:externalId,
                Polaris_Company__c:recordId
            }]
        };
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

    showHideComponents(name){
        //Create a custom event to refresh the page.
        const showHideComponents = new CustomEvent('showhidecomponents',{
            detail:{
                name:name
            }
        });
        this.dispatchEvent(showHideComponents);
    }
}