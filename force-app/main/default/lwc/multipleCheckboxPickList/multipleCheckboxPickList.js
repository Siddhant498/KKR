import { LightningElement, track, api } from 'lwc';


export default class MultipleCheckboxPickList extends LightningElement {
    @track isDisplayMessage = false; //In case no records are found during record search, No Records Found Error will be shown using this flag
    isDialogDisplay = true; //Based on this flag search results will be displayed
    @track searchResults = ['Test 1', 'Test 2', 'Test 3'];
    @track checkedResults = [];
    @api value = [];
    @api showdatebox = false;
    showCustomDate = false;
    @api startDate= '';
    @api endDate='';
    @track showWideDateBox = false;
    showcheckBox = false;
    @api fieldName = '';
    @api options=[];
    customDate = false;
    @api isUpcomingActivities = false;
    endClassStyle = "";
    dateChanged = false;
    varToday = 'Today';

    handleOnMouseDown(event){
        event.preventDefault();
    }

    get dateRangeOptions() {
        return [
            {
                label: 'All Time', value: 'All Time'
            },
            {
                label: 'Custom', value: 'Custom'
            },
            
        ]
    }

    handleChange(e) {
        this.value = e.detail.value;
    }

    closeCheckboxContainer() {
        this.dispatchEvent(new CustomEvent('closecheckbox'));
    }

    applyFilters() {
        var dateToday = new Date();
        const timeElapsed = Date.now();
        const today = new Date(timeElapsed);
        if(this.customDate && (((String(this.startDate) == '') || (this.startDate == null))&& ((String(this.endDate) == '') || (this.endDate == null)))) {
            alert('Please select start and end date');
        } else {
            if((String(this.startDate) != '' && String(this.endDate) != '') && (this.startDate > this.endDate) && this.customDate) {
                alert('Please select end date after start date');
                this.endClassStyle = "endDateClassCss";
            } else {    
                if(this.startDate == '' || this.startDate == null) {
                    this.startDate = this.format(new Date('Fri Jan 1,1960'), 'yyyy-MM-dd'); //this.stringToDate('1921/01/01','yyyy/mm/dd', '-');
                    this.dispatchEvent(new CustomEvent('startdate',{detail: this.startDate}));
                } else {
                    this.dispatchEvent(new CustomEvent('startdate',{detail:this.startDate}));
                }                
                if(this.endDate == '' || this.endDate == null) {
                    this.endDate = this.format(new Date('Thu Dec 31,2099'), 'yyyy-MM-dd');
                   this.dispatchEvent(new CustomEvent('enddate',{detail:this.endDate}));
                } else {
                    this.dispatchEvent(new CustomEvent('enddate',{detail:this.endDate}));
                }                
                this.dispatchEvent(new CustomEvent('applyfilter', {detail:this.value}));
            }            
        }                 
    }
    
    handleDateChange(e) {
        this.dateChanged = true;
        if(e.detail.value == 'Custom') {
            this.customDate = true;
            this.showWideDateBox = true;
            //this.showdatebox = false;
            this.value = e.detail.value;
            this.showCustomDate = true;
        } else {
            this.customDate = false;
            this.showWideDateBox = false;
            //this.showdatebox = true;
            this.value = e.detail.value;
            this.showCustomDate = false;
        }
        
    }

    getStartDate(event) {
        this.startDate = event.detail.value
    }
    getEndDate(event) {
        this.endDate = event.detail.value;
    }

    connectedCallback() {
        if(this.startDate == this.varToday) {
            this.startDate = '';
        } 
        if (this.endDate == this.varToday) {
            this.endDate = '';
        }
        if(this.value == 'Custom') {
            this.showCustomDate = true;
        }
    }

    format = function date2str(x, y) {
        var z = {
            M: x.getMonth() + 1,
            d: x.getDate(),
            h: x.getHours(),
            m: x.getMinutes(),
            s: x.getSeconds()
        };
        y = y.replace(/(M+|d+|h+|m+|s+)/g, function(v) {
            return ((v.length > 1 ? "0" : "") + z[v.slice(-1)]).slice(-2)
        });

        return y.replace(/(y+)/g, function(v) {
            return x.getFullYear().toString().slice(-v.length)
        });
    }

}