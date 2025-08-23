import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import NAME_FIELD from '@salesforce/schema/Opportunity.Name';
import CONFIDENCE_FIELD from '@salesforce/schema/Opportunity.KCS_RM_Confidence__c';
import MIDPOINT_FIELD from '@salesforce/schema/Opportunity.Amount';
import PRODUCT_CONFIDENCE_FIELD from '@salesforce/schema/Opportunity.KCS_Product_Confidence__c';
import PRODUCT_MIDPOINT_FIELD from '@salesforce/schema/Opportunity.KCS_Product_Midpoint_Amount__c';
import LAST_MODIFIED_DATE_FIELD from '@salesforce/schema/Opportunity.LastModifiedDate';
import CLOSE_DATE_FIELD from '@salesforce/schema/Opportunity.KCS_Sales_Close_Date_Name__r.KCS_Product_Close_Date__c';

const FIELDS = [
    NAME_FIELD,
    CONFIDENCE_FIELD,
    MIDPOINT_FIELD,
    PRODUCT_CONFIDENCE_FIELD,
    PRODUCT_MIDPOINT_FIELD,
    LAST_MODIFIED_DATE_FIELD,
    CLOSE_DATE_FIELD
];

export default class PipelineSummary extends LightningElement {
    @api recordId;
    opportunity;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredOpportunity({ error, data }) {
        if (data) {
            this.opportunity = data;
        } else if (error) {
            this.opportunity = undefined;
        }
    }

    get rmConfidence() {
        return this.opportunity?.fields.KCS_RM_Confidence__c?.value || '';
    }
    get rmMidpoint() {
        return this.opportunity?.fields.Amount?.value || 0;
    }
    get productConfidence() {
        return this.opportunity?.fields.KCS_Product_Confidence__c ?.value || '';
    }
    get productMidpoint() {
        return this.opportunity?.fields.KCS_Product_Midpoint_Amount__c?.value || 0;
    }
    get lastModifiedDate() {
        const raw = this.opportunity?.fields.LastModifiedDate?.value;
        if (!raw) return '';
        const date = new Date(raw);
        const day = String(date.getDate()).padStart(2, '0');
        const month = String(date.getMonth() + 1).padStart(2, '0');
        const year = date.getFullYear();
        return `${month}/${day}/${year}`;
    }
    get closeDate() {
        // Correctly fetch nested field value from getRecord wire
        const raw = this.opportunity?.fields?.KCS_Sales_Close_Date_Name__r?.value?.fields?.KCS_Product_Close_Date__c?.value;
        if (!raw) return '';
        const date = new Date(raw);
        const day = String(date.getDate()).padStart(2, '0');
        const month = String(date.getMonth() + 1).padStart(2, '0');
        const year = date.getFullYear();
        return `${month}/${day}/${year}`;
    }

    get productConfidenceLowClass() {
        return this.productConfidence === 'Low' ? 'confidence-content confidence-low-selected' : 'confidence-content';
    }
    get productConfidenceMedClass() {
        return this.productConfidence === 'Medium' ? 'confidence-content confidence-medium-selected' : 'confidence-content';
    }
    get productConfidenceHighClass() {
        return this.productConfidence === 'High' ? 'confidence-content confidence-high-selected' : 'confidence-content';
    }

    get rmConfidenceLowClass() {
        return this.rmConfidence === 'Low' ? 'confidence-content confidence-low-selected' : 'confidence-content';
    }
    get rmConfidenceMedClass() {
        return this.rmConfidence === 'Medium' ? 'confidence-content confidence-medium-selected' : 'confidence-content';
    }
    get rmConfidenceHighClass() {
        return this.rmConfidence === 'High' ? 'confidence-content confidence-high-selected' : 'confidence-content';
    }

    get isConfidenceMatch() {
        return this.rmConfidence === this.productConfidence;
    }

    get confidenceIconName() {
        return this.isConfidenceMatch ? 'action:approval' : 'action:remove';
    }

    get confidenceIconClass() {
        return this.isConfidenceMatch ? 'green-icon' : 'red-icon';
    }

    get isMidpointMatch() {
        if (this.rmMidpoint == null || this.productMidpoint == null) return false;
        // START : KS1-4448 Changes
        const rm = (this.rmMidpoint);
        const product = (this.productMidpoint);
        if (rm === 0 && product === 0) return true;
        if (rm === 0 || product === 0) return false;
        const diff = Math.abs(rm - product);
        const allowedDiff = 0.1 * rm; 
        return diff <= allowedDiff;
        // END : KS1-4448 Changes
    }

    get midpointIconName() {
        return this.isMidpointMatch ? 'action:approval' : 'action:remove';
    }

    get midpointIconClass() {
        return this.isMidpointMatch ? 'green-icon' : 'red-icon';
    }
}