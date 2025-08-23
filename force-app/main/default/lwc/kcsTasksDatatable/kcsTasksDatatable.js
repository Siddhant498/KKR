import { LightningElement, api, wire, track } from 'lwc';
import getUpcomingTasks from '@salesforce/apex/KcsTasksDatatableCtrl.getUpcomingTasks';
import getPastTasks from '@salesforce/apex/KcsTasksDatatableCtrl.getPastTasks';
import updateTasksRecords from "@salesforce/apex/KcsTasksDatatableCtrl.updateTasksRecords";
import updateTasks from "@salesforce/apex/KcsTasksDatatableCtrl.updateTasks";
import { notifyRecordUpdateAvailable } from "lightning/uiRecordApi";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { updateRecord } from 'lightning/uiRecordApi';
import FORM_FACTOR from "@salesforce/client/formFactor";//KS1-4250


//KS1-4250
const desktopColumns = [
    { label: 'Due Date', fieldName: 'ActivityDate', type: 'date-local',  editable: true, sortable: "true" },
    {
        label: 'Subject',
        fieldName: 'SubjectUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'Subject' }, 
            target: '_blank' 
        },
        sortable: "true" //KS1-3999
    },
    {
        label: 'Assigned To',
        fieldName: 'OwnerId', 
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'AssignedTo' }, 
            target: '_blank'
        },
        sortable: "true" //KS1-3999
    },
    { label: 'Priority', fieldName: 'Priority', type: 'Text', sortable: "true" }, //KS1-3999
    { label: 'Status', fieldName: 'status', type: 'Text', sortable: "true" }, //KS1-3999
    {
        label: 'Comments',//Added for KS1-4120
        type: 'button-icon',
        typeAttributes: {
            iconName: { fieldName: 'meetingNotesIconName' },
            
            alternativeText: 'View Comments', // Alt text for accessibility
            title: 'View Comments', // Tooltip
            variant: 'bare', // Style variant
            name: 'showMeetingNotes' // Button name for event handling
            
        },
      
        initialWidth: 120,
        sortable: "true" //KS1-3999
        
    }
    
];

//KS1-4250
const mobileColumns = [
    { label: 'Due Date', fieldName: 'ActivityDate', type: 'date-local',  editable: true, sortable: "true"
        ,initialWidth:200,
        wrapText: true,
     },
    {
        label: 'Subject',
        fieldName: 'SubjectUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'Subject' }, 
            target: '_blank' 
        },
        sortable: "true"
        ,initialWidth:200,
        wrapText: true,
    },
    {
        label: 'Assigned To',
        fieldName: 'OwnerId', 
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'AssignedTo' }, 
            target: '_blank'
        },
        sortable: "true"
        ,initialWidth:200,
        wrapText: true,
    },
    { label: 'Priority', fieldName: 'Priority', type: 'Text', sortable: "true",
        initialWidth:200,
        wrapText: true,
     },
    { label: 'Status', fieldName: 'status', type: 'Text', sortable: "true",
        initialWidth:200,
        wrapText: true,
     },
    {
        label: 'Comments',//Added for KS1-4120
        type: 'button-icon',
        typeAttributes: {
            iconName: { fieldName: 'meetingNotesIconName' },
            
            alternativeText: 'View Comments', // Alt text for accessibility
            title: 'View Comments', // Tooltip
            variant: 'bare', // Style variant
            name: 'showMeetingNotes' // Button name for event handling
            
        },
      
        // initialWidth: 120,
        sortable: "true"
        ,initialWidth:200,
        wrapText: true,
        
    }
    
];


const TODAY = new Date().toISOString().split('T')[0];

export default class KcsTasksDatatable extends LightningElement {
    @api recordId; // Account record ID
    // columns = columns;//KS1-4250
    pastError;
    upcomingError;
    isLoading = false;
    totalPastTasks = 0;
    totalUpcomingTasks = 0;
    pastRecordsToDisplay = [];
    upcomingRecordsToDisplay = [];
    pastOffset = 0;
    pastLimit = 10;
    upcomingOffset = 0;
    upcomingLimit = 10;
    draftValues = [];
    draftPastValues = [];
    @track subject;
    newValuesubject;
    @track dueDate;
    @track tasks = [];
    @track showModal = false;
    isLoading = false;
    editedMeetingNotes = '';
    taskid;
    @track sortBy; //KS1-3999
    @track sortDirection; //KS1-3999

