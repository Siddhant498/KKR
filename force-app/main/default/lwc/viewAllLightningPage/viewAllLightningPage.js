import { LightningElement, api, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import FORM_FACTOR from '@salesforce/client/formFactor';
import getPicklistValues from '@salesforce/apex/ActivityTimeLineController.getPicklistValues'

export default class ViewAllLightningPage extends NavigationMixin(LightningElement) {
    @api activityRecName;
    @api loadMoreCount;
    @api pastActivitiesCount;
    @api pastActivitiesOrder;
    @api upcomingActivitiesOrder;
    @api upcomingActivitiesCount;
    @api recordConfigurationPage;
    @api objectApiName;
    @api recordId;
    @api showHeader;
    @track isUpcoming;
    @track pastTabLinkClass;
    @track upTabLinkClass;
    @api isUpcomingViewAll;
    @api calledFromViewAll;
    @track isMobile;
    @track upTabLinkClassMob;
    @track pastTabLinkClassMob;
    @track filterApplied = false;
    @track containerClass;

    // Boolean for showing the dropdowns
    @track showDropdownGroups = false;
    @track showDropdownActivityType = false;
    @track showDropdownPwsSubtype =false;
    @track showDropdownDateRange = false;

    // Default vaulues of pucklists
    groupPickListOptions = [];
    activityTypePickListOptions = [];
    pwsSubtypePickListOptions = [];

    // Selected picklist values
    groupsOptions = [];
    activityTypeOptions = [];
    pwsSubtypeOptions = [];
    dateOption = 'All Time';

    // Values displayed
    groupsDefVal = '';
    activityTypeDefVal = '';
    pwsSubtypeDefVal = '';
    dateDefVal = 'All Time';
    startDate = '';
    endDate = '';
    followUpNotesDefVal = false;
    filterClicked = false;

    // Picklist Values to be Retrieved
    //picklistVal = ['Group_s__c', 'Type__c', 'PWM_Subtype__c'];
    picklistVal = ['Interaction_Type_CPG__c'];

    isPwsProfile = true;
    objJsonString = '';
    searchStr = '';
    desktopFilterApplied = false;
    @api totalNumberOfFilters = 0;
    loadActivities = false;

    upcomingTabHandler(event) {
        this.isUpcoming = true;
        this.pastTabLinkClass = 'tablinks';
        this.upTabLinkClass = 'tablinks active';
        this.upTabLinkClassMob = 'tablinks active mobWidth';
        this.pastTabLinkClassMob = 'tablinks mobWidth';
        if(this.desktopFilterApplied) {
            this.loadActivities = true;
            setTimeout(() => {  this.filterActivities(); }, 500);
        }
        this.desktopFilterApplied = false;
    }
    pastTabHandler(event) {
        this.isUpcoming = false;
        this.pastTabLinkClass = 'tablinks active';
        this.upTabLinkClass = 'tablinks';
        this.pastTabLinkClassMob = 'tablinks active mobWidth';
        this.upTabLinkClassMob = 'tablinks mobWidth';
        if(this.desktopFilterApplied) {
            this.loadActivities = true;
            setTimeout(() => {  this.filterActivities(); }, 500);
        }
        this.desktopFilterApplied = false;
    }
    connectedCallback() {
        this.callGetPicklistValues();
        this.calledFromViewAll = true;
        if(this.isUpcomingViewAll) {
            this.isUpcoming = true;
            this.pastTabLinkClass = 'tablinks';
            this.upTabLinkClass = 'tablinks active';
            this.upTabLinkClassMob = 'tablinks active mobWidth';
            this.pastTabLinkClassMob = 'tablinks mobWidth';
        } else {
            this.isUpcoming = false;
            this.pastTabLinkClass = 'tablinks active';
            this.upTabLinkClass = 'tablinks';
            this.pastTabLinkClassMob = 'tablinks active mobWidth';
            this.upTabLinkClassMob = 'tablinks mobWidth';
        }
        if(FORM_FACTOR == 'Small'){
            this.isMobile = true;
            this.containerClass = '';
        } else {
            this.isMobile = false;
            this.containerClass = 'scrollContainer';
        }
    }
    navigateToRecordPage(event) {
        try {
            this.relationshipRef =
            {
                type: 'standard__recordPage',
                attributes: {
                    recordId: this.recordId,
                    actionName: 'view'
                }
            };
        
            this[NavigationMixin.GenerateUrl](this.relationshipRef)
            .then((url) => {
                window.open(url);
            });
        
        }  catch(err) {
            
        }
        
    }

    newActivityMobile(event) {

    }

    addFilterMobile(event) {

        this.filterApplied = true;
    }
    
    
    handleSearch() {         
        this.searchStr = this.template.querySelector('[data-id="overview"]').value;
        this.template.querySelector("c-activity-timeline-activities").handleSearch(this.searchStr);
    }
    openDropdownGroups(event) {
        this.showDropdownPwsSubtype = false;
        this.showDropdownDateRange = false;
        this.showDropdownActivityType = false;
        if(!this.showDropdownGroups) {
            this.showDropdownGroups = true;
        } else {
            this.showDropdownGroups = false;
        }

    }
    openDropdownActivityType(event) {
        this.showDropdownPwsSubtype = false;
        this.showDropdownDateRange = false;
        this.showDropdownGroups = false;
        if(!this.showDropdownActivityType) {
            this.showDropdownActivityType = true;
        } else {
            this.showDropdownActivityType = false;
        }

    }
    openDropdownPwsSubtype(event) {
        this.showDropdownDateRange = false;
        this.showDropdownActivityType = false;
        this.showDropdownGroups = false;
        if(!this.showDropdownPwsSubtype) {
            this.showDropdownPwsSubtype = true;
        } else {
            this.showDropdownPwsSubtype = false;
        }

    }

    openDropdownDateRange() {
        this.showDropdownPwsSubtype = false;
        this.showDropdownActivityType = false;
        this.showDropdownGroups = false;
        if(!this.showDropdownDateRange) {
            this.showDropdownDateRange = true;
        } else {
            this.showDropdownDateRange = false;
        }
    }

    applyPwsSubtype(event) {
        this.pwsSubtypeDefVal = String(event.detail);
        this.pwsSubtypeOptions = event.detail;
        this.openDropdownPwsSubtype();
        this.filterActivities();
    }

    applyActivityType(event) {
        this.activityTypeDefVal = String(event.detail);
        this.activityTypeOptions = event.detail;
        this.openDropdownActivityType();
        this.filterActivities();
    }

    applyGroups(event) {
        this.groupsDefVal = String(event.detail);
        this.groupsOptions = event.detail;
        this.openDropdownGroups();
        this.filterActivities();
    }
    applyDates(event) {
        this.dateDefVal = String(event.detail);
        this.dateOption = event.detail;
        if(this.startDate!= null && this.endDate!= null && event.detail!='All Time') {
            this.dateDefVal = String(this.startDate) + ' to '+ String(this.endDate);
        }
        if(event.detail == 'All Time') {
            this.startDate = '';
            this.endDate = '';
        }
        this.openDropdownDateRange();
        this.filterActivities();
    }

    removeValue(event) {
        this.groupsDefVal = this.groupsDefVal;
    }

    applyStartDate(event) {
        this.startDate = event.detail;
    }

    applyEndDate(event) {
        this.endDate = event.detail;
    }

    dateKeyDown(event) {
        event.value = '';
    }

    resetFilters(event) {
        this.followUpNotesDefVal = false;
        this.filterClicked = true;
        this.totalNumberOfFilters = 0;
        this.showDropdownPwsSubtype = false;
        this.showDropdownActivityType = false;
        this.showDropdownGroups = false;
        this.showDropdownDateRange = false;
        this.groupsOptions = [];
        this.activityTypeOptions = [];
        this.pwsSubtypeOptions = [];
        this.groupsDefVal = '';
        this.activityTypeDefVal = '';
        this.pwsSubtypeDefVal = '';
        this.template.querySelectorAll('lightning-input').forEach(element => {
            if(element.type === 'checkbox' || element.type === 'checkbox-button'){
              element.checked = false;
            }else{
                if(element.name == 'dateValue') {
                    element.value = 'All Time';
                } else {
                    element.value = null;
                }
            }
          });
        this.dateOption = 'All Time';
        this.dateDefVal = 'All Time';
        this.template.querySelector("c-activity-timeline-activities").resetFilters();
    }

    callGetPicklistValues() {
        if(this.fieldName!= '') {
            getPicklistValues({
                fldNames:this.picklistVal
            })
            .then(data => {
                this.isPwsProfile = data.isPwsProfile;
                (data.picklistVar).forEach(element => {
                    console.log(element);
                    if(element.picklistName == 'Group_s__c') {
                        element.picklistValues.forEach(rec=>{
                            this.groupPickListOptions.push({
                                label: rec, value: rec
                            })
                        })
                    } else if(element.picklistName == 'Interaction_Type_CPG__c') {
                        element.picklistValues.forEach(rec=>{
                            this.activityTypePickListOptions.push({
                                label: rec, value: rec
                            })
                        })
                    } else if(element.picklistName == 'PWM_Subtype__c') {
                        element.picklistValues.forEach(rec=>{
                            this.pwsSubtypePickListOptions.push({
                                label: rec, value: rec
                            })
                        })
                    }
                });
            })
            .catch(error => {})
        }
    }

    onClickFollowUpNotes() {
        this.showDropdownPwsSubtype = false;
        this.showDropdownActivityType = false;
        this.showDropdownGroups = false;
        this.showDropdownDateRange = false;
        if(this.followUpNotesDefVal) {
            this.followUpNotesDefVal = false;
        } else {
            this.followUpNotesDefVal = true;
        }
        this.filterActivities();
    }

    filterActivities() {
        this.totalNumberOfFilters = 0;
        var obj = new Object();
        if(this.startDate == 'Today') {
            obj.startDate = '';
        } else {
            obj.startDate = this.startDate;
        }
        if(this.endDate == 'Today') {
            obj.endDate = '';
        } else {
            obj.endDate = this.endDate;
        }
        if(this.groupsDefVal != '') {
            this.totalNumberOfFilters++
        }
        if(this.activityTypeDefVal != '') {
            this.totalNumberOfFilters++
        }
        if(this.pwsSubtypeDefVal != '') {
            this.totalNumberOfFilters++
        }
        if(this.followUpNotesDefVal == true) {
            this.totalNumberOfFilters++
        }
        if(this.startDate != '' || this.endDate != '') {
            this.totalNumberOfFilters++
        }
        obj.groups = this.groupsDefVal;
        obj.activityType = this.activityTypeDefVal;
        obj.pwsSubType = this.pwsSubtypeDefVal;
        obj.followUpNotes = this.followUpNotesDefVal;
        this.objJsonString= JSON.stringify(obj);
        this.desktopFilterApplied = true;
        this.template.querySelector("c-activity-timeline-activities").filterActivities(this.objJsonString, this.totalNumberOfFilters);
    }

    preventKeyBoardManuever(event) {
        event.preventDefault();
    }

}