import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import createCampaignFromFundGroup from '@salesforce/apex/RIOCampaignAction_Controller.createCampaignFromFundGroup';
import { reduceErrors } from 'c/lwcUtils';

export default class FundGroupCreateCampaign extends NavigationMixin(LightningElement) {
    @api recordId;
    @api invoke() {
        createCampaignFromFundGroup({ idFundGroup: this.recordId })
            .then((result) => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success!',
                        variant: 'success',
                        message:
                            'Campaign created successfully.\nCreation of Campaign Funds, Investors and Contacts has started. '
                    })
                );
                // View new Campaign record
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: result.Id,
                        objectApiName: 'Campaign',
                        actionName: 'view'
                    }
                });
            })
            .catch((error) => {
                console.error(error);
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error!',
                        variant: 'error',
                        message: reduceErrors(error).join('\n')
                    })
                );
            });
    }
}