    //KS1-4250
    get columns(){
        return FORM_FACTOR == 'Small' ? mobileColumns : desktopColumns;
    }

    connectedCallback() {
        this.loadMoreUpcomingData();
        this.loadMorePastData();
    }

     handleRowAction(event) {
        const row = event.detail.row;
        this.taskid = row.Id; // Store the task ID for later use
        this.subject= row.Subject;
        this.editedMeetingNotes = row.Description; // Added for KS1-4120
       
        console.log('Row action triggered for task ID:', this.taskid);
       
        this.showModal = true; // Show the modal
}
   handleCloseModal(){
    console.log('Closing modal',this.showModal);
        this.showModal = false;
    }   

 handleMeetingNotesChange(event) {
        this.editedMeetingNotes = event.target.value; // Update the editedRichText with the textarea value
    }

//Added for KS1-4120 to save teh record with description
    handletaskdessave(event) {

    const tasksToUpdate =  {
                 Id: this.taskid,  // Ensure Id is included
                Description: this.editedMeetingNotes
              
        };
console.log('Task to update:', tasksToUpdate);
    //updates TasksDescription
     updateTasksRecords({ taskdata: tasksToUpdate })
            .then(() => {
                // Handle success
                this.showToast('Success', 'Task updated', 'success');
                this.showModal = false;
                //Added for Ks1-4120 to refresh the data after saving
                this.upcomingRecordsToDisplay = [];
                this.upcomingOffset = 0;
                this.loadMoreUpcomingData();

                this.pastRecordsToDisplay = [];
                this.pastOffset = 0;
                this.loadMorePastData();

                console.log('Record updated successfully');
            })
            .catch(error => {
                // Handle error
                this.showToast('Error updating task',error.body.message, 'error');
                 this.showModal = false;
                console.error('Error updating record:', error);
            });
    }
     async handleSave(event) {
        this.isLoading = true;
        const updatedFields = event.detail.draftValues;
    
        // Prepare the record IDs for notifyRecordUpdateAvailable()
        const notifyChangeIds = updatedFields.map(row => { return { "recordId": row.Id } });

        updateTasks({ data: updatedFields })
            .then(() => {
                this.showToast('Success', 'Task updated', 'success');
                // Refresh LDS cache and wires
                notifyRecordUpdateAvailable(notifyChangeIds);
                // Refresh data after update
                this.upcomingRecordsToDisplay = [];
                this.upcomingOffset = 0;
                this.loadMoreUpcomingData();
            })
            .catch(error => {
                this.showToast('Error updating task',error.body.message, 'error');
                console.log(error.body.message);
            })
            .finally(() => {
                this.isLoading = false; 
                this.draftValues = []; 
            });
       
    }

    async handleSavePast(event) {
        this.isLoading = true;
        const updatedFields = event.detail.draftValues;

        const notifyChangeIds = updatedFields.map(row => ({ "recordId": row.Id }));

        updateTasks({ data: updatedFields })
            .then(() => {
                this.showToast('Success', 'Past Task updated', 'success');
                notifyRecordUpdateAvailable(notifyChangeIds);
                this.pastRecordsToDisplay = [];
                this.pastOffset = 0;
                this.loadMorePastData();
            })
            .catch(error => {
                this.showToast('Error updating task', error.body.message, 'error');
            })
            .finally(() => {
                this.isLoading = false;
                this.draftPastValues = [];
            });
    }

