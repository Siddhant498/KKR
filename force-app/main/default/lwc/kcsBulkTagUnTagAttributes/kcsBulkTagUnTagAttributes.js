import { LightningElement, track, api} from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getContactAttributeTypes from '@salesforce/apex/KcsBulkTagUnTagAttributesCtrl.getAllContactAttributeTypes';
import processContacts from '@salesforce/apex/KcsBulkTagUnTagAttributesCtrl.processContacts';
import overrideInEligibleContacts from '@salesforce/apex/KcsBulkTagUnTagAttributesCtrl.overrideInEligibleContacts';
import tagEligibleContacts from '@salesforce/apex/KcsBulkTagUnTagAttributesCtrl.tagEligibleContacts';
import unTagContacts from '@salesforce/apex/KcsBulkTagUnTagAttributesCtrl.unTagContacts';
import sendEmail from '@salesforce/apex/KcsBulkTagUnTagAttributesCtrl.sendEmail';
import isPpmAttribute from '@salesforce/apex/KcsBulkTagUnTagAttributesCtrl.isPpmAttribute';
import CONTACT_ATTRIBUTE_DASHBOARD_URL from '@salesforce/label/c.Kcs_Contact_Attribute_Dashboard';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';
const columns = [
    { label: 'Contact ID', fieldName: 'Id' }, 
    { label: 'Contact Name', fieldName: 'Name' },
    { label: 'Company Name', fieldName: 'CompanyName'}, 
    { label: 'Contact Email', fieldName: 'Portal_Email__c'}   
];

const attributeColumns = [
    { label: 'Attribute Name', fieldName: 'Name', type: 'text' }
];

export default class KcsBulkTagUnTagAttributes extends NavigationMixin(LightningElement) {

    @track isLoading = false;
    fileName = '';
    tag = false; 
    untag = false;
    showTaggedContacts = false;
    showUnTaggedContacts = false;
    showEligibleContacts = false;
    showIneligibleContacts = false;
    @track showOverrideReason = false;
    columns = columns;
    attributeColumns = attributeColumns;
    @track dashboardLink = CONTACT_ATTRIBUTE_DASHBOARD_URL;
    @track showFirstScreen = true;
    @track showSecondScreen = false;
    @track uploadedContactIds = new Set();
    @track uploadedContacts = [];
    @track csvContent;
    @track taggedContacts = [];
    @track untaggedContacts = [];
    @track eligibleContacts = [];
    @track ineligibleContacts = [];
    selectedEligible = [];
    selectedIneligible = [];
    selectedTagged = [];
    @track selectedAction = ''; // Default action
    @track overrideReason = '';
    @track taggedTableDynamicName = 'Tagged Contacts';
    @track taggedTableDyanmicDesc = '';
    @track actionOptions = [
        { label: 'Tag', value: 'Tag' },
        { label: 'Untag', value: 'Untag' }
    ];
    attributeError = '';
    uploadFileError = '';
    overrideReasonError = '';
    actionError = '';
    showEligibleError = '';
    showIneligibleError = '';
    showTaggedError = '';
    showCommonErrorForTagAction = '';
    @track searchError = false;
    @track allAttributes = [];
    @track filteredAttributes = [];
    @track searchKeyword = '';
    @track selectedAttribute = null;
    @track selectedRecordId; 
    @track isPPM = false;
    connectedCallback() {
        this.loadAttributeOptions();
        //this.showToast('Success', 'Static toast message test.', 'success');
    }

    // Load Contact Attribute Types
    loadAttributeOptions() {
        getContactAttributeTypes()
            .then(result => {
                this.allAttributes = result.map(attr => ({
                    Name: attr.Name,
                    Id: attr.Id
                }));
                //this.filteredAttributes = this.allAttributes; 
            })
            .catch(error => {
                console.error('Error fetching attribute options:', error);
            });
    }

