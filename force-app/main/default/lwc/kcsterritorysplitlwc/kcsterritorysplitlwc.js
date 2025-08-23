import { LightningElement, api, wire, track } from 'lwc';
import { FlowAttributeChangeEvent } from 'lightning/flowSupport';
import DataType from '@salesforce/schema/AccountHistory.DataType';
import getRecordmetadatalwc from '@salesforce/apex/KcsTerritorysplitmtdCtrl.getterritorysplitdefault';

import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import PLRS_SC from '@salesforce/schema/Pipeline_Regional_Split__c.Sales_Channel__c';
import PLRS_TR from '@salesforce/schema/Pipeline_Regional_Split__c.Territory__c';
import OBJECT_NAME from '@salesforce/schema/Pipeline_Regional_Split__c';

export default class Kcsterritorysplitlwc extends LightningElement {
    @api accountId;
    @api opportunityId;
    @api isValid = false;
    @api isValidtsplit;
    @track territoySplitmembers = [];
    @track territoySplitmemberssave = [];
  
    objectName;
  

    @api selectedTerritorysplitJSON = '';
 

//combobox chnage
    @track selctsaleschlvalue = '';
    @track selctterritoryvalue = '';
    @track firstOptions = [];
    @track secondOptions = [];
    @track filteredSecondOptions = [];
    defaultRecordTypeId;
    @track selctsaleschllabel = '';
    @track selctterritorylabel= '';

    @wire(getObjectInfo, { objectApiName: OBJECT_NAME })
    objectInfo({ data, error }) {
        if (data) {
            this.defaultRecordTypeId = data.defaultRecordTypeId;
        } else if (error) {
            console.error('Error fetching object info:', error);
        }
    }

    @wire(getPicklistValues, { recordTypeId: '$defaultRecordTypeId', fieldApiName: PLRS_SC })
    wiredFirstPicklistValues({ error, data }) {
        if (data) {
            this.firstOptions = data.values.map(item => ({
                label: item.label,
                value: item.value
            }));
        } else if (error) {
            console.error('Error retrieving first picklist values:', error);
        }
       // console.log('this.firstOptions'+this.firstOptions);
    }

    @wire(getPicklistValues, { recordTypeId: '$defaultRecordTypeId', fieldApiName: PLRS_TR })
    wiredSecondPicklistValues({ error, data }) {
        if (data) {
            this.secondOptions = data.values.map(item => ({
                label: item.label,
                value: item.value,
                validFor: item.validFor
            }));
        } else if (error) {
            console.error('Error retrieving second picklist values:', error);
        }
       //   console.log('this.secondOptions'+this.secondOptions);
    }

       getLabelFromOptions(value, options) {
        const selectedOption = options.find(option => option.value === value);
        return selectedOption ? selectedOption.label : '';
    }


    handleFirstPicklistChange(event) {
        this.selctsaleschlvalue = event.detail.value;
        this.selctsaleschllabel = this.getLabelFromOptions(this.selctsaleschlvalue, this.firstOptions);
        this.filterSecondOptions();
    }

    handleSecondPicklistChange(event) {
        this.selctterritoryvalue = event.detail.value;
          this.selctterritorylabel =this.getLabelFromOptions(this.selctterritoryvalue, this.secondOptions);
    }

    filterSecondOptions() {
        const selectedIndex = this.firstOptions.findIndex(option => option.value === this.selctsaleschlvalue);
        this.filteredSecondOptions = this.secondOptions.filter(option => option.validFor.includes(selectedIndex));
    }
    