    showToast(title, message, variant){
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant
            })
        );
    }

    loadMoreUpcomingData() {
        this.isLoading = true;
        getUpcomingTasks({ accountId: this.recordId, today: TODAY, limitSize: this.upcomingLimit, offset: this.upcomingOffset })
            .then(result => {
                if (result.error) {
                    this.upcomingError = result.error;
                    this.isLoading = false;
                    return;
                }
                if (result) {
                    this.totalUpcomingTasks = result.totalUpcomingTasks;
                    
                   let filteredData = result.records;
                   filteredData = filteredData.map(record => {
                        return {
                            ...record,
                            SubjectUrl: `/${record.Id}` ,
                             meetingNotesIconName: record.Description ? 'utility:note' : ' ' 
                        };
                    });

                    
                    this.upcomingRecordsToDisplay = [...this.upcomingRecordsToDisplay, ...filteredData];
                    //this.offset += this.limit;
                }
                this.isLoading = false;
                console.log('New Upcoming Records: ', this.upcomingRecordsToDisplay);
            })
            .catch(error => {
                this.upcomingError = 'An error occurred while fetching upcoming Tasks.';
                console.log('Upcoming Error: ', this.upcomingError, error);
                this.isLoading = false;
            });
    }

    handleLoadMore(event) {
        if (this.upcomingRecordsToDisplay.length >= this.totalUpcomingTasks) {
            console.log('Total count: ',this.totalUpcomingTasks);
            event.target.isLoading = false;
            return;
        }
        
        event.target.isLoading = true;

        this.upcomingOffset += this.upcomingLimit;
        this.loadMoreUpcomingData();
    }

    loadMorePastData() {
        this.isLoading = true;
        getPastTasks({ accountId: this.recordId, today: TODAY, limitSize: this.pastLimit, offset: this.pastOffset })
            .then(result => {
                if (result.error) {
                    this.pastError = result.error;
                    this.isLoading = false;
                    return;
                }
                if (result) {
                    this.totalPastTasks = result.totalPastTasks;
                    
                   let filteredData = result.records;
                   filteredData = filteredData.map(record => {
                        return {
                            ...record,
                          
                            SubjectUrl: `/${record.Id}` ,
                             meetingNotesIconName: record.Description ? 'utility:note' : ' ' 
                        };
                    });

                    
                    this.pastRecordsToDisplay = [...this.pastRecordsToDisplay, ...filteredData];
                    //this.offset += this.limit;
                }
                console.log('New Past Records: ', this.pastRecordsToDisplay);
                this.isLoading = false;
            })
            .catch(error => {
                this.pastError = 'An error occurred while fetching past Tasks.';
                console.log('Past Error: ', this.pastError, error);
                this.isLoading = false;
            });
    }

    handleLoadMorePast(event) {
        if (this.pastRecordsToDisplay.length >= this.totalPastTasks) {
            console.log('Total count: ',this.totalPastTasks);
            event.target.isLoading = false;
            return;
        }
        
        event.target.isLoading = true;

        this.pastOffset += this.pastLimit;
        this.loadMorePastData();
    }

    //KS1-3999 start
    doSorting(event) {
        const tableId = event.target.dataset.id;
        this.sortBy = event.detail.fieldName;
        this.sortDirection = event.detail.sortDirection;
        this.sortData(this.sortBy, this.sortDirection, tableId);
    }

    sortData(fieldname, direction, tableId) {
        let parseData;
        if (tableId === 'tableOne') {
            parseData = JSON.parse(JSON.stringify(this.upcomingRecordsToDisplay));
        } else if (tableId === 'tableTwo') {
            parseData = JSON.parse(JSON.stringify(this.pastRecordsToDisplay));
        }

        let keyValue = (a) => {
            if(fieldname === 'OwnerId') {
                return a.AssignedTo;
            }else if(fieldname === 'SubjectUrl') {
                return a.Subject;
            }else{
                return a[fieldname];
            }
        };

        let isReverse = direction === 'asc' ? 1: -1;

        parseData.sort((x, y) => {
            x = keyValue(x) ? keyValue(x) : '';
            y = keyValue(y) ? keyValue(y) : '';
            return isReverse * ((x > y) - (y > x));
        });
        if (tableId === 'tableOne') {
            this.upcomingRecordsToDisplay = parseData;
        } else if (tableId === 'tableTwo') {
            this.pastRecordsToDisplay = parseData;
        }
    }
    //KS1-3999 end
}