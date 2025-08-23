import { api, track} from 'lwc';

import LightningModal from 'lightning/modal';

import { deleteRecord } from 'lightning/uiRecordApi';


export default class KcsRelationshipDeleteModal extends LightningModal {

    @api relationshipId;

    @track title = 'Delete KKR Relationship?';
    @track deleteMessage = 'Are you sure you want to delete this KKR Relationship?';

    handleCloseClick() {
        this.close('canceled');
    }

    handleDelete() {
        deleteRecord(this.relationshipId)
            .then(() => {
                this.close('deleted');
            }).catch(error=>{
               this.close({
                 status : 'error',
                 message : 'You don\'t have permission to delete this record'
               });
            });
    }
}