import { LightningElement, wire } from 'lwc';
import { CurrentPageReference, NavigationMixin } from 'lightning/navigation';



export default class EmbedInfraFlow extends NavigationMixin(LightningElement) {
   
    @wire(CurrentPageReference)
    wiredPageRef(currentPageReference) {
        if (currentPageReference) {
            this.recordId = currentPageReference.state.recordId || '';
            console.log('RecordId from CurrentPageReference:', this.recordId);
            this.logRecordId();
        }
    }

    connectedCallback() {
        console.log('RecordId on load:', this.recordId);
        
    }

    logRecordId() {
        console.log('Current RecordId:', this.recordId);
    }

    get inputVariables() {
        const inputVars = [
            {
                name: 'typeOfDeal',
                type: 'String',
                value: 'Infrastructure',
            },
            {
                name: 'recordId',
                type: 'String',
                value: this.recordId,
            },
        ];

        console.log('Input Variables:', JSON.stringify(inputVars));
        return inputVars;
    }

    handleStatusChange(event) {
        console.log('Status is ', event.detail.status);
        console.log(
            'outputVariables are ',
            JSON.stringify(event.detail.outputVariables)
        );
        const recordIdVariable = event.detail.outputVariables.find(
            (variable) => variable.name === 'recordId'
        );
    
        if (recordIdVariable) {
            console.log('RecordId from outputVariables:', recordIdVariable.value);
        }
    
        if (event.detail.status === 'FINISHED') {
            console.log('Flow Completed');
            this.navigateToRecordPage();
        }
        
    }

    navigateToRecordPage() {
        // Use NavigationMixin.Navigate
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.recordId,
                actionName: 'view',
            },
        });
    }
}