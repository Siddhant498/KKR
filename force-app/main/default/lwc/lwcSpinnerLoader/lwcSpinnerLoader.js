import { LightningElement,api } from 'lwc';

export default class LwcSpinnerLoader extends LightningElement {
    @api spinnerText='';
    @api size='medium';
    @api variant='base';

    get helpText(){
        return this.spinnerText?this.spinnerText:'Loading...';
    }
}