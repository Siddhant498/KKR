import { LightningElement,api } from 'lwc';

export default class ExternalIntegrationBaseComponent extends LightningElement {
    @api titleName;
    @api buttonNameToSearch;
    @api showButton;

    searchHandler(){
        const showSearchComponent = new CustomEvent('searchopen');
        this.dispatchEvent(showSearchComponent);
    }
}