     // Filter attributes based on search input
     handleSearchChange(event) {
        const keyword = event.target.value.toLowerCase();
        this.searchKeyword = keyword;

        if (!keyword) {
            this.filteredAttributes = [];
            return;
        }

        this.filteredAttributes = this.allAttributes
            .filter((attr) => attr.Name.toLowerCase().includes(keyword))
            .slice(0, 5); // Limit results to top 5
        if(this.filteredAttributes.length === 0 && this.searchKeyword != ''){
            //console.log('filtert list', this.filteredAttributes.length);
            this.searchError = true;
        }else{
            this.searchError = false;
        }
        
        
    }

    // Handle row selection from datatable
    handleAttributeSelect(event) {
        this.attributeError = '';
        const selectedName = event.target.textContent;
        this.selectedAttribute = this.allAttributes.find(
            (attr) => attr.Name === selectedName
        );
        if(this.selectedAttribute.Id != null)
        {
            isPpmAttribute({ recordIds: [this.selectedAttribute.Id] })
            .then((result) => {
                this.isPPM = result;
                this.uploadFileError = '';
                //console.log(`Is Parent Not KKR: ${this.isPPM}`);
            })
            .catch((error) => {
                console.error('Error in Apex call:', error);
                this.error = 'Failed to validate parent name.';
                this.isPPM = false; // Default to false in case of error
            });
        }else{
            this.isPPM = false;
        }
        //this.selectedRecordId = this.selectedAttribute.Id;

        this.filteredAttributes = []; // Clear search results
        this.searchKeyword = ''; // Clear search input
    }

    // Remove the selected attribute
    handleRemoveAttribute() {
        this.selectedAttribute = null; // Clear the selected attribute
        
    }

   
    handleFileChange(event) {
        this.uploadedContactIds.clear();
        const file = event.target.files[0];
        if (file && file.type === 'text/csv') {
            this.uploadFileError = '';
            this.fileName = file.name;
            //console.log('file name ' + this.fileName);
            this.readFile(file);
        } else {
            alert('Please upload a valid CSV file');
        }
    }
    // Read the file and parse CSV content
    readFile(file) {
        const reader = new FileReader();
        reader.onload = () => {
            const content = reader.result;
            this.parseCSV(content);
        };
        reader.onerror = (error) => {
            console.error('Error reading file', error);
            this.uploadFileError = 'An error occurred while reading the file. Please try again.';
        };
        reader.readAsText(file);
    }
    // Parse CSV content and extract ContactIds
    parseCSV(content) {
       // const rows = content.split('\n');
        const rows = content.split('\n').map(row => row.trim());
        if (rows.length === 0) {
            this.uploadFileError = 'The uploaded file is empty.';
            return;
        }
        const headers = rows[0].split(',').map(header => header.trim());

        
        // Check for the required 'ContactId' column
        if (!headers.includes('Contact ID')) {
            this.uploadFileError = 'The uploaded file must include a "Contact ID" column.';
            return;
        }
       // Find the column index for ContactId
        const contactIdIndex = headers.indexOf('Contact ID');
        /*if (contactIdIndex === -1) {
            console.error('No ContactId column found');
            return;
        }*/
        this.uploadFileError = ''; //clear any previous errors
        this.csvContent = content;
        // Loop through rows and extract ContactId
        for (let i = 1; i < rows.length; i++) {
            //const columns = rows[i].split(',');
            const columns = rows[i].split(',').map(column => column.trim());
            if (columns[contactIdIndex]) {
                this.uploadedContactIds.add(columns[contactIdIndex].trim());
            }
        }
        // Output ContactIds to the console
        console.log('Extracted ContactIds:', this.uploadedContactIds);
    }

