import { LightningElement, api } from 'lwc';

export default class FlowHTMLContainer extends LightningElement {
    @api htmlBody;

    renderedCallback() {
        if (this.htmlBody) {
            this.template.querySelector('.html-body').innerHTML = this.htmlBody;
        }
    }
}