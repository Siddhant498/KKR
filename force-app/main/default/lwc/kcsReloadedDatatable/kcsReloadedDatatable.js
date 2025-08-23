import { LightningElement, wire, api, track } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getPicklistValues } from "lightning/uiObjectInfoApi";
import updateOpportunities from '@salesforce/apex/KCSMeetingNotesLWCController.updateOpportunities';
import getRecord from '@salesforce/apex/KCSMeetingNotesLWCController.getOpenOpportunities';
import { getObjectInfo } from "lightning/uiObjectInfoApi";
import OPPORTUNITY_OBJECT from "@salesforce/schema/Opportunity";
import STAGE_FIELD from "@salesforce/schema/Opportunity.StageName";
import { NavigationMixin } from 'lightning/navigation';

const actions = [
    { label: 'Edit', name: 'edit' }
];

const  COLUMNS = [
    { label: 'Pipeline Name', fieldName: 'Name', type: 'text', editable: true },
    { label: 'Low Pipeline Amount (Est.)', fieldName: 'KCS_Low_Opportunity_Amount_Est__c', type: 'currency' , editable: true },
    { label: 'High Pipeline Amount (Est.)', fieldName: 'KCS_High_Opportunity_Amount_Est__c', type: 'currency' , editable: true },
    { label: 'Pipeline Amount (Midpoint Calculated)', fieldName: 'Amount', type: 'currency' , editable: false },
    /*{ label: 'Stage', fieldName: 'StageName', type: 'picklist' , editable: false },
    { label: 'KCS Sales Close Date Name', fieldName: 'KCS_Product_Close_Date_Name__r.Name', type: 'text' , editable: false },
    { label: 'KCS Sales Close Date', fieldName: 'KCS_Sales_Close_Date_Name__r.Name', type: 'text' , editable: false }, */
    { label: 'Action', type: 'action', typeAttributes: { rowActions: actions }}
];


export default class ReloadedDatatable extends NavigationMixin(LightningElement) {

    columns = COLUMNS;
    @api pipelineRecords;
    @api isFromBulkPipelineCreateFlow;
    @api IsExistingPipelines;
    @track selectedRows = []; // Array to store selected rows
    title = 'Open Pipelines'
    isRegularDataTable = true;
    records;
    lastSavedData;
    error;
    accountId;
    wiredRecords;
    showSpinner = false;
    showTable = false;
    draftValues = [];
    defaultRecordTypeId;
    investorRecordTypeId;
    stagePicklistValues;
    IsHideCheckBox=true;
    // used to obtain the picklist as private children of datatable
    privateChildren = {};
    @api ApprovedPipelineRecords;
    @api CloseDateName='';
    @api IsApprovedPipelinesNotNull;
    @api recordId;

    connectedCallback(){
        if (this.isFromBulkPipelineCreateFlow){
            this.IsHideCheckBox=false;
            this.title = this.IsExistingPipelines? 'Existing Pipelines':'New Pipelines';
            this.isRegularDataTable = false;
            this.IsApprovedPipelinesNotNull = false;
            this.columns = [
                {
                    label: 'Company Name',
                    fieldName: 'linkName',
                    type: 'url',
                    typeAttributes: {
                        label: { fieldName: 'AccountName' },
                        target: '_self'
                    }
                },
                { label: 'Product Probability (%)', fieldName: 'KCS_Product_Probability__c', type: 'text', editable: false },
                { label: 'Product Low Amount', fieldName: 'KCS_Product_Low_Amount__c', type: 'currency' , editable: false },
                { label: 'Product High Amount', fieldName: 'KCS_Product_Amount__c', type: 'currency' , editable: false },
                {
                    label: 'KCS Close Date Name',
                    fieldName: 'CloseDatelinkName',
                    type: 'url',
                    typeAttributes: {
                        label: { fieldName: 'KCSCloseDateName' },
                        target: '_self'
                    }
                }
            ];
            if(this.pipelineRecords != undefined){
                this.loadBulkPipelines(this.pipelineRecords);
            }
        }else{
        this.accountId = this.recordId;
        this.initializer(this.accountId);
        }
        //this.refreshData();
    }

  
    @wire(getObjectInfo, { objectApiName: OPPORTUNITY_OBJECT })
    getOpportunityInfo({error,data}){
        if(data){
            let objArray  = data.recordTypeInfos;
            for (let i in objArray){
                //console.log('all record types opp: ', objArray[i]);
                if(objArray[i].name =='Investor')
                this.investorRecordTypeId = objArray[i].recordTypeId
            }
        }else if(error){
            console.log(JSON.stringify(error))
            // perform your logic related to error 
            }
        };


