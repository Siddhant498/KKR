import { LightningElement, api, wire, track } from 'lwc';
import getMarketsHubCallNotes from '@salesforce/apex/KCSMarketsHubCallNotesCtrl.getMarketsHubCallNotes';

const columns = [
    {
        label: 'External ID',
        fieldName: 'externalIdUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'ExternalId' }, 
            target: '_blank' 
        }
    },
    { label: 'Note Date', fieldName: 'KCSNoteDate', type: 'date' },
    { label: 'Call Note Detail', fieldName: 'KCSCallNoteDetail', type: 'text' },
];

export default class MarketsHubCallNotesTable extends LightningElement {
    @api recordId; // Account record ID
    columns = columns;
    error;
    isLoading = false;
    totalRecords = 0;
    recordsToDisplay = [];
    offset = 0;
    limit = 10; // Number of records to load per batch

    connectedCallback() {
        this.loadMoreData();
    }

    loadMoreData() {
        this.isLoading = true;
        getMarketsHubCallNotes({ accountId: this.recordId, limitSize: this.limit, offset: this.offset })
            .then(result => {
                if (result) {
                    this.totalRecords = result.totalRecords;
                    
                   let filteredData = result.records;
                   filteredData = filteredData.map(record => {
                        return {
                            ...record,
                            externalIdUrl: `/${record.ID}` 
                        };
                    });

                    
                    this.recordsToDisplay = [...this.recordsToDisplay, ...filteredData];
                    //this.offset += this.limit;
                }
                this.isLoading = false;
            })
            .catch(error => {
                this.error = error.body.message;
                console.log('Error: ', this.error);
                this.isLoading = false;
            });
    }

    handleLoadMore(event) {
        if (this.recordsToDisplay.length >= this.totalRecords) {
            console.log('Total count: ',this.totalRecords);
            event.target.isLoading = false;
            return;
        }
        
        event.target.isLoading = true;

        this.offset += this.limit;
        this.loadMoreData();
    }
}