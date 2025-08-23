import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';


export default class KcsInelligibleAttributeType extends LightningElement {
    @api records;
    @track selectedRecords = [];
    @track reason = '';

    connectedCallback() {
        this.removeDuplicates();
    }

    removeDuplicates() {
        const recordSet = new Set();
        this.records = this.records.filter(record => {
            if (recordSet.has(record.Id)) {
                return false; // Duplicate found, do not include in uniqueRecords
            } else {
                recordSet.add(record.Id);
                return true; // Unique record, include in uniqueRecords
            }
        });
    }

    handleReasonChange(event) {
        this.reason = event.target.value;
    }

    handleRecordSelect(event) {
        const recordId = event.target.dataset.id;
        if (this.selectedRecords.includes(recordId)) {
            this.selectedRecords = this.selectedRecords.filter(id => id !== recordId);
        } else {
            this.selectedRecords = [...this.selectedRecords, recordId];
        }
        
    }

    handleSave() {
        
        const arrayData = Array.from(this.selectedRecords);
        if(arrayData.length > 0 && this.reason && this.reason.trim() !== ''){
            const event = new CustomEvent('senddata', {
                detail: { childData: arrayData, childNote : this.reason }
            });
            this.dispatchEvent(event);
        }else{
            const event = new ShowToastEvent({
                title: 'Error',
                message: 'You Need to Select checkbox & Provide your input in Reason',
                variant: 'error',
            });
            this.dispatchEvent(event);
        }
        
        
    }
    handleCloseModal(){
        this.dispatchEvent(new CustomEvent('close'));
    }
    /*handleOpenModal() {
        console.log('Sandesh in Modal')
        this.isModalOpen = true;
    }*/
    
}