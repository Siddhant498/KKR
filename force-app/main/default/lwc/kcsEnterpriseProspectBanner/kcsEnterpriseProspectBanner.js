import { LightningElement , track, wire, api} from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';

const FIELDS = ['Account.KCS_Enterprise_Prospect__c'];

export default class KcsEnterpriseProspectBanner extends LightningElement {

    @api recordId;
    @track selectedEnterpriseProspect = [];
    @track showBanner = false;
    @track bannerTitle = 'Enterprise Prospect';

    @wire(getRecord, {recordId:'$recordId', fields: FIELDS})
    companyRecord({error, data}) {
        if (data) {
            this.selectedEnterpriseProspect = data.fields.KCS_Enterprise_Prospect__c.value;
            if(this.selectedEnterpriseProspect != null && this.selectedEnterpriseProspect.length > 0){
                this.showBanner = true;
            }else{
                this.showBanner = false;
            }
        }else if(error) {
            this.showBanner = false;
        }
    }
}