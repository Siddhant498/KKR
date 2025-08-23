import { LightningElement, api, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getEngagementDeals from '@salesforce/apex/EngagementDealController.getEngagementDeals';

const columns = [
    { label: 'Deal Name', fieldName: 'name', type: 'text' },
    { label: 'Deal Code', fieldName: 'code', type: 'text' },
    { label: 'Deal Status', fieldName: 'status', type: 'text' },
    { label: 'Deal Team', fieldName: 'team', type: 'text', wrapText: true }
];

export default class EngagementDeals extends NavigationMixin(LightningElement) {
    @api
    recordId;
    deals = [];
    columns = columns;

    connectedCallback() {
        this.fetchEngagementDeals();
    }

    fetchEngagementDeals() {
        console.log(this.recordId);
        getEngagementDeals({ engagementId: this.recordId })
            .then(result => {
                console.log(result);
                this.deals = result.map(record => {
                    let deal = {};
                    if (record.Deal__r) {
                        deal.name = record.Deal__r.Name;
                        deal.code = record.Deal__r.SAP_Deal_Code__c;
                        deal.status = record.Deal__r.CT_PE__Status__c;
                        deal.team = record.Deal__r.Deal_Team_Short__c;
                        deal.recordId = record.Deal__r.Id;
                    } else if (record.NGT_Deal__r) {
                        deal.name = record.NGT_Deal__r.Name__c;
                        deal.code = null;
                        deal.status = record.NGT_Deal__r.CT_PE_Status_c__c; 
                        deal.team = record.NGT_Deal__r.CT_PE_Related_Team_Members_c__c; 
                        deal.recordId = record.NGT_Deal__r.Id;
                    } else if (record.Markets_Hub_Deal__r) {
                        deal.name = record.Markets_Hub_Deal__r.Name__c;
                        deal.code = record.Markets_Hub_Deal__r.Deal_Code_c__c;
                        deal.status = record.Markets_Hub_Deal__r.StageName__c;
                        deal.team = record.Markets_Hub_Deal__r.Deal_Team_c__c;
                        deal.recordId = record.Markets_Hub_Deal__r.Id;
                    }
                    console.log(deal);
                    return deal;
                });
            })
            .catch(error => {
                console.error('Error fetching data:', error);
            });
    }

    handleRowAction(event) {
        console.log('Clicked');
        const recordId = event.detail.row.recordId;
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: recordId,
                actionName: 'view'
            }
        });
    }
}