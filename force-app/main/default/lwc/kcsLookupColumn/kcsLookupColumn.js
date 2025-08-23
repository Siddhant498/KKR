import { LightningElement, api, track, wire } from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';
import LWCDatatablePicklist from '@salesforce/resourceUrl/LWCDatatablePicklist';
import { getRecord } from "lightning/uiRecordApi";
import { getPicklistValues, getObjectInfo } from 'lightning/uiObjectInfoApi';

export default class KcsLookupColumn extends LightningElement {
    @api value;
    @api fieldName;
    @api object;
    @api context;
    @api name;
    @api fields;
    @api target;
    @api filter;
    @api fieldType;
    @track recordTypeId;
    @track showLookup = false;
    @track picklistOptions = [];
    

    //get the sobject record info with fields to show as url navigation text
    @wire(getRecord, { recordId: '$value', fields: '$fields' })
    record;
    getFieldName() {
        let fieldName = this.fields[0];
        fieldName = fieldName.substring(fieldName.lastIndexOf('.') + 1, fieldName.length);
        return fieldName;
    }
   //label of formatted url
    get lookupName() {
        return (this.value != undefined && this.value != '' && this.record.data != null) ?  this.record.data.fields[this.getFieldName()].value : '';
    }
    //value of formatted url
    get lookupValue() {
        return (this.value != undefined && this.value != '' && this.record.data != null && this.record.data.fields[this.getFieldName()].value) ? '/' + this.value : '';
    }
    renderedCallback() {
        Promise.all([
            loadStyle(this, LWCDatatablePicklist),
        ]).then(() => { });
        let container = this.template.querySelector('div.container');
        container?.focus();
        window.addEventListener('click', (evt) => {
           if(container == undefined){
               this.showLookup = false;
           }
        });
    }

    handleChange(event) {
        //show the selected value on UI
        let selectedValue;
        let fldName = event.target.dataset.id;
        if(this.fieldType){
            selectedValue = event.detail.recordId;
        }else{
            selectedValue = event.detail.value;
        }

        this.value =  selectedValue;

        if(this.value == undefined){
            this.record.data = null;
        }
        //fire event to send context and selected value to the data table
        this.dispatchEvent(new CustomEvent('lookupchanged', {
            composed: true,
            bubbles: true,
            cancelable: true,
            detail: {
                data: { context: this.context, value: this.value, fieldName : fldName }
            }
        }));
    }
    handleClick(event) {
        //wait to close all other lookup edit
        setTimeout(() => {
            this.showLookup = true;
        }, 100);
    }

    //get the sobject record info with fields  
    @wire(getObjectInfo,{objectApiName : '$object'})
    objectInfo({data, error}){
        if(data){
            this.recordTypeId = data.defaultRecordTypeId;
        }
    }

    //get the all picklist values based on fieldname 
    @wire(getPicklistValues, { recordTypeId: '$recordTypeId', fieldApiName: '$fieldName' })
    picklistValues({data,error }){
        if(data){
            this.picklistOptions = data.values.map(item => ({
                label : item.label,
                value : item.value})
            );
        }
    }
}