import { LightningElement,api,wire } from 'lwc';
//import getInvestorHistory from '@salesforce/apex/InvestorLevelBannerController.getInvestorHistory';
import { getRecord,getFieldValue } from 'lightning/uiRecordApi';
import  SPECIAL_HANDLING_INVESTOR from "@salesforce/schema/CT_PE__Account_Vehicle__c.Special_Handling_Investor__c";
const fields = [
    SPECIAL_HANDLING_INVESTOR
];

export default class InvestorLevelBanner extends LightningElement {
    @api recordId;
    //invList=[];

   /* @wire(getInvestorHistory, {investorRecId: '$recordId'})
    invList({ error, data }) {
        if (data) {
            const inv = data;
            const modifiedTime = new Date(inv.CreatedDate).toLocaleString([], {
                year: 'numeric',
                month: 'numeric',
                day: 'numeric',
                hour: 'numeric',
                minute: 'numeric'
            });
            this.invList = [{
                id: inv.Id,
                userName: inv.CreatedBy.Name,
                modifiedTime: modifiedTime,
                isDisplay: inv.NewValue,
                field: "Special Handling Investor"
            }];
            console.log('@@@@123', JSON.stringify(this.invList));
            
        } else if (error) {
            this.error = error;
            this.invList = [];
        }

    }*/

    @wire(getRecord,{
        recordId: '$recordId',
        fields
    })investor;

    get isDisplay(){
        console.log('@@@1' +JSON.stringify(this.investor.data));
        return getFieldValue(this.investor.data,SPECIAL_HANDLING_INVESTOR);
    }


}