import { LightningElement,api,wire} from 'lwc';
//Import CustomLabel for BannerMessage
import HasHardBouncedBanner from '@salesforce/label/c.HasHardBouncedBanner';
import ImpactedContactList from '@salesforce/apex/ImpactedContactList.getImpactedContactList';
import { getRecord,getFieldValue } from 'lightning/uiRecordApi';
import HARD_BOUNCED_FIELD from "@salesforce/schema/Contact.Has_hard_bounced__c";
import getRelatedCCR from '@salesforce/apex/ImpactedContactList.getRelatedConChangeReq';
import LPAC_MEMBER from "@salesforce/schema/Contact.LPAC_Member_Flag__c";
import CONTACT_BOUNCED_FIELD from "@salesforce/schema/Contact.Contact_Bounce__c";
const fields = [
    HARD_BOUNCED_FIELD,LPAC_MEMBER,CONTACT_BOUNCED_FIELD
];

export default class Hard_Bounced_Banner extends LightningElement {
    @api recordId;
    ImpactedContactBanner;
    contacts;
    error;
    hasPendingCCR;
   

    //Impacted Contact Banner(FECS-5781)
    @wire(ImpactedContactList, {recId: '$recordId'})
    conList({ error, data }) {
        if (data) {
            this.contacts = data;
            this.error = undefined;
            console.log('@@@@123'+JSON.stringify(this.contacts));
            this.ImpactedContactBanner = JSON.stringify(this.contacts);
        } else if (error) {
            this.error = error;
            this.contacts = undefined;
        }
    }

    @wire(getRelatedCCR, {recId: '$recordId'})
    getRelatedCCR({ error, data }) {
        if (data) {
            if(data == true) {
                this.hasPendingCCR = true;
            }
            else {
                this.hasPendingCCR = false;
            }
            this.error = undefined;
            console.log('Response:::'+data);
        } else if (error) {
            this.error = error;
            console.log('error:::'+error);
        }
    }  
    
    //HardBouncedBanner(FECS-4961)
    @wire(getRecord,{
        recordId: '$recordId',
        fields
    })contact;
    
    message = {
        HasHardBouncedBanner,
    };

    get IsDisplay(){
        console.log('@@@1' +this.contact.data);
        return getFieldValue(this.contact.data,HARD_BOUNCED_FIELD);
        
       // return this.contact.data.HARD_BOUNCED_FIELD.value;
    }

    get isLpacContact(){
        console.log('@@@1' +JSON.stringify(this.contact.data));
        return getFieldValue(this.contact.data,LPAC_MEMBER);
        
       // return this.contact.data.HARD_BOUNCED_FIELD.value;
    }

    get isContactBounced(){
        console.log('@@@1' +JSON.stringify(this.contact.data));
        return getFieldValue(this.contact.data,CONTACT_BOUNCED_FIELD);
    }
    


}