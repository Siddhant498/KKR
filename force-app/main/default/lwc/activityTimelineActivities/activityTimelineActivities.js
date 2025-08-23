import { LightningElement, api, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { deleteRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import getActivities from '@salesforce/apex/ActivityTimeLineController.getActivities'
import FORM_FACTOR from '@salesforce/client/formFactor';
import {CurrentPageReference} from 'lightning/navigation';
import {
    subscribe,
    unsubscribe,
    APPLICATION_SCOPE,
    MessageContext
} from 'lightning/messageService';
import eventPayload from '@salesforce/messageChannel/ActivityTimelineMessageChannel__c';
import firstLoadRecordCount from '@salesforce/label/c.FirstLoadRecordCount';
import viewAllCustomLbl from '@salesforce/label/c.ViewAllCustomLbl';

export default class ActivityTimelineActivities extends NavigationMixin(LightningElement) {
    @track isMobile;
    @api upcoming;
    @track error;
    @api time;
    @api objectname;
    @api recordId;
    @track redirectRecord;
    @api upcomingpastLimit;
    @api fieldSet;
    @api order;
    @api loadMoreCount;
    @api showMore;
    @api activitiesShown;
    @api totalActivities;
    @api totalActivitiesNumberShown;
    @api activitiesToBeShown;
    activitiesExist = true;
    @api activities;
    @track urlViewAll;
    @api loadMoreLabel;
    @api isLoadMoreDisabled = false;
    @api isLoadMoreDisabledViewAll = false;
    @track loadMoreClicked = 0;
    @track servhit = 0;
    @wire (CurrentPageReference) pageRef;
    @api isLoading = false;
    subscription = null;
    @wire(MessageContext)
    messageContext;
    @track isDeleted = false;
    firstLoadRecordCountLocalVar = 100;
    @track activityNameCssClass;
    @track fieldLabelCssClass;
    @track fieldDataCssClass;
    @api upcomingLimitViewAll;
    @api pastLimitViewAll;
    @api upcomingOrderViewAll;
    @api pastOrderViewAll;
    @api showHeader;
    @track moreFieldCssClass;
    @track arrowDirection;
    @api recordName;
    @api calledFromViewAll = false; // Variable used to tell Apex Controller if it is called from View All Click
    isLoadingViewAll = false; // Used for View All Spinner
    @api noAdditionalActivitiesViewAll = false; //Used for telling if in case any more activities are there
    @api offsetValueViewAll;
    @api totalNumberOfActivities = 0;
    @api activitiesLengthViewAll=0;
    @api activitiesSecondBatch = [];
    @api loadMorePageCalled=0;
    @api pageNumber = 1; // Page Numbers of ATL Vew All
    @api highestPageVisited = 1;
    @api disablePrevPage = false; // Used for enabling and disabling the Next And Prev Button
    @api ATLViewAllLoadRecords = 50;
    @api variant="brand";
    @api spinnerDivClass="slds-is-relative";
    @api filterJsonVal = '';
    @api filterBool = false;
    totalNumberOfFiltersApplied=0;
    @api callhandlerefreshfromparent = false;
    resetFiltersMethodCalled = false;
    firstPageOfViewAll = false;
    numberToBeDeducted = 0;
    poppingNumber = 0;

    navigateToRecordPage(event) {
        console.log('navigateToRecordPage');
        var action = event.currentTarget.dataset.action.toLowerCase();
        this.relationshipRef =
            {
                type: 'standard__recordPage',
                attributes: {
                    recordId: event.currentTarget.dataset.recordId,
                    actionName: action
                }
            };
        this[NavigationMixin.Navigate](this.relationshipRef);
        /*
        this[NavigationMixin.GenerateUrl](this.relationshipRef)
            .then((url) => {
                window.open(url);
            });
        */
    }

    handleRefresh(){
        console.log('handleRefresh');
        this.isLoading = true;
        getActivities({
            recordId: this.recordId,
            upcomingLimit: this.upcomingpastLimit,
            fieldSet: this.fieldSet,
            order: this.order,
            isUpcoming: this.upcoming,
            offsetVal : 0,
            isMobile : this.isMobile,
            calledFromViewAll: this.calledFromViewAll,
            filterVal:this.filterBool,
            filterString:this.filterJsonVal
        })
            .then(data => {
                console.log('activitiesToBeShown ' + this.activitiesToBeShown);
                if(this.upcoming ) {
                    this.offsetValueViewAll = data.upcomingActivitesNumber;
                } else {
                    this.offsetValueViewAll = data.pastActivitesNumber;
                }
                this.recordName = data.recordName;
                this.activitiesToBeShown = data.lstOfActivitiesWrapper;
                if(this.activitiesToBeShown.length == 52) {
                    this.poppingNumber = 2;
                }
                if(this.activitiesToBeShown.length == 51) {
                    this.poppingNumber = 1;
                }

                if(this.calledFromViewAll) {
                    this.activities = this.activitiesToBeShown.slice(0,this.ATLViewAllLoadRecords);
                    this.activitiesSecondBatch = [];//this.activitiesToBeShown.slice(this.ATLViewAllLoadRecords,(this.ATLViewAllLoadRecords)*2);
                    this.activitiesLengthViewAll = this.activities.length;
                } else {
                    this.activities = (this.activitiesToBeShown).slice(0,this.upcomingpastLimit);
                }
                this.totalActivities = data.activitiesNumber;
                if(this.totalActivities > this.firstLoadRecordCountLocalVar) {
                    this.totalActivitiesNumberShown = String(this.firstLoadRecordCountLocalVar)+'+';
                    if(this.calledFromViewAll) {
                        if(this.totalActivities > this.ATLViewAllLoadRecords) {
                            this.totalActivitiesNumberShown = "1 - "+ String(this.ATLViewAllLoadRecords);
                        } else {
                            this.totalActivitiesNumberShown = this.totalActivities;
                        }
                        this.noAdditionalActivitiesViewAll = false;
                    }
                } else {
                    this.totalActivitiesNumberShown = this.totalActivities.toString();
                    this.noAdditionalActivitiesViewAll = true;
                }
                this.activitiesShown = this.activities.length;
                var diff = parseInt(this.totalActivities) - parseInt(this.activitiesShown);
                this.showMore = diff > this.loadMoreCount ? this.loadMoreCount : diff ;
                this.activitiesExist = this.totalActivities > 0 ? "true" : "";
                this.time = Boolean(this.upcoming) ? "upcoming" : "past";
                this.redirectRecord = data.lstOfActivitiesWrapper.redirectId;
                this.loadMoreLabel = "Load " + this.showMore + " More";
                this.urlViewAll = data.viewAllUrl;
                this.isLoading = false;
                this.showButtons = true;
                setTimeout(() => {  this.showInformation(); }, 500);
                if(this.isDeleted) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Success',
                            message: 'Record deleted',
                            variant: 'success'
                        })
                    );
                }
            })
            .catch(error => {
            })
    }

    deleteRecord(event){
        this.isLoading = true;
        var recordToDelete = event.currentTarget.dataset.recordId;
        deleteRecord(recordToDelete)
            .then(() => {
                this.isDeleted = true
                refreshApex(this.handleRefresh());

            })
            .catch(error => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error deleting record',
                        message: error.body.message,
                        variant: 'error'
                    })
                );
                this.isLoading = false;
            });
    }

    loadMorePagePreviousMainMethod() {
        //this.activitiesToBeShown = (this.activitiesToBeShown).slice(0,this.activitiesToBeShown.length-this.numberToBeDeducted);
        console.log('loadMorePagePreviousMainMethod');
        this.numberToBeDeducted = 51;
        this.pageNumber--;
        this.highestPageVisited--;
        this.loadMorePageCalled--;
        if(this.pageNumber == 1) {
            this.disablePrevPage = true;
            this.firstPageOfViewAll = false;
        }
        this.activities = this.activitiesToBeShown.slice((this.pageNumber - 1) * this.ATLViewAllLoadRecords, (this.pageNumber) * this.ATLViewAllLoadRecords);
        this.totalActivitiesNumberShown = ((this.pageNumber-1) * this.ATLViewAllLoadRecords+1) + ' - '+(this.pageNumber) * this.ATLViewAllLoadRecords;
        this.noAdditionalActivitiesViewAll = false;
        const eventNextPageLoaded = new ShowToastEvent({
            title: 'Previous Page Loaded',
            duration:'1000',
            variant: 'success',
            mode: 'pester'
        });
        this.dispatchEvent(eventNextPageLoaded);
        window.scrollTo({
            top: 0,
            behavior: 'smooth',
        });
        this.isLoadingViewAll = false;
        this.showButtons = true;
    }

    loadMorePageAfterBack() {
        console.log('loadMorePageAfterBack');
        this.isLoadingViewAll = true;
        this.activities = this.activitiesToBeShown.slice((this.pageNumber - 1) * this.ATLViewAllLoadRecords, (this.pageNumber) * this.ATLViewAllLoadRecords);
        this.totalActivitiesNumberShown = ((this.pageNumber - 1) * this.ATLViewAllLoadRecords +1) + ' - '+ (this.pageNumber) * this.ATLViewAllLoadRecords;
        window.scrollTo({
            top: 0,
            behavior: 'smooth',
        });
        const eventNextPageLoaded = new ShowToastEvent({
            title: 'Next Page Loaded',
            duration:'1000',
            variant: 'success',
            mode: 'pester'
        });
        this.dispatchEvent(eventNextPageLoaded);
        this.isLoadingViewAll = false;
        this.showButtons = true;
    }

    loadMorePagePrevious() {
        console.log('loadMorePagePrevious');
        setTimeout(() => {  this.loadMorePagePreviousMainMethod(); }, 500);
        this.activities = [];
        this.isLoadingViewAll = true;
        this.noAdditionalActivitiesViewAll = false;
        this.showButtons = false;
    }

    loadMorePage() {
        console.log('loadMorePage');
        this.activities = [];
        this.pageNumber++;
        this.firstPageOfViewAll = true;
        this.disablePrevPage = false;
        this.showButtons = false;
        if (this.highestPageVisited < (this.pageNumber)) {
            this.activities = [];
            this.loadMorePageCalled++;
            this.highestPageVisited = this.pageNumber;
            if (this.activitiesSecondBatch.length != 0) {
                this.activities = this.activitiesSecondBatch;
                this.activitiesSecondBatch = [];
                this.loadMorePageCalled++;
                this.totalActivitiesNumberShown = ((this.loadMorePageCalled-1) * 100) + ' - ' + (this.loadMorePageCalled * 100);
                window.scrollTo({
                    top: 0,
                    behavior: 'smooth',
                });
                const eventNextPageLoaded = new ShowToastEvent({
                    title: 'Next Page Loaded',
                    duration:'1000',
                    variant: 'success',
                    mode: 'pester'
                });
                this.dispatchEvent(eventNextPageLoaded);
            } else {
                this.isLoadingViewAll = true;
                this.loadMore();
            }
        } else {
            this.isLoadingViewAll = true;
            setTimeout(() => {  this.loadMorePageAfterBack(); }, 500);
        }

    }

    loadMore() {
        console.log('loadMore');
        if (this.calledFromViewAll) {
            this.isLoadMoreDisabledViewAll = true;
            this.isLoadingViewAll = true;
        } else {
            //button = this.template.querySelector(".loadMoreButton");
            //button.disabled = true;
            this.isLoadMoreDisabled = true;
        }
        this.loadMoreClicked+=1;
        if(!this.calledFromViewAll && ((this.upcomingpastLimit)+((this.loadMoreCount)*(this.loadMoreClicked)) <= (this.servhit+1)*this.firstLoadRecordCountLocalVar)) {
            this.activities = (this.activitiesToBeShown).slice(0,(this.upcomingpastLimit)+((this.loadMoreCount)*(this.loadMoreClicked)));
            this.activitiesShown = this.activities.length;
            var diff = parseInt(this.totalActivities) - parseInt(this.activitiesShown);
            this.showMore = diff > this.loadMoreCount ? this.loadMoreCount : diff ;
            this.activitiesExist = this.totalActivities > 0 ? "true" : "";
            this.loadMoreLabel = "Load " + this.showMore + " More";
            //button.disabled = false;
            this.isLoadMoreDisabled = false;
            this.isLoading = false;
        } else {
            this.servhit++;
            var offsetValue = (this.servhit * (this.firstLoadRecordCountLocalVar + parseInt(this.upcomingpastLimit)));
            if(this.calledFromViewAll) {
                offsetValue = (this.loadMorePageCalled)*50;
            }
            getActivities({
                recordId: this.recordId,
                upcomingLimit: this.upcomingpastLimit,
                fieldSet: this.fieldSet,
                order: this.order,
                isUpcoming: this.upcoming,
                offsetVal: offsetValue,
                isMobile : this.isMobile,
                calledFromViewAll: this.calledFromViewAll,
                filterVal:this.filterBool,
                filterString:this.filterJsonVal
            })
                .then(data => {
                    var i;
                    for (i = 0; i < this.poppingNumber; i++) {
                        this.activitiesToBeShown.pop();
                    }
                    this.numberToBeDeducted = data.lstOfActivitiesWrapper.length;
                    this.poppingNumber = this.numberToBeDeducted - 50;
                    this.activitiesToBeShown = [].concat(this.activitiesToBeShown, data.lstOfActivitiesWrapper);
                    if(this.calledFromViewAll) {
                        this.activities = data.lstOfActivitiesWrapper.slice(0,this.ATLViewAllLoadRecords);
                        this.activitiesSecondBatch = [];//data.lstOfActivitiesWrapper.slice(this.ATLViewAllLoadRecords,(this.ATLViewAllLoadRecords)*2);
                        this.activitiesLengthViewAll = this.activities.length;
                        //window.scrollTo(0, 0);
                        window.scrollTo({
                            top: 0,
                            behavior: 'smooth',
                        });
                        const eventNextPageLoaded = new ShowToastEvent({
                            title: 'Next Page Loaded',
                            duration:'1000',
                            variant: 'success',
                            mode: 'pester'
                        });
                        this.dispatchEvent(eventNextPageLoaded);
                    } else {
                        this.activities = (this.activitiesToBeShown).slice(0,((this.upcomingpastLimit)+(this.loadMoreCount)*(this.loadMoreClicked)));
                    }
                    this.totalActivities = (this.activitiesToBeShown).length;
                    if(this.activitiesToBeShown.length > (this.servhit+1)*this.firstLoadRecordCountLocalVar) {
                        this.totalActivitiesNumberShown = String((this.servhit+1)*this.firstLoadRecordCountLocalVar)+ '+';
                    } else {
                        this.totalActivitiesNumberShown = (this.activitiesToBeShown.length).toString();
                        this.noAdditionalActivitiesViewAll = true;
                    }
                    if(this.calledFromViewAll) {
                        if(this.activitiesToBeShown.length >= (offsetValue+this.ATLViewAllLoadRecords)) {
                            this.totalActivitiesNumberShown = String((offsetValue + 1)) + ' - ' + String((offsetValue + this.ATLViewAllLoadRecords));
                            this.noAdditionalActivitiesViewAll = false;
                        } else {
                            this.totalActivitiesNumberShown = ((this.activitiesToBeShown.length));
                            this.noAdditionalActivitiesViewAll = true;
                        }
                        this.showButtons = true;
                    }
                    this.activitiesShown = this.activities.length;
                    var diff = parseInt(this.totalActivities) - parseInt(this.activitiesShown);
                    this.showMore = diff > this.loadMoreCount ? this.loadMoreCount : diff ;
                    this.activitiesExist = this.totalActivities > 0 ? "true" : "";
                    this.time = Boolean(this.upcoming) ? "upcoming" : "past";
                    this.redirectRecord = data.lstOfActivitiesWrapper.redirectId;
                    this.loadMoreLabel = "Load " + this.showMore + " More";
                    this.urlViewAll = data.viewAllUrl;
                    //button.disabled = false;
                    this.isLoadMoreDisabled = false;
                    this.isLoadMoreDisabledViewAll = false;
                    this.isLoading = false;
                    this.isLoadingViewAll = false;
                    setTimeout(() => {  this.showInformation(); }, 500);
                })
                .catch(error => {
                })
        }

    }

    loadMoreDiv(event){
        console.log('loadMoreDiv');
        var state;
        if(this.isMobile) {
            state = event.currentTarget.classList.toggle("mobileFieldData");
        } else {
            state = event.currentTarget.classList.toggle("fieldData");
        }

        event.currentTarget.nextSibling.style.display = state ? "block" : "none";
    }

    loadMoreField(event){
        console.log('loadMoreField');
        var state;
        if(this.isMobile) {
            state = event.currentTarget.parentNode.previousSibling.classList.toggle("mobileFieldData");
        } else {
            state = event.currentTarget.parentNode.previousSibling.classList.toggle("fieldData");
        }

        if(!state){
            event.currentTarget.parentNode.style.display = "none";
        }
    }

    renderedCallback(){
        console.log('renderedCallback');
        //Removes the "...more" span of non-overflowing fields
        var selectedDiv;
        if(this.isMobile) {
            selectedDiv = this.template.querySelectorAll(".mobileFieldData");
        } else {
            selectedDiv = this.template.querySelectorAll(".fieldData");
        }

        for(var i = 0; i < selectedDiv.length; i++){
            var totalHeight = selectedDiv[i].scrollHeight;
            var divHeight = selectedDiv[i].offsetHeight;
            if(totalHeight <= divHeight){
                if(selectedDiv[i].nextSibling.firstChild != null){
                    selectedDiv[i].nextSibling.firstChild.style.display = "none";
                }
            }
        }
    }

    navigateToWebPage(event) {
        console.log('navigateToWebPage');
        var boolGoAhead = true;
        if(viewAllCustomLbl == 'False') {
            boolGoAhead = false;
        }
        if(!boolGoAhead) {

            this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: event.currentTarget.dataset.viewAllUrl
                    }
                },
            );
        } else {
            this[NavigationMixin.Navigate]({
                type: "standard__component",
                attributes: {
                    componentName: "c__ViewAllLinkLWCWrapper"
                },
                state: {
                    c__loadMoreCount:this.loadMoreCount,
                    c__upcomingActivitiesCount:this.upcomingLimitViewAll,
                    c__pastActivitiesOrder:this.pastOrderViewAll,
                    c__upcomingActivitiesOrder:this.upcomingOrderViewAll,
                    c__pastActivitiesCount:this.pastLimitViewAll,
                    c__recordConfigurationPage:this.fieldSet,
                    c__objectApiName:this.objectname,
                    c__recordId:this.recordId,
                    c__isUpcoming:this.upcoming,
                    c__recordName:this.recordName
                }
            });
        }
    }

    subscribeToMessageChannel() {
        if (!this.subscription) {
            this.subscription = subscribe(
                this.messageContext,
                eventPayload,
                (message) => this.handleMessage(message),
                { scope: APPLICATION_SCOPE }
            );
        }
    }

    unsubscribeToMessageChannel() {
        unsubscribe(this.subscription);
        this.subscription = null;
    }

    handleMessage(message) {
        refreshApex(this.handleRefresh());
    }

    disconnectedCallback() {
        this.unsubscribeToMessageChannel();
    }

    connectedCallback() {
        this.firstPageOfViewAll = false;
        this.disablePrevPage = true;
        this.subscribeToMessageChannel();
        if(!isNaN((Number(firstLoadRecordCount)))) {
            this.firstLoadRecordCountLocalVar = (Number(firstLoadRecordCount));
        }
        if(this.showHeader == undefined) {
            this.showHeader = true;
        }

        if(FORM_FACTOR == 'Small'){
            this.isMobile = true;
            this.activityNameCssClass = 'mobileViewActName slds-truncate';
            this.fieldLabelCssClass = 'mobileViewFieldLabel';
            this.fieldDataCssClass = 'mobileview mobileFieldData ';
            this.moreFieldCssClass = 'moreFieldMobileView';
        } else {
            this.activityNameCssClass = 'slds-truncate';
            this.fieldLabelCssClass = 'fieldLabel';
            this.fieldDataCssClass = 'fieldData';
            this.moreFieldCssClass = 'moreField';
            this.isMobile = false;
        }
        if(this.upcoming == 'false') {
            this.upcoming = false;
        }
        if(this.order == 'ASC') {
            this.arrowDirection = true;
        } else {
            this.arrowDirection = false;
        }
        this.time = Boolean(this.upcoming) ? "upcoming" : "past";
        if(!this.callhandlerefreshfromparent) {
            refreshApex(this.handleRefresh());
        }

    }

    @api
    filterActivities(objJsonString, totalNumberOfFilters) {
        this.disablePrevPage = true;
        this.resetFiltersMethodCalled = true;
        this.showButtons = false;
        this.activities = [];
        if(objJsonString !='') {
            this.filterJsonVal = objJsonString;
        }
        this.filterBool = true;
        this.loadMorePageCalled = 0;
        this.pageNumber = 1;
        this.highestPageVisited = 1;
        this.totalNumberOfFiltersApplied = totalNumberOfFilters;
        this.firstPageOfViewAll = false;
        this.handleRefresh();
    }

    @api
    resetFilters() {
        this.disablePrevPage = true;
        this.showButtons = false;
        this.calledFromViewAll = true;
        this.noAdditionalActivitiesViewAll = false;
        this.activities = [];
        this.filterBool = false;
        this.filterJsonVal = '';
        this.totalNumberOfFiltersApplied = 0;
        this.loadMorePageCalled = 0;
        this.pageNumber = 1;
        this.highestPageVisited = 1;
        this.resetFiltersMethodCalled = true;
        this.firstPageOfViewAll = false;
        this.handleRefresh();
    }


    showInformation(event) {
        var tempArr = [];
        this.activities.forEach(element => {
            element.showInformation = true;
            if(element.notes) {
                let artificialHTML = document.createElement("div");
                artificialHTML.innerHTML = element.notes;
                let text = artificialHTML.textContent || artificialHTML.innerText || "";
                element.notes = text;
                if(!(element.description == null || element.description == undefined) && element.notes == null) {
                    element.meetingNotes = false;
                } else if ((element.description == null || element.description == undefined) && element.notes !== null) {
                    element.meetingNotes = true;
                } else if(!(element.description == null || element.description == undefined) && element.notes !== null) {
                    element.meetingNotes = true;
                }
            }
            tempArr.push(element);
        });
        this.activities = tempArr;
    }

    @api
    handleSearch(searchStr) {
        var tempArr = [];
        this.activities.forEach(element => {
            var eleStr = JSON.stringify(element);
            if(eleStr.includes(searchStr)) {
                eleStr.replace(searchStr,'<span style="background-color:yellow" >'+searchStr+'</span>');
                tempArr.push(JSON.parse(eleStr));
            }
        });
        this.activities = tempArr;
    }

    changeOrder() {
        this.disablePrevPage = true;
        this.pageNumber = 1;
        this.highestPageVisited = 1;
        this.showButtons = false;
        this.calledFromViewAll = true;
        this.noAdditionalActivitiesViewAll = false;
        this.activities = [];
        this.servhit = 0;
        this.activitiesToBeShown = [];
        this.loadMorePageCalled = 0;
        if(!this.arrowDirection) {
            this.arrowDirection = true;
            this.order = 'ASC';
            this.handleRefresh();
        } else {
            this.arrowDirection = false;
            this.order = 'DESC';
            this.handleRefresh();
        }
    }
}