import { LightningElement, api, track } from 'lwc';
import fetchTableData from '@salesforce/apex/KcsDatatabeForCAA_Ctrl.fetchTableData';
export default class KcsDatatableForCAA extends LightningElement {
    @api tableName;
    @api recordId;
    @track data = [];
    @track error;

    connectedCallback() {
        this.loadData();
    }

    loadData() {
        if (!this.tableName || !this.recordId) {
            this.error = 'Please provide a valid table name and record ID.';
            return;
        }

        fetchTableData({ tableName: this.tableName, recordId: this.recordId })
            .then((result) => {
                console.log('Rsult', result);
                this.data = result;
            })
            .catch((error) => {
                this.error = error.body.message;
                console.error('Error fetching table data:', error);
            });
    }
}