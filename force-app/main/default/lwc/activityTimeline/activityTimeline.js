import { LightningElement, api, track, wire } from 'lwc';
import FORM_FACTOR from '@salesforce/client/formFactor';

export default class ActivityTimeline extends LightningElement {
    @api loadMoreCount;
    @api pastActivitiesCount;
    @api pastActivitiesOrder;
    @api upcomingActivitiesOrder;
    @api upcomingActivitiesCount;
    @api recordConfigurationPage;
    @api objectApiName;
    @api recordId;
}