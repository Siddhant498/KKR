import { LightningElement, wire } from 'lwc';
import { NavigationMixin, CurrentPageReference } from 'lightning/navigation';

/* KS1-4348 Changes */
export default class KcsInteractionUpdateNote extends NavigationMixin(LightningElement) {

    recordId;
    objectApiName = 'KCS_Activity__c';

    bIsLoading = true;

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
       if (currentPageReference) {
          this.recordId = currentPageReference.state?.c__recordId;
       }
    }

    handleLoad(event) {
        this.bIsLoading = false;
    }

    handleError(event) {
        this.bIsLoading = false;
        console.error('Error loading component:', event.detail);
    }


    handleSuccess(event) {
        this.bIsLoading = false;
        this.handleCancel();
        
    }

    handleSubmit(event) {
        this.bIsLoading = true;
    }

    handleCancel() {

        this[NavigationMixin.Navigate]({
        type: 'standard__recordPage',

        attributes: {
                recordId: this.recordId,
                objectApiName: 'KCS_Activity__c',
                actionName: 'view'
            }
            });
    }

}