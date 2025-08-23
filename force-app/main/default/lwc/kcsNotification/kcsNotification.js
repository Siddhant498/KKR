import { LightningElement,api, track,wire } from 'lwc';
import getCoverageTeam from '@salesforce/apex/KCSNotificationLWCController.getCoverageTeam';
import getIntAttendees from '@salesforce/apex/KCSNotificationLWCController.getIntAttendees';
import getProjectLotusAtt from '@salesforce/apex/KCSNotificationLWCController.getProjectLotusAtt';
import getRelatedNotiList from '@salesforce/apex/KCSNotificationLWCController.getRelatedNotificationListRecords';
import getContactDetails from '@salesforce/apex/KCSNotificationLWCController.getContactDetails';
import PRJLOTUSDL from '@salesforce/label/c.KCS_Project_Lotus_DL_List';

export default class KcsNotification extends LightningElement {
    @track intAttList;
    @api accessIntAtteFromParent;
    @api actRecordId;
    @track _intAttFromParent;
    @track _prjtLotusFromParent;
    @track selectedContactsSearch = [];
    @track selectedContactsInt = [];
    @track selectedContactsCov = [];
    @track existingCoverageTeamData = [];
    @track intAttendiesData = [];
    @api selectedRows = []; // Attribute to store selected rows
    @api selectedRowJustForSearch = [];
    @track selectedRowsSearch = []; // Attribute to store selected rows from Search
    @track selectedRowsInt = []; // Attribute to store selected rows from Int
    @track selectedRowsCov = []; // Attribute to store selected rows from Cov
    @track selectedRowsApex = []; // Attribute to store selected rows from Apex
    @track searchTerm = '';
    @track contacts = [];
    @track selectedSearchRow=[];
    @track selectedIntAttRow=[];
    @track selectedCovTeamRow=[];
    @track selectedCovTeamApex=[];
    @api selectedFinalRow=[];
    @track _selectedIdIntFromParent = [];
    @track filteredSelectedCovTeamApex = []
    @track filteredSelectedCovTeamApexId = []
    @track _deletedValueInt = [];
    @api resultApex = [];
    @track flag = false;
    isPriAccChanged = true;
    // START KS1-4116 Changes
    _initialSelectedFinalRow = [];
    _hasUnsavedChanges = false;
    // End KS1-4116 Changes
    employeeColumns = [
        { label: 'Name', fieldName: 'Name' },
        { label: 'Email', fieldName: 'Email' }
    ];
    

    connectedCallback(){
        if(typeof this.actRecordId !== "undefined"){
            getRelatedNotiList({ actId : this.actRecordId })
            .then(result => {
                
                this.selectedCovTeamApex = result;
                this.selectedFinalRow = result;
               // this.selectedFinalRow = [...this.selectedSearchRow,...this.selectedIntAttRow,...this.selectedCovTeamRow,...this.selectedCovTeamApex];
                this.filteredSelectedCovTeamApex = [...this.selectedFinalRow];
                const dataSelected = result.map(obj => obj.Id);
                this.selectedRowsApex = [...dataSelected]
                this.selectedRows = [...dataSelected];
               // this.selectedRows = [...this.selectedRowsSearch,...this.selectedRowsInt,...this.selectedRowsCov,...this.selectedRowsApex];
                
            })
            .catch(error => {
                console.log(JSON.stringify(error));
                
            });
        }
        this._initialSelectedFinalRow = JSON.parse(JSON.stringify(this.selectedFinalRow)); // KS1-4116 Changes
    }
    @api
    get intAttFromParent() {
        return this._intAttFromParent;
    }

    set intAttFromParent(value) {
        if(this.flag == false){
            this._intAttFromParent = value;
            this.flag = true;
            this.handleAttendies();
            this.flag = false;
        }
        
    }

    @api
    get prjtLotusFromParent() {
        return this._prjtLotusFromParent;
    }

    set prjtLotusFromParent(value) {
            this._prjtLotusFromParent = value;
            if(value != ''){
                this.handleProjectLotus(value);
            }    
    }

    @api 
    get primaryAccount() {
        return this._primaryAccount;
    }
    set primaryAccount(value){
        //this._primaryAccount = value;
        
            this.handleCoverageTeam(value);
        //}
    }

    @api 
    get deletedValueInt(){
        return this._deletedValueInt;
    }

    set deletedValueInt(value) {
        this._deletedValueInt = value;
        if(this._deletedValueInt.length > 0){
            this.flag = true;
            this.handleAttendies();
            this.flag = false;
        }
    }

