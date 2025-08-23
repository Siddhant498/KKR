import { LightningElement, track, api, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import fetchOpportunityTeamMembers from '@salesforce/apex/KCS_OpportunityTeamController.fetchOpportunityTeamMembers';
import saveOpportunityTeamMembers from '@salesforce/apex/KCS_OpportunityTeamController.saveOpportunityTeamMembers';
import deleteOpportunityTeamMember from '@salesforce/apex/KCS_OpportunityTeamController.deleteOpportunityTeamMember';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

export default class KcsUpdatePipelineTeam extends NavigationMixin(LightningElement) {
    @api recordId;
    @track teamMembers = [];
    @track showModal = false;
    @track modalHeader = '';
    @track modalBody = '';
    @track showConfirmModal = false;
    wiredTeamMembersResult;
    showSpinner = false;

    keyIndex = 0;
    @track itemList = [
        {
            id: 0
        }
    ];

    // Define columns with edit and delete actions
    columns = [
        { label: 'Team Member', fieldName: 'UserUrl', type: 'url', typeAttributes: { label: { fieldName: 'UserName' }, target: '_blank' } },
        { label: 'Member Role', fieldName: 'TeamMemberRole', type: 'text' },
        {
            label: 'Actions',
            type: 'action',
            fixedWidth: 100,
            typeAttributes: {
                rowActions: [
                    { label: 'Edit', name: 'edit' },
                    { label: 'Delete', name: 'delete' }
                ]
            }
        }
    ];

    @wire(fetchOpportunityTeamMembers, { opportunityId: '$recordId' })
    wiredTeamMembers(result) {
        this.wiredTeamMembersResult = result;
        if (result.data) {
            this.teamMembers = result.data.map(member => {
                return {
                    ...member,
                    UserUrl: '/' + member.UserId,
                    UserName: member.User.Name
                };
            });
        } else if (result.error) {
            this.showToast('Error', result.error.body.message, 'error');
        }
    }

    handleNewButtonClick() {
        this.itemList = [
            {
                id: 0
            }
        ];
        this.showModal = true;
    }

    closeModal() {
        this.showModal = false;
    }

    handleSuccess() {
        this.showToast('Success', 'Team Member added successfully!', 'success');
        this.showModal = false;
        return refreshApex(this.wiredTeamMembersResult);
    }

    handleRowAction(event) {
        const action = event.detail.action;
        const row = event.detail.row;

        switch (action.name) {
            case 'edit':
                this.navigateToRecordEditPage(row.Id);
                break;
            case 'delete':
                this.deleteTeamMember(row.Id);
                break;
            default:
                break;
        }
    }

    navigateToRecordEditPage(recordId) {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: recordId,
                actionName: 'edit'
            }
        });
    }

    deleteTeamMember(teamMemberIds) {
        if (teamMemberIds.length === 0) {
            this.showToast('Info', 'There are no team members to remove.', 'info');
            return;
        }

        deleteOpportunityTeamMember({ teamMemberIds: teamMemberIds })
            .then(() => {
                this.showToast('Success', 'Team Member deleted successfully!', 'success');
                return refreshApex(this.wiredTeamMembersResult);
            })
            .catch(error => {
                this.showToast('Error', error.body.message, 'error');
            });
    }

    showToast(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(evt);
    }

    confirmRemoveAllMembers() {
        if (this.teamMembers.length === 0) {
            this.showToast('Info', 'There are no team members to remove.', 'info');
            return;
        }

        this.modalHeader = 'Remove all team members?';
        this.modalBody = `You're about to remove all members from the pipeline team for "${this.recordId}". Are you sure you want to proceed?`;
        this.showConfirmModal = true;
    }

    handleConfirm() {
        this.showConfirmModal = false;
        const memberIds = this.teamMembers.map(member => member.Id);
        this.removeAllMembers(memberIds);
    }

    handleCancel() {
        this.showConfirmModal = false;
    }

    removeAllMembers(memberIds) {
        deleteOpportunityTeamMember({ teamMemberIds: memberIds })
            .then(() => {
                this.showToast('Success', 'All Team Members deleted successfully!', 'success');
                this.teamMembers = [];
                return refreshApex(this.wiredTeamMembersResult);
            })
            .catch(error => {
                this.showToast('Error', error.body.message, 'error');
            });
    }
    
    addRow() {
        ++this.keyIndex;
        var newItem = [{ id: this.keyIndex }];
        this.itemList = this.itemList.concat(newItem);
    }

    removeRow() {
        if (this.itemList.length > 1) {
            this.itemList.pop(); // Remove the last item from the itemList array
        } else {
            this.showToast('Info', 'Cannot remove more rows.', 'info');
        }
    }

    insertTeamMembers(teamMembers) {
        saveOpportunityTeamMembers({ opportunityId: this.recordId, teamMembers })
            .then(() => {
                this.showSpinner = false;
                this.showToast('Success', 'Pipeline Team Member record was updated successfully', 'success');
                this.showModal = false;
                return refreshApex(this.wiredTeamMembersResult);
            })
            .catch(error => {
                this.showSpinner = false;
                this.showToast('Error', error.body.pageErrors[0].message, 'error');
            });
    }

    Save() {
        this.showSpinner = true;
        let lstTeamMembers = [];
        const recordEditForms = this.template.querySelectorAll('lightning-record-edit-form');
        
        recordEditForms.forEach(element => {
            // Get the input fields within the record-edit-form
            const inputFields = element.querySelectorAll('lightning-input-field');
            let fieldValues = {};
    
            // Loop through each input field and add the field value to the fieldValues object
            inputFields.forEach(field => {
                fieldValues[field.fieldName] = field.value;
            });
    
            lstTeamMembers.push(fieldValues);
    
            // Log the field values to the console
            console.log('fieldValues:', fieldValues);
        });
    
        // Check if all fields are filled, then proceed with saving
        let isValid = true;
        lstTeamMembers.forEach(member => {
            // Check if any required field is empty
            if (!member.TeamMemberRole || !member.UserId) {
                isValid = false;
            }
        });
    
        if (isValid) {
            this.insertTeamMembers(lstTeamMembers);
        } else {
            // Show error toast message if validation fails
            this.showToast('Error creating record', 'Please enter all the required fields', 'error');
            this.showSpinner = false; // Hide spinner if validation fails
        }
    }
    
}