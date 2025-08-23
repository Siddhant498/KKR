import { LightningElement,api,track,wire } from 'lwc';
import getColumnConfigs from '@salesforce/apex/KCSExternalObjController.getColumnConfigs';

export default class KcsExternalObjParent extends LightningElement {
    @api recordId;
    @track listRecordTypeCoInvest = ['Co-Invest']; 
    @track listRecordTypeDebt = ['DCM/CSG','DCM/CSG with tree','APAC Credit','APAC Credit with tree']; 
    @track listRecordTypeStructure = ['DCM/CSG','DCM/CSG with tree','APAC Credit','APAC Credit with tree','Real Estate'];
    @track coInvestColumnsForCoInvest = [];
    @track coInvestColumnsForDebtStructure = [];
   
    /*@track coInvestColumnsForCoInvest = [
        { label: 'Deal Name', fieldName: 'dealName', type: 'text' },
        { label: 'Deal Status', fieldName: 'dealStatus', type: 'text' },
        { label: 'Closed Date', fieldName: 'closedDate', type: 'date' },
        { label: 'Order Status', fieldName: 'orderStatus', type: 'text' },
        { label: 'Indication for Co-Invest', fieldName: 'indicationForCoInvest', type: 'currency' },
        { label: 'Final Allocation', fieldName: 'finalAllocation', type: 'currency' }
    ];
    @track coInvestColumnsForDebtStructure = [
        { label: 'Deal Name', fieldName: 'dealName', type: 'text' },
        { label: 'Deal Status', fieldName: 'dealStatus', type: 'text' },
        { label: 'Closed Date', fieldName: 'closedDate', type: 'date' },
        { label: 'Order Status', fieldName: 'orderStatus', type: 'text' },
        { label: 'Indication for DCM and SCM', fieldName: 'indicationForDCMandSCM', type: 'currency' },
        { label: 'Final Allocation', fieldName: 'finalAllocation', type: 'currency' },
        { label: 'Tranche', fieldName: 'tranche', type: 'text' }
    ];*/
    

    @wire(getColumnConfigs)
    wiredColumnConfigs({ error, data }) {
        if (data) {
            console.log('Testing Metadata',data);
            data.forEach(record => {
                if (record.MasterLabel === 'CoInvestColumns') {
                    this.coInvestColumnsForCoInvest = JSON.parse(record.Column_Configuration__c);
                } else if (record.MasterLabel === 'DebtStructureColumns') {
                    this.coInvestColumnsForDebtStructure = JSON.parse(record.Column_Configuration__c);
                }
            });
        } else if (error) {
            console.error('Error fetching column configs', error);
        }
    }
    
}