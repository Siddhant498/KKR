import { LightningElement, track, wire } from 'lwc';
import getCustomMetadataRecords from '@salesforce/apex/KCSCustomMetadataController.getHomePageDashboard';

const columns = [
    {
        label: 'Dashboard Links',
        fieldName: 'KCS_Custom_URL__c',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'Name' },
            target: '_blank'
        }
    }
];

export default class KcsHomePageDashboardQuickLinks extends LightningElement {
    @track customMetadata;
    @track error;
    columns = columns;
    tabName;

    @wire(getCustomMetadataRecords)
    wiredMetadata({ error, data }) {
        if (data) {
            this.customMetadata = data.map(record => ({
                Id: record.Id,
                Name: record.KCS_URL_Caption__c,
                KCS_Custom_URL__c: record.KCS_Custom_URL__c
            }));
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.customMetadata = undefined;
        }
    }

    handleRowAction(event) {
        const row = event.detail.row;
        window.open(row.KCS_Custom_URL__c, '_blank');
    }

}