    handleNext() {
        if (this.selectedAttribute == null) {
            this.attributeError = ' Please select an attribute name';
            return;
        }
        if(!this.tag && !this.untag)
        {
            this.actionError = ' Please select an action';
            return;
        }
        if(this.uploadedContactIds.size == 0)
        {
            this.uploadFileError = 'Please upload a CSV file with the Contact Ids';
            return;
        }
        //console.log('size of contact Ids:', this.uploadedContactIds.size);
        if(this.isPPM && this.uploadedContactIds.size > 100){
            this.uploadFileError = 'The system cannot process more than 100 contacts at a time for PPM-related attributes. Please reduce the number of contacts in the file and try again.';
            return;
        }
       
        this.showFirstScreen = false;
        this.showSecondScreen = true;
        const contactIdsArray = Array.from(this.uploadedContactIds);
        this.isLoading = true;
        // Fetch contacts for second screen
        processContacts({ 
            attributeTypeId: this.selectedAttribute.Id, 
            contactIds: contactIdsArray 
        })
            .then(result => {
                console.log('Result', result);
                this.taggedContacts = this.formatContacts(result.tagged);
                this.eligibleContacts = this.formatFilterPortalEmailContacts(result.eligible);              // KS1-3924 eligible contacts records list
                this.ineligibleContacts = this.formatFilterPortalEmailContacts(result.ineligible);          // KS1-3924 Ineligible contacts records list
                this.untaggedContacts = this.formatContacts(result.untagged);
                // Dynamically update table visibility based on action
                //this.handleActionChange({ target: { value: this.selectedAction } });
                this.updateTablesVisibility();
            })
            .catch(error => {
                console.error('Error processing contacts:', error);
            })
            .finally(() => {
                this.isLoading = false;
            });

    }

    //KS1-3924 filter contact records as per our requirement for Ineligible
    formatFilterPortalEmailContacts(contacts){
        return contacts.filter(contact => {
            const accountRecordType = contact.Account?.RecordType?.Name === 'CKA';
            const contactEmail = !contact.Portal_Email__c || contact.Portal_Email__c.trim() === '';
            const ppmAttribute = this.isPPM;
            
            const filterContacts = accountRecordType && contactEmail && ppmAttribute;
            
            return !filterContacts;

        }).map(contact => ({
            ...contact,
            CompanyName: contact.Account ? contact.Account.Name : '', 
        }));
    }

    formatContacts(contacts) {
        return contacts.map(contact => ({
            ...contact,
            CompanyName: contact.Account ? contact.Account.Name : '', 
        }));
    }

    handleDownloadExcel(event) {
        event.preventDefault(); // Prevent default behavior
        event.stopPropagation(); // Stop the event from bubbling up
        if (!this.csvContent || !this.fileName) {
            alert('No file available for download.');
            return;
        }
    
        // Create a Blob with the correct MIME type
        const blob = new Blob([this.csvContent], { type: 'application/octet-stream' });
    
        // Create a URL for the Blob object
        const url = URL.createObjectURL(blob);
    
        // Create an anchor element to trigger the download
        const link = document.createElement('a');
        link.href = url;
        link.download = this.fileName;
    
        // Append the link to the body, trigger the click, and remove the link
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
    
        // Clean up the object URL
        URL.revokeObjectURL(url);
    }
    
    
    handleActionChange(event) {
        this.actionError = '';
        //const selectedAction = event.target.value;
        this.selectedAction = event.target.value; 
        if (this.selectedAction === 'Untag') {
            this.tag = false;
            this.untag = true;
            this.taggedTableDynamicName = 'Eligible Contacts';
            this.taggedTableDyanmicDesc = 'The Contacts listed below are eligible to be untagged from the attribute. Please select the Contacts you wish to Untag. ';

        } else if (this.selectedAction === 'Tag') {
            this.untag = false;
            this.tag = true;
            this.taggedTableDynamicName = 'Tagged Contacts';
            this.taggedTableDyanmicDesc = 'The contacts listed below are already tagged to this attribute.';
        }
    }