    @api
    get selectedIdIntFromParent() {
        return this._selectedIdIntFromParent;
    }
    set selectedIdIntFromParent(value) {
        this._selectedIdIntFromParent = value;
    }
    
    

    
    handleAttendies(event)
    {
        
        getIntAttendees({ intAttList: JSON.stringify(this._intAttFromParent) })
		.then(result => {
                
			    this.intAttendiesData = result;
                const intAttendiesDataIds = new Set(this.intAttendiesData.map(item => item.Id));
                this.filteredSelectedCovTeamApex = this.filteredSelectedCovTeamApex.filter(item => 
                    !intAttendiesDataIds.has(item.Id) && 
                    !this._selectedIdIntFromParent.includes(item.Id)
                );
                
                const filteredResult = result.filter(item => !this._selectedIdIntFromParent.includes(item.Id));
                
                const event = new CustomEvent('filteredresultupdate', {
                    detail: filteredResult
                });

                this.dispatchEvent(event);
                if(this.actRecordId != null){
                    
                    const validFilteredResult = filteredResult.filter(item => item !== undefined && item !== null);
                    const validFilteredSelectedCovTeamApex = this.filteredSelectedCovTeamApex.filter(item => item !== undefined && item !== null);
                    const selectedFinalRowIds = new Set(this.selectedFinalRow.map(item => item.Id));

                    // Function to filter out duplicates based on IDs
                    const filterDuplicates = (array) => array.filter(item => !selectedFinalRowIds.has(item.Id));
                    
                    const filteredValidFilteredResult = filterDuplicates(validFilteredResult);
                    const filteredValidFilteredSelectedCovTeamApex = filterDuplicates(validFilteredSelectedCovTeamApex);
                    const filteredSelectedSearchRow = filterDuplicates(this.selectedSearchRow);
                    const filteredSelectedCovTeamRow = filterDuplicates(this.selectedCovTeamRow);
                    // Update selectedFinalRow with filtered records
                    const combinedArray = [
                        ...this.selectedFinalRow,
                        ...filteredValidFilteredResult,
                        ...filteredValidFilteredSelectedCovTeamApex,
                        ...filteredSelectedSearchRow,
                        ...filteredSelectedCovTeamRow
                    ];
                    if(this._deletedValueInt.length > 0){
                        this.selectedFinalRow = combinedArray.filter(row => !this._deletedValueInt.includes(row.Id));
                    }else{
                        this.selectedFinalRow = [...combinedArray];
                    }
                }else if(this.actRecordId == null){
                    const selectedFinalRowIds = new Set(this.selectedFinalRow.map(item => item.Id));

                    // Function to filter out duplicates based on IDs
                    const filterDuplicates = (array) => array.filter(item => !selectedFinalRowIds.has(item.Id));

                    // Filter out duplicates from the new arrays
                    const filteredFilteredResult = filterDuplicates(filteredResult);
                    const filteredSelectedSearchRow = filterDuplicates(this.selectedSearchRow);
                    const filteredSelectedCovTeamRow = filterDuplicates(this.selectedCovTeamRow);

                    // Update selectedFinalRow with filtered records
                    const combinedArray = [
                        ...this.selectedFinalRow,
                        ...filteredFilteredResult,
                        ...filteredSelectedSearchRow,
                        ...filteredSelectedCovTeamRow
                    ];
                    
                    // Filter out rows where the ID is in _deletedValueInt
                    if(this._deletedValueInt.length >0 ){
                        this.selectedFinalRow = combinedArray.filter(row => !this._deletedValueInt.includes(row.Id));
                    }else{
                        this.selectedFinalRow = [...combinedArray];
                    }
                    
                    //this.selectedFinalRow = [...filteredResult,...this.selectedSearchRow,...this.selectedCovTeamRow];
                }
               

                const filteredIds = this.intAttendiesData
                .map(contact => contact.Id)
                .filter(id => !this._selectedIdIntFromParent.includes(id));
                
                this.selectedContactsInt = [
                    ...this.selectedRows,
                    ...filteredIds
                ];
                
               // this.selectedRows = [...this.selectedContactsInt];
               // this.selectedFinalRow = this.selectedFinalRow.filter(row => this.selectedRows.includes(row.Id));
               const dataSelected = this.selectedFinalRow.map(obj => obj.Id);
                this.selectedRows = [...dataSelected];

		})
		.catch(error => {
			this.intAttendiesData = undefined;
		})
       
        
    }
    
