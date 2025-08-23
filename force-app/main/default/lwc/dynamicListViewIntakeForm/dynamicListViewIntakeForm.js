import { LightningElement } from 'lwc';

export default class DynamicListViewIntakeForm extends LightningElement {
    currentTab = 'Draft_Requests';  // Default value for the active tab

    tabs = [
        { label: 'Draft Requests', value: 'Draft_Requests' },
        { label: 'Open Requests', value: 'Open_Requests' },
        { label: 'Completed Requests', value: 'Completed_Requests' },
    ];

    handleTabChange(event) {
        this.currentTab = event.target.value;  
        console.log('Tabset Active: ' + this.currentTab);
    }
}