    updateTablesVisibility(){
        if (this.selectedAction === 'Untag') {
            this.tag = false;
            this.untag = true;
            //show untagged contacts table 
            this.showUnTaggedContacts = this.untaggedContacts.length > 0;
            //console.log('Inside untag action showUnTaggedContacts', this.showUnTaggedContacts);
            // Show tagged contacts table, if any tagged contacts exist
            this.showTaggedContacts = this.taggedContacts.length > 0;
            this.showTaggedError = this.showTaggedContacts ? '' : 'The uploaded file does not contain any new contacts to untag from this attribute.';
            
            // Hide eligible and ineligible contacts tables
            this.showEligibleContacts = false;
            this.showEligibleError = '';
            this.showIneligibleContacts = false;
            this.showIneligibleError = '';
            this.showCommonErrorForTagAction = '';
            //clear selected eligible and ineligible lists
            this.selectedEligible = [];
            this.selectedIneligible = [];
        } else if (this.selectedAction === 'Tag') {
            this.untag = false;
            this.tag = true;
            this.showTaggedContacts = this.taggedContacts.length > 0;
            
            // Show eligible contacts table, if any eligible contacts exist
            this.showEligibleContacts = this.eligibleContacts.length > 0;
            this.showIneligibleContacts = this.ineligibleContacts.length > 0;
            if(!this.showEligibleContacts && !this.showIneligibleContacts) {
                this.showCommonErrorForTagAction = 'The uploaded file does not contain any new contacts to tag to this attribute.';
            }else{
                this.showEligibleError = this.showEligibleContacts ? '' : 'No Contacts are eligible for this attribute.';
                this.showIneligibleError = this.showIneligibleContacts ? '' : 'No Contacts are ineligible for this attribute.';
                this.showCommonErrorForTagAction = '';
            }
            
            
            // Hide tagged contacts table
            //this.showTaggedContacts = false;
            this.showUnTaggedContacts = false;
            this.showTaggedError = '';
            //clear selected tagged list
            this.selectedTagged = [];
        }
        if(this.tag && this.ineligibleContacts.length > 0){
            this.showOverrideReason = true;
        }else{
            this.showOverrideReason = false;
        }
    }

    get isTagSelected() {
        return this.tag;
    }

    get isUnTagSelected() {
        return this.untag;
    }
        

    handleRowSelection(event) {
        const selectedRows = Array.from(event.detail.selectedRows);
        const dataTable = event.target.dataset.table; 
        //console.log('selected rows:', selectedRows);
       
        if (dataTable === 'eligible') {
            this.selectedEligible = selectedRows.map(row => row.Id);
           //console.log('Selected Eligible Contact IDs:', this.selectedEligible);
        } else if (dataTable === 'ineligible') {
            this.selectedIneligible = selectedRows.map(row => row.Id);
           // console.log('Selected Ineligible Contact IDs:', this.selectedIneligible);
        }else if (dataTable === 'tagged') {
            this.selectedTagged = selectedRows.map(row => row.Id);
           // console.log('Selected Tagged Contact IDs:', this.selectedTagged);
        }
    }
    

    handleReasonChange(event) {
        this.overrideReason = event.target.value;
       /* if (!this.overrideReason) {
            this.overrideReasonError = 'Override Reason is required for tagging ineligible contacts.';
        } else {
            this.overrideReasonError = ''; // Clear any existing errors
        }*/
    }

