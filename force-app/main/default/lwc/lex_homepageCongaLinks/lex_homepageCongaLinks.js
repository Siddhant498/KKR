import { LightningElement, track, wire } from 'lwc';
import getFilteredLinks from '@salesforce/apex/LEX_CongaLinks_Controller.getFilteredLinks';

export default class LEX_CongaLinks extends LightningElement {
    @track links = [];
    @track filteredLinks = [];

    @wire(getFilteredLinks)
    wiredLinks({ error, data }) {
        if (data) {
            this.links = data;
            this.filteredLinks = data;
        } else if (error) {
            console.error('Error fetching links:', error);
        }
    }

    handleSearch(event) {
        const searchKey = event.target.value.toLowerCase();
        this.filteredLinks = this.links.filter(link => 
            link.Label__c.toLowerCase().includes(searchKey)
        );
    }

    handleOpenLink(event) {
        window.open(event.target.dataset.url, '_blank');
    }
}