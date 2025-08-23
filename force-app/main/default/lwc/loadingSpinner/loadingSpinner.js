import { LightningElement, api } from 'lwc';

export default class LoadingSpinner extends LightningElement {
    @api isLoading;
    @api size = "medium";
    @api alternativeText="Loading...";
    @api variant;
    @api divClass;
}