    handleCancel() {
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'Contact',
                actionName: 'list'
            },
            state: {
                filterName: 'Recent' // Use 'AllContacts' or any other list view API name as needed
            }
        });
        //this.closeAction();
    }

    handlePrevious() {
        this.showFirstScreen = true;
        this.showSecondScreen = false;
    }


    handleSubmit() {
        const contactAttrTypeId = this.selectedAttribute?.Id;
    
        // Validate that an attribute is selected
        if (!contactAttrTypeId) {
            this.attributeError = 'Attribute Name is required.';
            return;
        } else {
            this.attributeError = ''; // Clear any existing errors
        }
    
        // Validation for override reason if ineligible contacts are selected
        if (this.tag && this.selectedIneligible.length > 0 && !this.overrideReason) {
            this.overrideReasonError = 'Override Reason is required for tagging ineligible contacts.';
            return;
        } else {
            this.overrideReasonError = ''; // Clear any existing errors
        }
        
        if(this.tag && this.selectedEligible.length === 0 && this.selectedIneligible.length === 0) {
            this.showToast('Error','Please select at least one contact before submitting.',  'error');
            return;
        }else if(this.untag && this.selectedTagged.length === 0){
            this.showToast('Error','Please select at least one contact before submitting.',  'error');
            return;
        }
        
    
        const tagEligiblePromise = this.tag && this.selectedEligible.length > 0
            ? tagEligibleContacts({
                    contactAttrTypeId,
                    contactIds: this.selectedEligible,
                })
            : Promise.resolve();
    
        const overrideIneligiblePromise = this.tag && this.selectedIneligible.length > 0
            ? overrideInEligibleContacts({
                    contactAttrTypeId,
                    reason: this.overrideReason,
                    contactIds: this.selectedIneligible,
                })
            : Promise.resolve();
    
        const untagPromise = this.untag && this.selectedTagged.length > 0
            ? unTagContacts({
                    contactAttrTypeId,
                    contactIds: this.selectedTagged,
                })
            : Promise.resolve();

        this.isLoading = true;
    
        Promise.all([tagEligiblePromise, overrideIneligiblePromise, untagPromise])
            .then((results) => {
                if (this.tag) {
                    if (this.selectedEligible.length > 0) {
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Success',
                                message: 'Eligible contacts successfully tagged.',
                                variant: 'success',
                            })
                        );
                    }
                    if (this.selectedIneligible.length > 0) {
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Success',
                                message: 'Ineligible contacts successfully submitted for approval.',
                                variant: 'success',
                            })
                        );
                    }
                } else if (this.untag && this.selectedTagged.length > 0) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Success',
                            message: 'Contacts successfully untagged.',
                            variant: 'success',
                        })
                    );
                }
    
                // Send Email Notification
                this.sendEmailNotification(this.selectedAttribute.Name, this.selectedAction, this.overrideReason);
            })
            .catch((error) => {
                console.error('Error during operation:', error);
                this.showToast('Error', 'An error occurred while processing contacts.', 'error');
            })
            .finally(() => {
                this.isLoading = false;
                this.resetSelections();
                this.closeAction();
                setTimeout(() => {
                    location.reload();
                }, 2000);
            });
    }
        

    sendEmailNotification(attributeName, action, reason) {
        const contactMap = {
            eligibleContactIds: this.eligibleContacts.map(contact => contact.Id),
            selectedEligibleContactIds: this.selectedEligible,
            ineligibleContactIds: this.ineligibleContacts.map(contact => contact.Id),
            selectedInEligibleContactIds: this.selectedIneligible,
            taggedContactIds: this.taggedContacts.map(contact => contact.Id),
            selectedTaggedContactIds: this.selectedTagged,
            alreadyUntaggedContactIds: this.untaggedContacts.map(contact => contact.Id),
        };

        console.log('contactMap:', JSON.stringify(contactMap));
        sendEmail({ attributeName, action, reason, fileContent: this.csvContent, fileName: this.fileName, contactMap  })
            .then(() => {
                console.log('Email sent successfully');
                this.showToast('Success', 'Email sent successfully.', 'success');
            })
            .catch((error) => {
                console.error('Error sending email:', error);
                this.showToast('Error', 'Failed to send email notification.', 'error');
            });
    }
    resetSelections() {
        this.selectedEligible = [];
        this.selectedIneligible = [];
        this.selectedTagged = [];
        this.overrideReason = '';
        this.showFirstScreen = false;
        this.showSecondScreen = false;
    }
    
    // Utility function to show toast messages
    showToast(title, message, variant) {
        console.log('Inside showToast method');
        /*const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });*/
        this.dispatchEvent(new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        }));
    }


    closeAction(){
        this.dispatchEvent(new CloseActionScreenEvent());
      }
    
}