    handleCoverageTeam(value)
    {
        if(this._primaryAccount != value){
            this._primaryAccount = value;
        
                getCoverageTeam({ accountId: this._primaryAccount })
                .then(result => {
                    //this.coverageTeamData = result;
                    if(this.existingCoverageTeamData.length > 0){
                        this.selectedFinalRow = this.selectedFinalRow.filter(item2 => 
                            !this.existingCoverageTeamData.some(item1 => item1.Id === item2.Id)
                        );
                    }
                    this.existingCoverageTeamData = result;
                    this.selectedFinalRow = [...result,...this.selectedFinalRow];
                            let uniqueSelectedFinalRow = [];
                            let recordIds = new Set();
                            for (let record of this.selectedFinalRow) {
                                if (!recordIds.has(record.Id)) {
                                    recordIds.add(record.Id);
                                    uniqueSelectedFinalRow.push(record);
                                }
                            }
                            this.selectedFinalRow = uniqueSelectedFinalRow;
                            const dataSelected = this.selectedFinalRow.map(obj => obj.Id);
                            this.selectedRows = [...dataSelected];
                })
                .catch(error => {
                    //this.coverageTeamData = undefined;
                })
        }    
       
    }
    

   


    selectAllRows() {
        // Set all rows as selected
        this.selectedRows = this.selectedFinalRow.map(row => row.id);
    }

    handleProjectLotus(event){
        if(event == 'add' ){
            getProjectLotusAtt()
            .then(result => {
                if(result != ''){
                    this.selectedFinalRow = [...result,...this.selectedFinalRow];
                    let uniqueSelectedFinalRow = [];
                    let recordIds = new Set();
                    for (let record of this.selectedFinalRow) {
                        if (!recordIds.has(record.Id)) {
                            recordIds.add(record.Id);
                            uniqueSelectedFinalRow.push(record);
                        }
                    }
                    this.selectedFinalRow = uniqueSelectedFinalRow;
                    const dataSelected = this.selectedFinalRow.map(obj => obj.Id);
                    this.selectedRows = [...dataSelected];
                   // this.selectedRows = this.selectedFinalRow.map(row => row.id);
                }
                
            })
        }if(event == 'remove' ){
            let uniqueSelectedFinalRow = [];
                    for (let record of this.selectedFinalRow) {
                        if (!PRJLOTUSDL.includes(record.Id)) {
                            uniqueSelectedFinalRow.push(record);
                        }
                    }
                    this.selectedFinalRow = uniqueSelectedFinalRow;
                    const dataSelected = this.selectedFinalRow.map(obj => obj.Id);
                    this.selectedRows = [...dataSelected];
        }

    }
    handleRowAction(event) {
        const selectedRows = event.detail.selectedRows;
        this.selectedRows = selectedRows;
        if (selectedRows.length > 0) {
           this.selectedFinalRow = selectedRows;
           const dataSelected = this.selectedFinalRow.map(obj => obj.Id);
            this.selectedRows = [...dataSelected];
        }
        this.handleSelectionChange(); // KS1-4116 Changes
    }

    handleContactChange(event) {
        // Get the selected contact Id from the event detail
        const contactId = event.target.value;
        
        if (contactId) {
            getContactDetails({ contactId :contactId })
            .then(result => {
                this.selectedFinalRow = [...result,...this.selectedFinalRow];
                    let uniqueSelectedFinalRow = [];
                    let recordIds = new Set();
                    for (let record of this.selectedFinalRow) {
                        if (!recordIds.has(record.Id)) {
                            recordIds.add(record.Id);
                            uniqueSelectedFinalRow.push(record);
                        }
                    }
                    this.selectedFinalRow = uniqueSelectedFinalRow;
                    const dataSelected = this.selectedFinalRow.map(obj => obj.Id);
                    this.selectedRows = [...dataSelected];
            })
            .catch(error => {
                console.error('Error fetching contact details: ', error);
            });
            const form = this.template.querySelector('lightning-record-edit-form');
            if (form) {
                const inputFields = this.template.querySelectorAll('lightning-input-field');
                inputFields.forEach(inputField => {
                    inputField.reset(); // Reset each field inside the form
                });
            }
            this.handleSelectionChange();
        }
    }

    // START : 4116 Changes
    handleSelectionChange() {
        this._hasUnsavedChanges = JSON.stringify(this.selectedFinalRow) !== JSON.stringify(this._initialSelectedFinalRow);
        this.dispatchEvent(new CustomEvent('changeidentified', { detail: { hasUnsavedChanges: this._hasUnsavedChanges } }));
    }
    // END : 4116 Changes
}