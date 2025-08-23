import { LightningElement,api } from 'lwc';
import createPermissionRecords from '@salesforce/apex/RIO_CreateWIPermissionsController.CreatePermissionRecords';
import { CloseActionScreenEvent } from "lightning/actions";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class CreateWiPermissions extends LightningElement {

    @api recordId;
    @api invoke(){
        console.log('@@@recordId:'+this.recordId);
        this.createPermissions();
    }
    createPermissions(){
        createPermissionRecords({inquiryId : this.recordId})
        .then((result) => {
            console.log('@@@result:'+result);
            if(result === 'Success'){
                this.showToast('Success','Permission Records Created Successfully','success');
            }else if(result === 'Contact Updated'){
                this.showToast('Success','Contact Updated Successfully','success');
            }else if(result === 'No update or insert'){
                this.showToast('info','No InquiryInvestorFunds and Phone number does not exist on inquiry','warning');
            }else{
                this.showToast('Something went wrong',result,'error');
            }
            this.closeAction();
        }).catch((error) => {
            this.showToast('Something went wrong',error.body.message,'error');
            this.closeAction();
        });
    }
    showToast(title, message, variant){
        const event = new ShowToastEvent({
            title : title,
            message : message,
            variant : variant
        });
        this.dispatchEvent(event);
    }
    closeAction() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }
}