    @wire(getPicklistValues, { recordTypeId: '$investorRecordTypeId', fieldApiName: STAGE_FIELD })
    getStagePicklistValues({data, error}) { 
        if (data) {
            this.stagePicklistValues = data.values;
            if (!this.columns.some(column => column.label === 'Stage') && !this.isFromBulkPipelineCreateFlow) {
                this.columns.splice(4,0,{
                    label: 'Stage',
                    fieldName: 'StageName',
                    type: 'picklist',
                    editable: false,
                    typeAttributes: {
                        placeholder: 'Choose Stage',
                        options: this.stagePicklistValues,
                        value: { fieldName: 'StageName' },
                        context: { fieldName: 'Id' },
                        variant: 'label-hidden',
                        name: 'Stage',
                        label: 'Stage'
                    },
                    cellAttributes: {
                        class: { fieldName: 'stageClass' }
                    }
                });
            }
            this.showTable = true;
            console.log('SHow: ', this.showTable);
            //console.log('Columns: ', this.columns);
            //console.log('Stage values: ', this.stagePicklistValues);
        }
        else if (error) {
            console.log(error);        
        }
        
    };
    
    renderedCallback() {
        if (!this.isComponentLoaded) {
            window.addEventListener('click', (evt) => {
                this.handleClickOnWindow(evt);
            });
            this.isComponentLoaded = true;
        }
    }

    disconnectedCallback() {
        window.removeEventListener('click', () => { });
    }

    handleClickOnWindow(context) {
        
        this.resetPopups('c-datatable-picklist', context);
        this.resetPopups('c-datatable-lookup', context);
    }

    
    resetPopups(markup, context) {
        let elementMarkup = this.privateChildren[markup];
        if (elementMarkup) {
            Object.values(elementMarkup).forEach((element) => {
                element.callbacks.reset(context);
            });
        }
    }

    async loadRelatedRecords(pAccountId){
        let result;
        try {
          result = await getRecord({recordId:this.recordId});
          this.records = JSON.parse(JSON.stringify(result));
          console.log('Result records: ', result);
          this.records.forEach(record => {
              record.linkName = '/' + record.Id;
              if (record.AccountId) {
                  record.linkAccount = '/' + record.AccountId;
                  record.accountName = record.Account.Name;
                  record.accountNameClass = 'slds-cell-edit';
              }
              record.stageClass = 'slds-cell-edit';
          });

        } catch (error) {
          result = undefined;
          console.log('loadRelatedRecords:',JSON.stringify(error));  
        }
        finally{
            return this.records;
        }
    }


    // Event to register the datatable picklist and the lookup mark up.
    handleRegisterItem(event) {
        //console.log('handleRegisterItem:::',event.detail);
        event.stopPropagation(); 
        const item = event.detail;
        if (!this.privateChildren.hasOwnProperty(item.name))
            this.privateChildren[item.name] = {};
        this.privateChildren[item.name][item.guid] = item;
    }

    async initializer(recId) {
        //event.preventDefault();
        this.accountId = recId;
        this.showSpinner = true;
        this.result = this.pipelineRecords;
            await this.loadRelatedRecords(this.accountId);
        this.showSpinner = false;
        //this.showTable = true;
        this.lastSavedData = this.records;
    }

