import { LightningElement, api } from 'lwc';
import { FlowNavigationNextEvent, FlowNavigationBackEvent, FlowNavigationFinishEvent } from 'lightning/flowSupport';

export default class KcsCustomFlowFooter extends LightningElement {
    @api isLastScreen = false; 
    @api isFirstScreen = false; 
    @api isValidationScreen = false;
    @api ObjectName;
    @api recordId;//parent record id

    get nextOrSaveLabel() {
        return this.isLastScreen ? 'Save' : 'Next';
    }


    handleNextOrSave() {
        this.dispatchEvent(new FlowNavigationNextEvent());
    }

    handlePrevious() {
        this.dispatchEvent(new FlowNavigationBackEvent()); 
    }

    handleCancel() {
        console.log('this.recordId',this.recordId);
       
        if(this.ObjectName==null)
        {
            window.history.back();
        } else if(this.ObjectName != null) { // START : KS1-3682 Changes
            window.location.href = window.location.origin + '/lightning/r/' + this.recordId + '/view'  ;
        }
        // END : KS1-3682 Changes
       
    }
}