    connectedCallback(){
        console.log('connectedCallback this.isValidtsplit'+this.isValidtsplit);
         console.log('connectedCallback  this.accountId'+ this.accountId);
      if(this.isValidtsplit==undefined || this.isValidtsplit!=false)  
        {
             getRecordmetadatalwc({ accountId : this.accountId })
            .then(result => {
                console.log('remove newdata trecdelte'+result);
                console.log('emove newdata trecdelte'+JSON.stringify(result));
                this.defaultterritorysplit = result;
              if(this.defaultterritorysplit!="")
              {
                this.defaultterritorysplitfor=this.defaultterritorysplit.split(';');
                console.log('newdata JSON after'+JSON.stringify(this.defaultterritorysplitfor));
                var newdatafor=[];
                var newdataforsave=[];
                var indx=0;
                var trecdefalt={
                            sno:indx,
                            SalesChannel: this.defaultterritorysplitfor[0],
                            Territory: this.defaultterritorysplitfor[1]
                            }
                   var trecdefaltsave={
                            sno:indx,
                            SalesChannel: this.defaultterritorysplitfor[2],
                            Territory: this.defaultterritorysplitfor[3]
                            }
          
            // console.log('remove newdata JSON after'+JSON.stringify(newdatafor));
            newdatafor.push(JSON.parse(JSON.stringify(trecdefalt)));
            newdataforsave.push(JSON.parse(JSON.stringify(trecdefaltsave)));

            console.log('remove newdata JSON after'+JSON.stringify(newdatafor));

            this.territoySplitmembers=newdatafor;
            this.territoySplitmemberssave=newdataforsave;
             console.log('Add territoySplitmemberssave JSON'+JSON.stringify(this.territoySplitmemberssave));
        
         
            console.log('Add territoySplitmemberssave JSON'+JSON.stringify(this.territoySplitmembers));
            this.territoySplitmemberssaveJSON = JSON.stringify(this.territoySplitmemberssave);
        
            this.dispatchEvent(new FlowAttributeChangeEvent("selectedTerritorysplitJSON", this.territoySplitmemberssaveJSON));
            this.updateValidation();

              }//if close
               
        
               
            })
            .catch(error => {
                console.log('-------error-------------'+JSON.stringify(error));
            });
             
        }  
    

}
    removerow(event)
    {
        var selectedrow=event.currentTarget;
        console.log('remove Rowww'+selectedrow);
        var keyrec=selectedrow.dataset.id;
        console.log('remove Rowww keyrec'+keyrec);
        //this.territoySplitmembers.splice(keyrec,1);
        var newdatafor=[];
        let newdata=JSON.parse(JSON.stringify(this.territoySplitmembers));
          var newdataforsave=[];
        let newdatasave=JSON.parse(JSON.stringify(this.territoySplitmemberssave));
        var indx=0;
        console.log('remove newdata JSON'+JSON.stringify(newdata));
        newdata.forEach(function (item, index) {
            console.log(item, index);
            console.log(keyrec);
            
            if(parseInt(item.sno)!==parseInt(keyrec))
            {
        
                console.log('item.sno'+item.SalesChannel);
                var trecdelte={
                    sno:indx+1,
                    SalesChannel: item.SalesChannel,
                    Territory: item.Territory
                   }
                   console.log('remove newdata trecdelte'+trecdelte);
                   indx++;
                  // console.log('remove newdata JSON after'+JSON.stringify(newdatafor));
                   newdatafor.push(JSON.parse(JSON.stringify(trecdelte)));
            }

          });
       // newdata=newdata.filter((row) => row.sno!==keyrec);
        var indxsave=0;
        newdatasave.forEach(function (item, index) {
      
            if(parseInt(item.sno)!==parseInt(keyrec))
            {
        
                console.log('item.sno'+item.SalesChannel);
                var trecdeltesave={
                    sno:indxsave+1,
                    SalesChannel: item.SalesChannel,
                    Territory: item.Territory
                   }
                 
                   indxsave++;
                  // console.log('remove newdata JSON after'+JSON.stringify(newdatafor));
                   newdataforsave.push(JSON.parse(JSON.stringify(trecdeltesave)));
            }

          }); 

        console.log('remove newdata JSON after'+JSON.stringify(newdataforsave));
        this.territoySplitmembers=newdatafor;
         this.territoySplitmemberssave=newdataforsave;
        console.log('Add territoySplitmemberssave JSON'+JSON.stringify(this.territoySplitmemberssave));
        console.log('Add territoySplitmembers JSON'+JSON.stringify(this.territoySplitmembers));
        this.selectedTerritorysplitJSON = JSON.stringify(this.territoySplitmemberssave);

        
        this.dispatchEvent(new FlowAttributeChangeEvent("selectedTerritorysplitJSON", this.selectedTerritorysplitJSON));
        this.updateValidation();

    }
   addRow() {
        // Gather values from all record-edit-forms
        console.log('Add Rowww');
   //     const recordEditForms = this.template.querySelectorAll('lightning-record-edit-form');
        let lstersplitrec = [];

  
       console.log('this.selctsaleschllabel'+this.selctsaleschllabel+this.selctterritorylabel); 
    
       if (  this.selctsaleschllabel  && this.selctterritorylabel) {

            const existingterr = this.territoySplitmembers.find(member => member.Territory === this.selctterritorylabel);
            console.log('Add  existingterr'+existingterr);
            if (!existingterr) 
            {


           var num= this.territoySplitmembers.length;    
           var trec={
            sno:num+1,
            SalesChannel: this.selctsaleschllabel,
            Territory: this.selctterritorylabel
           }
            var trecsave={
                sno:num+1,
                SalesChannel: this.selctsaleschlvalue,
                Territory: this.selctterritoryvalue
            }

            this.territoySplitmembers.push(JSON.parse(JSON.stringify(trec)));
            //this.territoySplitmembers.push(JSON.parse(JSON.stringify(trec)));
            this.territoySplitmemberssave.push(JSON.parse(JSON.stringify(trecsave)));

            console.log('Add territoySplitmemberssave'+JSON.stringify(this.territoySplitmemberssave));
             
            }
            else 
            {
                console.warn('Territoy already Added to the list.');
            }

        }
        console.log('this territoySplitmembers'+JSON.stringify(this.territoySplitmembers));
        this.territoySplitmemberssaveJSON = JSON.stringify(this.territoySplitmemberssave);

        console.log('json', this.territoySplitmemberssaveJSON);
        this.dispatchEvent(new FlowAttributeChangeEvent("selectedTerritorysplitJSON", this.territoySplitmemberssaveJSON));
        this.updateValidation();
       
    }
    
    updateValidation() {
      
        console.log('isValidtsplit territoySplitmembers ',this.territoySplitmembers.length);
        if(this.territoySplitmembers.length>0)
        {
            this.isValidtsplit=true;
        }
        else{
            this.isValidtsplit=false;
        }
        console.log('isValidtsplit ',this.isValidtsplit);
        
        
        ["isValidtsplit"].forEach(attr => 
            this.dispatchEvent(new FlowAttributeChangeEvent(attr, this[attr]))
        );
    }

}