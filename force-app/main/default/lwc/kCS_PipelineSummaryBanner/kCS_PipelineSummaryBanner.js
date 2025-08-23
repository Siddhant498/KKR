import { LightningElement, api, wire } from 'lwc';
import {getRecord, getFieldValue} from 'lightning/uiRecordApi';
/*import PRODUCT_CONFIDENCE from '@salesforce/schema/Opportunity.KCS_Product_Confidence__c';
import RM_CONFIDENCE from '@salesforce/schema/Opportunity.KCS_RM_Confidence__c';
import PRODUCT_MIDPOINT from '@salesforce/schema/Opportunity.KCS_Product_Midpoint_Amount__c';
import RM_MIDPOINT from '@salesforce/schema/Opportunity.Amount';*/
// KS1-4449 start
import CONFIDENCE_FIELD from '@salesforce/schema/Opportunity.KCS_Confidence_Difference__c';
import MIDPOINT_FIELD from '@salesforce/schema/Opportunity.KCS_Midpoint_Amount_Difference__c';
const FIELDS = [/*PRODUCT_CONFIDENCE, RM_CONFIDENCE, PRODUCT_MIDPOINT, RM_MIDPOINT*/CONFIDENCE_FIELD, MIDPOINT_FIELD];
export default class PipelineSummaryBanner extends LightningElement {
    @api recordId;
    //confidenceMatch = false;
    //midpointMatch = false;
    opportunity;

    @wire(getRecord, {recordId : '$recordId', fields : FIELDS})
    opportunity({error,data}){
        if (data) {
            this.opportunity = data;
        } else if (error) {
            this.opportunity = undefined;
        }
    }

    get confidenceDifference() {
        return this.opportunity?.fields.KCS_Confidence_Difference__c?.value || false;
    }
    get midpointDifference() {
        return this.opportunity?.fields.KCS_Midpoint_Amount_Difference__c?.value || false;
    }
    /*get rmConfidence() {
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
    }*/
    get showBanner() {
        /*return (this.rmConfidence != this.productConfidence) || !this.isMidpointMatch();*/ //(this.rmMidpoint != this.productMidpoint);
        return (this.confidenceDifference || this.midpointDifference);
    }
    // End KS1=4449
    // START : KS1-4448 Changes
    /*isMidpointMatch() {
        if (this.rmMidpoint == null || this.productMidpoint == null) return false;
        const rm = (this.rmMidpoint);
        const product = (this.productMidpoint);
        if (rm === 0 && product === 0) return true;
        if (rm === 0 || product === 0) return false;
        const diff = Math.abs(rm - product);
        const allowedDiff = 0.1 * rm; // Math.max(rm, product);
        return diff <= allowedDiff;
    }*/
    // END : KS1-4448 Changes
}