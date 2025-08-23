import { LightningElement, api, wire, track } from 'lwc';
import { FlowAttributeChangeEvent } from 'lightning/flowSupport';
import getAccountTeamMembers from '@salesforce/apex/KcsPipelineTeamLwcCtrl.getAccountTeamMembers';
//import searchUsers from '@salesforce/apex/KcsPipelineTeamLwcCtrl.searchUsers';
import getUserNameById from '@salesforce/apex/KcsPipelineTeamLwcCtrl.getUserNameById';
import getTeamRolePicklistValues from '@salesforce/apex/KcsPipelineTeamLwcCtrl.getTeamRolePicklistValues';
//import saveOpportunityTeamMembers from '@salesforce/apex/KcsPipelineTeamLwcCtrl.saveOpportunityTeamMembers';

export default class OpportunityTeamMembers extends LightningElement {
    @api accountId;
    @api opportunityId;
    @track accountTeamMembers = [];
    @track selectedTeamMembers = new Map();
    @api selectedTeamMembersList = [];
    @track teamRoles = [];
    @track searchResults = []; // To store search results
    searchKey = '';
    selectedUserId = '';
    selectedUserName = '';
    @api teamRole = 'Generalist RM'; // Set a default team role
    @api isValid = false;
    @api isUserSelectedValid = false;
    @api isRoleValid = false;
    @api selectedTeamMembersJSON = '';

    @wire(getAccountTeamMembers, { accountId: '$accountId' })
    wiredTeamMembers({ error, data }) {
        if (data) {
            this.accountTeamMembers = data.map(member => ({
                ...member,
                selected: false,
                teamRole: member.TeamMemberRole || 'Generalist RM', // Default role if not set
                UserId: member.UserId
            }));
        } else if (error) {
            console.error('Error fetching team members:', error);
        }
    }

    @wire(getTeamRolePicklistValues)
    wiredTeamRoles({ error, data }) {
        if (data) {
            this.teamRoles = data.map(role => ({ label: role, value: role }));
        } else if (error) {
            console.error('Error fetching team roles:', error);
        }
    }

    handleRoleChange(event) {
        this.teamRole = event.target.value;
        console.log('role change');
    }

    addRow() {
        // Gather values from all record-edit-forms
        console.log('Add Rowww');
        const recordEditForms = this.template.querySelectorAll('lightning-record-edit-form');
        let lstTeamMembers = [];

        recordEditForms.forEach(element => {
            // Get the input fields within each record-edit-form
            const inputFields = element.querySelectorAll('lightning-input-field');
            let fieldValues = {};

            // Loop through each input field and collect the field values
            inputFields.forEach(field => {
                fieldValues[field.fieldName] = field.value;
            });

            // Push the collected field values into the list of team members
            lstTeamMembers.push(fieldValues);
        });

        // Ensure UserId and TeamMemberRole fields have values
        const lastTeamMember = lstTeamMembers[lstTeamMembers.length - 1];
        if (lastTeamMember.UserId && lastTeamMember.TeamMemberRole) {
            const existingUser = this.accountTeamMembers.find(member => member.UserId === lastTeamMember.UserId);
            console.log('lastTeamMemberrrr ', lastTeamMember);
            if (!existingUser) {
                // Add the new user and role to the accountTeamMembers array
                getUserNameById({ userId: lastTeamMember.UserId })
                .then(userName => {
                    // Add the new user and role to the accountTeamMembers array
                    this.accountTeamMembers = [
                        ...this.accountTeamMembers,
                        {
                            UserId: lastTeamMember.UserId,
                            User: { Name: userName },
                            teamRole: lastTeamMember.TeamMemberRole,
                            selected: true
                        }
                    ];
                    // Call updateValidation after updating accountTeamMembers
                    this.updateValidation();
                })
                .catch(error => {
                    console.error('Error fetching user name:', error);
                });
            } else {
                console.warn('User already exists in the team.');
            }

            // Reset fields in the record-edit-form after adding the row
           // recordEditForms.forEach(form => form.reset());
            this.updateValidation();
        } else {
            console.error('UserId or TeamMemberRole is missing.');
        }

        //  this.updateValidation();
       
    }

    updateValidation() {
        this.isUserSelectedValid = this.accountTeamMembers.some(member => member.selected);
        this.isRoleValid = true;
        this.updateSelectedTeamMembersJSON();
        /*this.selectedTeamMembersList = this.accountTeamMembers
            .filter(member => member.selected)
            .map(member => ({ UserId: member.UserId, TeamMemberRole: member.teamRole }));
        console.log('Selected list: ',this.selectedTeamMembersList.length);*/
        this.isValid = this.isUserSelectedValid && this.isRoleValid;
        console.log('isvalid ',this.isValid);
        console.log('is userselected ',this.isUserSelectedValid);
        
        ["isValid", "isUserSelectedValid", "isRoleValid"].forEach(attr => 
            this.dispatchEvent(new FlowAttributeChangeEvent(attr, this[attr]))
        );
    }

    updateSelectedTeamMembersJSON() {
        const selectedMembers = this.accountTeamMembers
            .filter(member => member.selected)
            .map(member => ({
                UserId: member.UserId,
                TeamMemberRole: member.teamRole
            }));
        this.selectedTeamMembersJSON = JSON.stringify(selectedMembers);
        console.log('json', this.selectedTeamMembersJSON);
        this.dispatchEvent(new FlowAttributeChangeEvent("selectedTeamMembersJSON", this.selectedTeamMembersJSON));
    }


    handleSelection(event) {
        const memberId = event.target.dataset.id;
        const isSelected = event.target.checked;
        const member = this.accountTeamMembers.find(member => member.UserId === memberId);
        if (member) {
            member.selected = isSelected;
        }
        this.updateValidation();
    }

    // Save selected team members
  /*  saveTeamMembers() {
        if (!this.isValid) {
            return;
        }
        /*const userRolesMap = new Map();
        this.selectedTeamMembers.forEach(member => {
            userRolesMap.set(member.UserId, member.teamRole); // Use UserId in the map
        });*/

          // Gather all selected team members into the Map
   /* this.selectedTeamMembers.clear();
    this.accountTeamMembers.forEach(member => {
        if (member.selected) {
            this.selectedTeamMembers.set(member.UserId, member.teamRole); // Use UserId in the map
        }
    });

    // Check if there are selected team members to save
    if (this.selectedTeamMembers.size === 0) {
        console.warn('No team members selected for saving.');
        return; // No selected members to save
    }
        saveOpportunityTeamMembers({ opportunityId: this.opportunityId, userRolesMap: Object.fromEntries(this.selectedTeamMembers) })
            .then(() => {
                console.log('Team members saved successfully.');
            })
            .catch(error => {
                console.error('Error saving team members:', error);
            });
    }*/

    // Lifecycle hook to handle saving after flow finish
    disconnectedCallback() {
        this.updateValidation();
    }

}