    loadBulkPipelines(pipelineRecords){
        this.records = JSON.parse(JSON.stringify(pipelineRecords));
        this.lastSavedData = this.records;
        let count = 0;
        console.log('IsApprovedPipelinesNotNull: ',this.IsApprovedPipelinesNotNull);
        this.records.forEach(record => {
            if(record.Account){
                record.AccountName = record.Account['Name'];
                record.linkName= '/' + record.AccountId;
              }
              if(record.KCS_Product_Close_Date_Name__c){
                record.KCSCloseDateName = this.CloseDateName;
                record.CloseDatelinkName = '/' + record.KCS_Product_Close_Date_Name__c;
              }
              record.RecordTypeId = this.investorRecordTypeId;
              record.Id = 'row-'+ count;
              count += 1
          });
          this.pipelineRecords = this.records;
          if(!this.IsExistingPipelines){
            this.selectedRows = this.records.map(record => record.Id);
            this.ApprovedPipelineRecords = this.records.filter(record =>
                                                this.selectedRows.includes(record.Id));
            this.ApprovedPipelineRecords = this.filterFields(this.ApprovedPipelineRecords);
            this.IsApprovedPipelinesNotNull = this.ApprovedPipelineRecords.length>0?true:false;
          }


    }

    handleCancel(event) {
        console.log('Handle Cancel: ');
        event.preventDefault();
        this.records = JSON.parse(JSON.stringify(this.lastSavedData));
        this.handleClickOnWindow('reset');
        this.draftValues = [];
    }
	
	handleCellChange(event) {
        
        event.preventDefault();
        this.updateDraftValues(event.detail.draftValues[0]);
        if(this.isFromBulkPipelineCreateFlow){
            this.updateDataValues(event.detail.draftValues[0]);
        }
    }

    handleRowSelection(event){
        if(this.isFromBulkPipelineCreateFlow){
            this.selectedRows = event.detail.selectedRows.map(record => record.Id);
            this.ApprovedPipelineRecords = this.records.filter(record =>
            this.selectedRows.includes(record.Id));
            this.ApprovedPipelineRecords = this.filterFields(this.ApprovedPipelineRecords);
        }
        this.IsApprovedPipelinesNotNull = this.ApprovedPipelineRecords.length>0?true:false;
    }

    handleValueChange(event) {        

        event.stopPropagation();
        let dataRecieved = event.detail.data;
        let updatedItem;
        if (dataRecieved.label == 'Stage') {
            updatedItem = {
                Id: dataRecieved.context,
                StageName: dataRecieved.value
            };
            this.setClasses(dataRecieved.context,'stageClass','slds-cell-edit slds-is-edited');
        }
        else if (dataRecieved.label == 'Account') { 
            updatedItem = {
                    Id: dataRecieved.context,
                    AccountId: dataRecieved.value
                };
            this.setClasses(dataRecieved.context,'accountNameClass','slds-cell-edit slds-is-edited');
        }
        else{
            this.setClasses(dataRecieved.context, '', '');
        }
        this.updateDraftValues(updatedItem);
        this.updateDataValues(updatedItem);
    }

    updateDataValues(updateItem) {
        this.IsApprovedPipelinesNotNull = false;
        let copyData = JSON.parse(JSON.stringify(this.records));
        copyData.forEach((item) => {
            if (item.Id === updateItem.Id) {
                for (let field in updateItem) {
                    item[field] = updateItem[field];
                }
            }
        });
        this.records = [...copyData];
    }

    updateDraftValues(updateItem) {
        
        let draftValueChanged = false;
        let copyDraftValues = JSON.parse(JSON.stringify(this.draftValues));
        copyDraftValues.forEach((item) => {
            if (item.Id === updateItem.Id) {
                for (let field in updateItem) {
                    item[field] = updateItem[field];
                }
                draftValueChanged = true;
            }
        });
        if (draftValueChanged) {
            this.draftValues = [...copyDraftValues];
        } else {
            this.draftValues = [...copyDraftValues, updateItem];
        }
      
    }

