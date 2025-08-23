import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
//import { CloseActionScreenEvent } from 'lightning/actions';
import { reduceErrors } from 'c/lwcUtils';
import addPromptFunds from '@salesforce/apex/AddPromptFundsCTRL.addPromptFunds';

export default class LwcAddPromptFunds extends NavigationMixin(LightningElement) {
    @api recordId;
    isLoading = false;
    isSuccess = false;
    fundsAdded = [];

    closeQuickAction() {
        //this.dispatchEvent(new CloseActionScreenEvent());
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.recordId,
                actionName: 'view'
            }
        });
    }

    handleFundClick(event) {
        const id = event.target.dataset.id;
        this[NavigationMixin.GenerateUrl]({
            type: 'standard__recordPage',
            attributes: {
                recordId: id,
                actionName: 'view'
            }
        }).then((url) => {
            window.open(url);
        });
    }

    connectedCallback() {
        this.isLoading = true;
        addPromptFunds({ recordId: this.recordId })
            .then((result) => {
                this.isLoading = false;
                if (result.length === 0) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Warning!',
                            variant: 'info',
                            message: `No additional prompt funds found to add to the campaign.`
                        })
                    );
                    this.closeQuickAction();
                    return;
                }
                let fundsAdded = [];
                for (let campaignFund of result) {
                    fundsAdded.push(campaignFund.Fund__r);
                }
                this.fundsAdded = fundsAdded;
                this.isSuccess = true;
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success!',
                        variant: 'success',
                        message: `Successfully added ${fundsAdded.length}  funds to the campaign.`
                    })
                );
            })
            .catch((error) => {
                this.isLoading = false;
                console.error(error);
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error!',
                        variant: 'error',
                        message: reduceErrors(error).join('\n')
                    })
                );
                this.closeQuickAction();
            });
    }
}