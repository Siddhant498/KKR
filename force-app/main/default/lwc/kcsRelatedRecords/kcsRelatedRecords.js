import { LightningElement, wire, api, track } from 'lwc';
import queryTaskRelationships from '@salesforce/apex/KCSActivityRelationshipHandler.queryTaskRelationships';
import { NavigationMixin } from 'lightning/navigation';

const ACCOUNT_COLUMNS = [
    {
        label: "Name",
        type: "button",
        typeAttributes: { label: { fieldName: "Name" }, name: "gotoRecordDetail", variant: "base" }
    }
    
    
];

const OPPORTUNITY_COLUMNS = [
    {
        label: "Name",
        type: "button",
        typeAttributes: { label: { fieldName: "Name" }, name: "gotoRecordDetail", variant: "base" }
    }
    
    
];

const CONTACT_COLUMNS = [
    {
        label: "Name",
        type: "button",
        typeAttributes: { label: { fieldName: "Name" }, name: "gotoRecordDetail", variant: "base" }
    }
    
];
const FundProduct_COLUMNS = [
    {
        label: "Name",
        type: "button",
        typeAttributes: { label: { fieldName: "Name" }, name: "gotoRecordDetail", variant: "base" }
    }
    
   
];
export default class KcsRelatedRecords extends NavigationMixin(LightningElement) {
    @api recordId;
    relatedAccounts = [];
    relatedOpportunities = [];
    externalContacts = [];
    internalContacts = [];
    relatedFundProducts = [];
    error;
    wiredResultData;

    @track internalAttendeesTitle = 'Internal Attendees';
    @track externalAttendeesTitle = 'External Attendees';
    @track relatedCompaniesTitle = 'Related Companies';
    @track relatedPipelinesTitle = 'Related Pipelines';
    @track relatedProductsTitle = 'Related Products';

    @wire(queryTaskRelationships, { recordId: '$recordId' })
    wiredResult(result) {
        this.wiredResultData = result;
        console.log('wired result', this.wiredResultData);
        if (result.data) {
            console.log('Record ID: ', this.recordId);
            console.log('data: ',result.data);
            this.error = undefined;
            this.processData(result.data);
        } else if (result.error) {
            console.log('Inside Error');
            this.error = result.error;
            this.relatedAccounts = [];
            this.relatedOpportunities = [];
            this.externalContacts = [];
            this.internalContacts = [];
        }
    }

    processData(d) {
        // Process data here and assign to relatedAccounts, relatedOpportunities, relatedContacts, external/internal contacts, fund product
        this.relatedAccounts = d.relatedAccounts;
        console.log('Related Accounts: ', this.relatedAccounts);
        this.relatedOpportunities = d.relatedOpportunities;
        console.log('Related Opps: ', this.relatedOpportunities);
        this.externalContacts = d.externalContacts;
        console.log('Related extCons: ', this.externalContacts);
        this.internalContacts = d.internalContacts;
        console.log('Related intCons: ', this.internalContacts);
        this.relatedFundProducts = d.relatedFundProducts;
        console.log('Related Products: ', this.relatedFundProducts);

        this.internalAttendeesTitle = `Internal Attendees (${this.internalContacts.length})`;
        this.externalAttendeesTitle = `External Attendees (${this.externalContacts.length})`;
        this.relatedCompaniesTitle = `Related Companies (${this.relatedAccounts.length})`;
        this.relatedPipelinesTitle = `Related Pipelines (${this.relatedOpportunities.length})`;
        this.relatedProductsTitle = `Related Products (${this.relatedFundProducts.length})`;
    }
     
    handleRowClick(event) {
        if (event.detail.action.name === "gotoRecordDetail") {
            this[NavigationMixin.GenerateUrl]({
                type: "standard__recordPage",
                attributes: {
                    recordId: event.detail.row.Id,
                    actionName: "view"
                }
            }).then((url) => {
                window.open(url, "_blank");
            });
        }
    }

 
    get accountColumns() {
        return ACCOUNT_COLUMNS;
    }

    get opportunityColumns() {
        return OPPORTUNITY_COLUMNS;
    }

    get contactColumns() {
        return CONTACT_COLUMNS;
    }
    get fundProductColumns(){
        return FundProduct_COLUMNS;
    }
}