    handleRowAction(event) {
        const action = event.detail.action;
        const row = event.detail.row;
        switch (action.name) {
            case 'edit':
                this.navigateToRecordEditPage(row.Id);
                break;
            // Add more cases for other actions if needed
        }
    }


    navigateToRecordEditPage(recordId) {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: recordId,
                objectApiName: 'Opportunity',
                actionName: 'edit'
            }
        });
    }

    handleEdit(event) {
        //console.log('handleEdit dataRecieved:::',event.detail.data);
        event.preventDefault();
        let dataRecieved = event.detail.data;
        this.handleClickOnWindow(dataRecieved.context);
        if (dataRecieved.label ==='Stage' || dataRecieved.label ==='Account') {
            this.setClasses(dataRecieved.context,'stageClass','slds-cell-edit');
            }
            else{
                this.setClasses(dataRecieved.context, '', '');
            }
    }

    setClasses(id, fieldName, fieldValue) {
        this.records = JSON.parse(JSON.stringify(this.records));
        this.records.forEach((detail) => {
            if (detail.Id === id) {
                detail[fieldName] = fieldValue;
            }
        });
    }

    async handleSave(event) {
        event.preventDefault();
        this.showSpinner = true;
        this.showTable = false;
        const updatedFields = event.detail.draftValues;
        this.draftValues = [];
        
        try {
            // Pass edited fields to the updateOpportunities Apex controller
            await updateOpportunities({ opposforUpdate: updatedFields });

            
            this.showToast('Success', 'Opportunities updated successfully', 'success');
           
            //Refresh the data in the datatable
            await refreshApex(this.records);
        } catch (error) {
            this.showToast('Error while updating or refreshing records', error.body.message , 'error');
            console.log('error:',error);
            this.showSpinner = false;
        }
        finally{
            //reload Opportunities after updating fields
            
            this.showSpinner = false;
            this.showTable = true;
           
        }
            this.records = await this.loadRelatedRecords(this.accountId);
    }

    // Method to filter the required fields and remove unwanted ones, 
    // but only include records that are approved
    filterFields(records) {
        // Define the fields you want to keep to create pipelines
        const requiredFields = [
            'Id',
            'AccountId',
            'StageName',
            'KCS_Low_Opportunity_Amount_Est__c',
            'KCS_Product_Amount__c',
            'KCS_High_Opportunity_Amount_Est__c',
            'KCS_Product_Low_Amount__c',
            'KCS_Product__c',
            'X_Sell_Status__c',
            'KCS_Key_Contact__c',
            'KCS_Consultant_Account__c',
            'KCS_Consultant_Opportunity_Type__c',
            'KCS_Country__c',
            'KCS_Product_Notes__c',
            'KCS_Product_Next_Steps__c',
            'KCS_Solutions_Related__c',
            'KCS_Needle_Mover__c',
            'RecordTypeId',
            'KCS_Product_Probability__c',
            'KCS_Sales_Close_Date_Name__c',
            'KCS_Product_Close_Date_Name__c',
            'KCS_Previous_Fund_Vintage_Pipeline_ID__c',
            'CloseDate'
        ];
        // Iterate through the records and remove unwanted fields
        return records
        // .filter(record => record.Approved === true)  // Only include records where Approved is true
            .map(record => {
                // Create a new object for each record to avoid mutating the original
                let filteredRecord = {};
                // Loop through each field in the record
                for (let field in record) {
                    // Check if the field is in the required fields list
                    if (requiredFields.includes(field)) {
                        filteredRecord[field] = record[field];
                    }
                }
                return filteredRecord;
            });
    }
    

    showToast(title, message, variant){
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant
            })
        );
    }
}