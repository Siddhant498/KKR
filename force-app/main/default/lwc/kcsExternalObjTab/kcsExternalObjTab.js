import { LightningElement, track, api, wire } from 'lwc';
import getRelatedContacts from '@salesforce/apex/KCSExternalObjController.getRelatedContacts';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import emailReport from '@salesforce/apex/InvestorOrderReportService.emailReport';
import Id from '@salesforce/user/Id';
import { getRecord } from 'lightning/uiRecordApi';
import userEmailFIELD from '@salesforce/schema/User.Email';

export default class KcsExternalObjTab extends LightningElement {
    @track coInvestDealsContacts = [];
    @api recTypeName;
    @track filteredCoInvestDealsContacts = [];
    @track error;
    @api orderColumns;
    @api sectionRecordTypeName;
    
    
    @track selectedFilter = 'OnHold'; // Default to Active
    @track searchText = ''; // Text for search input
    @track userId = Id;
    @track currentUserEmail;

    @api recordId; // Dynamic record Id
    @api sectionName;
    connectedCallback() {
        this.loadCoInvestDealsContacts();
    }
    get isCoInvestSection() {
        return this.sectionRecordTypeName === 'Co-Invest';
    }

    loadCoInvestDealsContacts() {
        
        getRelatedContacts({ parentId: this.recordId})
            .then(result => {
                this.filterRecords(result);
                this.filterContacts(); // Initial filtering
            })
            .catch(error => {
                this.error = error;
                console.error('Error fetching related contacts: ', this.error);
                const toastEvent = new ShowToastEvent({
                    title: 'Error',
                    message: error.body.message, // Accessing error message
                    variant: 'error',
                });
                this.dispatchEvent(toastEvent);
            });
        }

    /*filterContacts() {
        // Filter already fetched contacts based on isActive and searchText
        /*const isActive = this.selectedFilter === 'Active' ? true : false;
        this.filteredCoInvestDealsContacts = this.coInvestDealsContacts
            .filter(contact => contact.Active_User__c === isActive)
            .filter(contact => contact.Name.toLowerCase().includes(this.searchText.toLowerCase()));
        this.filteredCoInvestDealsContacts = this.coInvestDealsContacts.filter(contact => {
            return contact.dealName.toLowerCase().includes(this.searchText.toLowerCase());
        });
        console.log('Checking result direct2',this.filteredCoInvestDealsContacts);
    }*/
    filterRecords(result) {
        // Filter the result based on the record types
        if(this.sectionRecordTypeName == 'Co-Invest'){
                this.coInvestDealsContacts = result.filter(record => 
                this.recTypeName.includes(record.recordTypeNameOfRecord) 
            );
        }else{
             this.coInvestDealsContacts = result.filter(record => 
             this.recTypeName.includes(record.recordTypeNameOfRecord) &&
             record.product === this.sectionRecordTypeName &&
             record.agencyPrincipal !== 'Principal');
        }
        
    }

    filterContacts() {
        const filterArray = this.getFilterArray(this.selectedFilter);
        this.filteredCoInvestDealsContacts = this.coInvestDealsContacts.filter(order => {
            if(this.selectedFilter === 'OnHold'){
                return (
                    !filterArray.includes(order.dealStatus) && 
                    order.dealName.toLowerCase().includes(this.searchText.toLowerCase())
                );
            }else{
                return (
                    filterArray.includes(order.dealStatus) && 
                    order.dealName.toLowerCase().includes(this.searchText.toLowerCase())
                );
            }
            
        });
        
        // Now you can pass this.filteredCoInvestDealsContacts to Apex if needed
        // Example: this.callApexMethod(this.filteredCoInvestDealsContacts);
    }

    get filterOptions() {
        return [
            { label: 'Live Deals', value: 'OnHold' },
            { label: 'Closed Deals', value: 'Closed' },
            { label: 'Dead Deals', value: 'Dead' }
        ];
    }

    getFilterArray(filterValue) {
        switch (filterValue) {
            case 'OnHold':
                return ['Dead', 'On Hold','Closed'];
            case 'Closed':
                return ['Closed'];
            case 'Dead':
                return ['Dead'];
            default:
                return [];
        }
    }

    handleFilterChange(event) {
        console.log('Handle filter Change',event.detail.value);
        this.selectedFilter = event.detail.value;
        this.filterContacts(); // Reload data based on new filter
    }
    handleSearchChange(event) {
        this.searchText = event.target.value;
        this.filterContacts(); // Filter based on search text
    }
    @wire(getRecord, { recordId: Id, fields: [userEmailFIELD]}) 
    currentUserInfo({error, data}) {
        if (data) {
            this.currentUserEmail = data.fields.Email.value;

        } else if (error) {
            this.error = error ;
        }
    }
    handleEmailReport(event) {
        emailReport({ 
            userEmail: this.currentUserEmail, 
            cpgId: this.recordId 
        })
            .then(result => {
                if(result == true){
                    const toastEvent = new ShowToastEvent({
                        title: 'Success',
                        message: 'Email Report Sent Successfully', // Accessing error message
                        variant: 'success',
                    });
                    this.dispatchEvent(toastEvent);
                }
                else if(result==false){
                    const toastEvent = new ShowToastEvent({
                        title: 'Error',
                        message: 'Unsuccessful, please contact system administrator', // Accessing error message
                        variant: 'error',
                    });
                    this.dispatchEvent(toastEvent);
                }
            })
            .catch(error => {
                // Handle error
            });
        
    
    }
    handleExportExcel() {
        // Prepare co-investment deals data
        const coInvestDealsData = [
            ['Deal Name', 'Deal Status', 'Close Date', 'Order Status', 'Indication for Co-Investment', 'Final Allocation'],
            ...this.filteredCoInvestDealsContacts.map(contact => {
                const closeDate = new Date(contact.closedDate); // Parse the date string to a Date object
                closeDate.setDate(closeDate.getDate() - 1); // Reduce the day by one
                const formattedCloseDate = closeDate.toISOString().split('T')[0]; // Format the date as "YYYY-MM-DD"
                return [
                    `"${contact.dealName}"`, // Wrap deal name within double quotes
                    `"${contact.dealStatus}"`, 
                    `"${formattedCloseDate}"`, // Use the decremented date
                    `"${contact.orderStatus}"`,
                    `"${contact.indicationForCoInvest !== undefined ? contact.indicationForCoInvest : ''}"`, // Provide default value if undefined
                    `"${contact.finalAllocation !== undefined ? contact.finalAllocation : ''}"` 
                ];
            })
        ];
    
        // Convert data to CSV format
        const csvData = coInvestDealsData.map(row => row.join(',')).join('\n');
    
        // Create a data URI for the CSV content
        const csvURI = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csvData);
    
        // Create a download link and trigger download
        const a = document.createElement('a');
        a.href = csvURI;
        a.download = 'Co-Invest Deals.csv';
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
    }
    
}