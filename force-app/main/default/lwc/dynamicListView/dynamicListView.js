import { LightningElement, track, api, wire } from 'lwc';
import getRecordsWithColumnsData from '@salesforce/apex/DynamicListViewController.getRecordsWithColumns';
import updateDraftValues from '@salesforce/apex/DynamicListViewController.updateDraftValues';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getButtonUrl from '@salesforce/apex/DynamicListViewController.getButtonUrl';
import getFieldTypeApex from '@salesforce/apex/DynamicListViewController.getFieldType';
import currentUserId from '@salesforce/user/Id';
import { getRecord } from 'lightning/uiRecordApi';
import Name from '@salesforce/schema/User.Name';
import getOwnerEnabledValueApex from '@salesforce/apex/DynamicListViewController.getOwnerEnabledValue';
import getCustomLabel from '@salesforce/apex/DynamicListViewController.getCustomButtonLabels'; //FECS-11027: Apex Method added.
import getWidgetInfo from '@salesforce/apex/DynamicListViewController.getWidgetInformation'; // widget filter development.
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import getNextBatchRecords from '@salesforce/apex/DynamicListViewController.getNextBatchRecords';//infinite scrolling functionality.

export default class DynamicListView extends LightningElement {
    userName;
    currentUserId1 = currentUserId
    showOwner = false;
    @wire(getRecord, { recordId: currentUserId, fields: [Name] })
    userDetails({ error, data }) {
        if (error) {
            this.error = error;
        } else if (data) {
            if (data.fields.Name.value != null) {
                console.log('wire::', data.fields.Name.value);
                this.userName = data.fields.Name.value;
            }
        }
    }

    @track displayColumns = [];
    //iconName = '';
    lableName = '';
    @api objectNameSelected;
    @api currentActiveTab;
    @track objectName = '';
    customButtons = false;
    standardButtons = [];
    @track sortBy;
    @track sortDirection;
    formatCustomButtons = [];
    disableManageAs; /*FECS-11027:Varibale Added:disableManageAs*/
    buttonsApiName; /*FECS-11027:Varibale Added:buttonsApiName*/
    // JS Properties 
    pageSizeOptions = [10, 25, 50, 75, 100];
    records = [];
    totalRecords = 0;
    @track pageSize;
    totalPages;
    pageNumber = 1;
    @track recordsToDisplay = [];
    mainRecords = [];
    updateDraftValuesList = [];
    draftValues;
    picklistBefore;
    lookupBefore;
    rowIdBefore;
    updatedItembefore = {};
    @track searchKey;
    searchInFields = [];

    //variable created for widgetsDetails on a page.
    @track widgetRequired = false;
    @track widgetStyleRequired;
    //data-exportFunctionality
    isVisible = false;
    checkDataType = [];
    @track isExport = false;
    ManageSettingsVisible;

    //Below we are working on a modal-popup column development activities::
    isModalOpen = false;
    @track displayModalPopupColumns = [];
    @track originalStateOfdisplayColumns = [];
    originalMetadataColumns = [];
    columnObjectInfo = []; //this is the information about metadata being shown in modalpopup combobox.
    columnManageSettingsApplicable = false;
    isFirstSave = false;
    marginTopValue1 = '-7.5rem'; //-6.5remChange
    @track marginTopValue2 = '-1.8rem';

    handleWidgetstyle(event) {
        this.widgetStyleRequired = event.detail;
        if (this.widgetStyleRequired == null) {
            this.marginTopValue2 = '-1.80rem';
        }
        else if (!this.widgetStyleRequired) {
            this.marginTopValue2 = '-3.25rem';//-1.25remChange
        }
    }

    get manageButtonStyle() {
        if (this.widgetStyleRequired === undefined) {
            return 'margin-top: 1.0rem;';
        }
        console.log('Console.log understand ' + this.widgetStyleRequired);
        return this.widgetStyleRequired ? `margin-top: ${this.marginTopValue1};` : `margin-top: ${this.marginTopValue2};`;
    }

    get bDisableFirst() {
        return this.pageNumber == 1;
    }
    get bDisableLast() {
        return this.pageNumber == this.totalPages;
    }

    handleClickSave(event) {
        console.log('Line Number 75 ', JSON.stringify(event.detail.draftValues));
        this.updateDraftValuesList = event.detail.draftValues;
        this.draftValues = event.detail.draftValues;
        console.log('Line Number 80', JSON.stringify(this.updateDraftValuesList));
        this.updateDraftValues();
    }

    handleValueSelectedOnAccount(event) {
        this.selectedUser = event.detail;
        console.log('this.selectedUser:::', JSON.stringify(this.selectedUser));
        this.currentUserId1 = this.selectedUser.id;
        this.handleRefresh();
    }

    updateDraftValues() {
        console.log('check method param:>' + JSON.stringify(this.updateDraftValuesList));
        this.updateDraftValuesList.forEach(rec => {
            rec.sObjectType = this.objectName
        });
        console.log('Line Number 96 ' + JSON.stringify(this.updateDraftValuesList));
        updateDraftValues({
            sObjectRecords: this.updateDraftValuesList
        })
            .then((result) => {
                console.log('check result:>:>>' + result);
                if (result == 'success') {
                    this.draftValues = null;
                    const e = new ShowToastEvent({
                        title: 'Success!',
                        message: 'Records Updated Successfully.',
                        variant: 'success',
                    });
                    this.dispatchEvent(e);
                    //this.getRecordsWithColumnsDataJs();// ->error while saving the record check on this
                } else {
                    const e = new ShowToastEvent({
                        title: 'Error!',
                        message: result,
                        variant: 'error',
                    });
                    this.dispatchEvent(e);
                }
                this.handleRefresh(); // added as per FECS-11027.
            }).catch((err) => {
                console.log('error occured:>:>' + err);
                console.log('Apex error:>>' + JSON.stringify(err));
            });
    }

    // Code missing; Again Added, FECS-11027
    connectedCallback() {
        console.log('Line Number 123 ', this.objectNameSelected);
        console.log('Line Number 133 ', this.objectName);

        getOwnerEnabledValueApex({ 'objName': this.objectNameSelected })
            .then(data => {
                console.log('Line Number 126 ', data);
                if (data && data['Owner_Enabled__c'] === true) {
                    this.showOwner = true;
                    this.getRecordsWithColumnsDataJs();
                } else {
                    this.getRecordsWithColumnsDataJs();
                }
            })

        getWidgetInfo({ 'recordName': this.objectNameSelected })
            .then(data => {
                console.log('Line Number 136:', data);
                if (data) {
                    this.widgetRequired = true;
                    this.widgetStyleRequired = true;
                } else {
                    this.widgetRequired = true;
                }
            })
            .catch(error => {
                console.error('Error fetching widget info:', error);
                this.widgetRequired = false;
                this.widgetStyleRequired = undefined;
            });

        window.addEventListener('resize', this.handleResize.bind(this));
        window.addEventListener('scroll', this.pageScroll.bind(this), { passive: true });

    }

    disconnectedCallback() {
        window.removeEventListener('resize', this.handleResize.bind(this));
        window.removeEventListener('scroll', this.pageScroll.bind(this), { passive: true });
    }

    handleResize() {
        this.handleRefresh();
    }

    handleRecordsPerPage(event) {
        this.pageSize = event.target.value;
        console.log('Line Number 182 ' + this.pageSize);
        this.paginationHelper();
    }

    previousPage() {
        this.pageNumber = this.pageNumber - 1;
        this.paginationHelper();
    }
    nextPage() {
        this.pageNumber = this.pageNumber + 1;
        this.paginationHelper();
    }
    firstPage() {
        this.pageNumber = 1;
        this.paginationHelper();
    }
    lastPage() {
        this.pageNumber = this.totalPages;
        this.paginationHelper();
    }
    // JS function to handel pagination logic 
    paginationHelper() {
        this.recordsToDisplay = [];
        // calculate total pages
        console.log('Line Number 210 ' + this.pageSize);
        console.log('Line Number 211 ' + this.listSize);

        this.totalPages = Math.ceil(this.totalRecords / this.pageSize);
        // set page number 
        if (this.pageNumber <= 1) {
            this.pageNumber = 1;
        } else if (this.pageNumber >= this.totalPages) {
            this.pageNumber = this.totalPages;
        }
        // set records to display on current page 
        for (let i = (this.pageNumber - 1) * this.pageSize; i < this.pageNumber * this.pageSize; i++) {
            if (i === this.totalRecords) {
                break;
            }
            this.recordsToDisplay.push(this.records[i]);
        }
    }

    handleSearchInput(event) {
        this.searchKey = event.target.value;
        console.log('Line number 260 ' + this.searchKey);
        if(this.searchKey==''){
            this.handleRefresh();
        }
    }

    handleSearch() {
        console.log('handleSearch ' + this.searchKey);
        //this.records = this.mainRecords;
        if (this.searchKey) {
            console.log('record');
            //this.recordsToDisplay = this.records;
            if (this.mainRecords) {
                let searchRecords = [];

                for (let record of this.mainRecords) {
                    for (const [key, value] of Object.entries(record)) {
                        //console.log('check key and avlues:>:>'+);
                        console.log(`${key}: ${value}`);
                        console.log('check key here>:' + `${key}`);
                        if (this.searchInFields.includes(`${key}`)) {
                            let match = `${value}`;
                            if (match.toLowerCase().includes(this.searchKey.toLowerCase())) {
                                searchRecords.push(record);
                                break;
                            }
                        }
                    }
                }
                console.log('Matched Accounts are ' + JSON.stringify(searchRecords));
                this.records = searchRecords;
                this.totalRecords = this.records.length;
                this.paginationHelper();
            }
        } else {
            console.log('else');
            this.getRecordsWithColumnsDataJs();
        }
    }
    // to get columns and data to make dynamic data-table.
    async getRecordsWithColumnsDataJs() {
        this.displayColumns = [];
        var cicArray = [];
        var ciclArray = [];
        let userIdVal = this.currentUserId1;
        console.log('Selected userIdVal ' + userIdVal);

        getRecordsWithColumnsData({
            'objectName': this.objectNameSelected, 'userId': userIdVal, 'ownerCheck': this.showOwner, 'filters': this.filters,
            manageColumnSettings: this.columnManageSettingsApplicable, colFilterInfo: this.columnManageSettingsApplicable ? this.displayModalPopupColumns : {},
            isExcelExport: this.isExport
        })
            .then(async result => {
                this.resetData();
                console.log('Line Number 233 result ' + JSON.stringify(result.columnsInfo));
                console.log('Line Number 234 result ' + JSON.stringify(result));

                var colInfo = result.columnsInfo;
                //this.iconName = colInfo[0].Icon__c;
                if (colInfo[0].ListView_DataExport__c) {
                    this.isVisible = true;
                }
                if (colInfo[0].Manage_Settings_Visible__c) {
                    this.ManageSettingsVisible = true
                }
                this.lableName = colInfo[0].MasterLabel;
                var colInfoColumns = (colInfo[0].Columns__c.split(','));
                var colInfoColumnsLabel = (colInfo[0].Column_Headers__c.split(','));
                //var viewLinkMetadata = colInfo[0].View_Link__c;

                /*FECS-11027: Code added:Custom Buttons:Start*/
                if (colInfo[0].Custom_Buttons__c != null) {
                    this.buttonsApiName = (colInfo[0].Custom_Buttons__c.split(','));
                    console.log('Line number 246 ' + this.buttonsApiName);
                }
                /*FECS-11027: Code added:Custom Buttons:End*/

                /* FECS-11027:If Condition Added:Start*/
                console.log('Line number 244 ' + colInfo[0].Owner_Disabled__c);
                if (colInfo[0].Owner_Disabled__c) {
                    this.disableManageAs = true;
                    console.log('247');

                } else {
                    this.disableManageAs = false;
                    console.log('249');
                }
                console.log('Line Number 250 ' + this.disableManageAs);
                /* FECS-11027:If Condition Added:End*/

                /* if (viewLinkMetadata != null) { //removed under Phase-2 Data-Table change
                     cicArray = ['View_Link__c'];
                     ciclArray = ['View Link'];
                 }*/
                colInfoColumns.forEach(e => {
                    cicArray.push(e)
                })
                colInfoColumnsLabel.forEach(e => {
                    ciclArray.push(e)
                })
                console.log('Line number 251' + cicArray);
                console.log('Line number 252' + ciclArray);

                //blockFields to give edit access to data Columns:
                var blockFields = colInfo[0].Block_Edit__c;
                var blockFieldsArray = [];
                if (blockFields != null) {
                    blockFieldsArray = blockFields.split(',');
                }

                var columnWidth = colInfo[0].Column_Widths__c;
                var columnWidthArray = [];
                if (columnWidth != null) {
                    columnWidthArray = columnWidth.split(',');
                }

                var searchFields = colInfo[0].List_Search_fields__c;
                if (searchFields != null) {
                    this.searchInFields = searchFields.split(',');
                }

                this.objectName = colInfo[0].Object__c;
                console.log('Line Number 303' + this.ObjName);

                if (colInfo[0].Custom_Buttons__c != null) {
                    this.customButtonExist();
                }

                if (colInfo[0].Standard_Buttons__c != null) {
                    this.standardButtons = colInfo[0].Standard_Buttons__c.split(',');
                }

                let tempRecords = JSON.parse(JSON.stringify(result.data));
                console.log('Line number 309 ' + JSON.stringify(tempRecords));
                /*tempRecords.forEach(rec => {// removed under Phase 2
                    rec['View_Link__c'] = `${window.location.origin}${result.columnsInfo[0].View_Link__c}${rec.Id}`
                })*/

                let fiedTypeObj = await this.getFieldTypes(cicArray);
                console.log('fiedTypeObj::', JSON.parse(JSON.stringify(fiedTypeObj)));

                for (var i = 0; i < cicArray.length; i++) {
                    console.log('Line Number 395 ');
                    var obj = {};
                    obj.label = ciclArray[i];
                    obj.fieldName = cicArray[i];

                    fiedTypeObj.forEach(fieldObj => {
                        if (fieldObj.field == cicArray[i]) {
                            obj['fieldType'] = fieldObj.fieldType;
                        }
                    });
                    console.log('Line number 327 ' + JSON.stringify(obj));
                    this.checkDataType.push(obj);
                    console.log('Line Number 408 ' + JSON.stringify(this.checkDataType));
                    var urlfield;
                    var urlLabel;
                    var width = columnWidthArray[i];
                    console.log('Line Number 414 ' + width)

                    /*Column width modified under FECS-11027: Start*/
                    if (columnWidthArray.length > 0 && this.columnManageSettingsApplicable === false) {
                        if (columnWidthArray[i] && columnWidthArray[i] !== undefined) {
                            const minWidth = 1252; // Minimum total width
                            const adjustmentWidth = 52;
                            let availableWidth = Math.max(window.innerWidth, minWidth);
                            availableWidth -= adjustmentWidth;
                            console.log('Line Number 423 ' + availableWidth);

                            width = Math.floor(availableWidth * columnWidthArray[i] / 100);
                            console.log('Line number 426 ' + width);
                        } else {
                            /*width = '100';
                            console.log('Line number 348 ' + width);*/
                            console.log('Line number 430 ' + width);
                            const minWidth = 1252; // Minimum total width
                            const adjustmentWidth = 52;
                            let availableWidth = Math.max(window.innerWidth, minWidth);
                            availableWidth -= adjustmentWidth;
                            console.log('Line Number 435 ' + availableWidth);
                            width = Math.floor(availableWidth * 10 / 100);
                            console.log('Line number 437 ' + width);
                        }
                    } else {
                        const fixwidth = cicArray.length;
                        const fixWidthPercentage = parseFloat((100 / fixwidth).toFixed(2))
                        const minWidth = 1252; // Minimum total width
                        const adjustmentWidth = 52;
                        let availableWidth = Math.max(window.innerWidth, minWidth);
                        availableWidth -= adjustmentWidth;
                        console.log('Line Number 447 ' + availableWidth);
                        width = Math.floor(availableWidth * fixWidthPercentage / 100);
                        console.log('Line number 449 ' + width);
                    }
                    /*Column width modified under FECS-11027: End*/
                    let isEditable = false;
                    if (blockFieldsArray.includes(cicArray[i])) {
                        isEditable = true;
                    }
                    console.log('===>isEditable', isEditable);
                    let fieldName = cicArray[i];
                    console.log('fieldName::', fieldName);

                    //Phase-2: DataTable: Start
                    tempRecords.forEach(rec => {
                        console.log('line number 369' + JSON.stringify(rec[fieldName]));
                        if (rec[fieldName] !== null && rec[fieldName] !== undefined && typeof (rec[fieldName]) === 'string') {
                            console.log('line number 360 ' + (rec[fieldName].includes('href')));
                            if (rec[fieldName].includes('href')) {
                                console.log('Testing line number 362')
                                const regex = /href="(.*?)".*?>(.*?)<\/a>/;
                                const match = rec[fieldName].match(regex);
                                if (match) {
                                    rec[fieldName] = match[1];
                                    urlLabel = match[2];
                                    console.log('Line Number 371', urlLabel);
                                    urlfield = cicArray[i];
                                    console.log('Line number 373' + urlfield);
                                }
                            }
                        }
                    })
                    //Phase-2: DataTable: End

                    /* if (fieldName == 'Name') {
                         tempRecords = tempRecords.map(row => {
                             console.log('dddd' + JSON.stringify(row['username__r']));
                             return { ...row, nameurl: '/' + row.Id };
                         })
                         this.displayColumns.push({
                             label: ciclArray[i],
                             fieldName: 'nameurl',
                             editable: false,
                             sortable: true,
                             type: 'url',
                             initialWidth: width,
                             wrapText: true,//Added under FECS-11027
                             typeAttributes: { label: { fieldName: 'Name' }, target: '_blank' }
                         });
                     }*/
                    if (fieldName.includes('__r.')) { //Child Record field defination
                        let parentFields = fieldName.split('.');
                        let parentField = parentFields[1];
                        let parentObject = parentFields[0];
                        let combination = parentObject + parentField;
                        if (parentField.toLowerCase() == 'name') {
                            let combinationUrl = parentObject + parentField + 'url';
                            tempRecords = tempRecords.map(row => {
                                let parentObjvalues = row[parentObject];
                                console.log('parentObjvalues' + parentObjvalues);
                                if (parentObjvalues) {
                                    row[combinationUrl] = '/' + parentObjvalues.Id;
                                    row[combination] = parentObjvalues.Name;
                                    return { ...row };
                                }
                                return { ...row };
                            })
                            this.displayColumns.push({
                                label: ciclArray[i],
                                fieldName: combinationUrl,
                                editable: false,
                                sortable: true,
                                type: 'url',
                                //wrapText: true, //Added under FECS-11027
                                typeAttributes: { label: { fieldName: combination }, target: '_blank' }
                            });
                        } else {
                            tempRecords = tempRecords.map(row => {
                                let parentObjvalues = row[parentObject];
                                if (parentObjvalues) {
                                    row[combination] = parentObjvalues[parentField];
                                    return { ...row };
                                }
                                return { ...row };
                            })
                            this.displayColumns.push({
                                label: ciclArray[i],
                                fieldName: combination
                            });
                        }

                    }
                    else if (urlfield == cicArray[i]) { //formula field where type is a String but working as url link.
                        this.displayColumns.push({
                            label: ciclArray[i],
                            fieldName: cicArray[i],
                            editable: false,
                            sortable: false,
                            type: 'url',
                            initialWidth: width,
                            //wrapText: true, //Added under FECS-11027
                            typeAttributes: { label: urlLabel, target: '_blank' },

                        })
                    }
                    /**else if (fieldName == 'Case_Number_frm__c') { // CaseNumber field defination:String
                        tempRecords = tempRecords.map(row => {
                            return { ...row, Case_Number_frm: '/lightning/r/' + row.Id + '/view' };
                        })
                        this.displayColumns.push({
                            label: ciclArray[i],
                            fieldName: 'Case_Number_frm',
                            editable: false,
                            sortable: true,
                            type: 'url',
                            initialWidth: width,
                            wrapText: true, //Added under FECS-11027
                            typeAttributes: { label: { fieldName: 'Case_Number_frm__c' }, target: '_blank' }
                        })
                    }**/
                    else if (obj.fieldType == "DATE") {
                        this.displayColumns.push({
                            label: ciclArray[i],
                            fieldName: cicArray[i],
                            editable: isEditable,
                            sortable: true,
                            type: 'date-local',
                            initialWidth: width,
                            typeAttributes: {
                                day: 'numeric',
                                month: 'short',
                                year: 'numeric',
                            }
                        })
                    } else if (obj.fieldType == "DATETIME") {
                        this.displayColumns.push({
                            label: ciclArray[i],
                            fieldName: cicArray[i],
                            editable: isEditable,
                            sortable: true,
                            type: 'date',
                            initialWidth: width,
                        })
                    } else if (obj.fieldType == "EMAIL") {
                        this.displayColumns.push({
                            label: ciclArray[i],
                            fieldName: cicArray[i],
                            editable: isEditable,
                            sortable: true,
                            type: 'email',
                            initialWidth: width,
                           // wrapText: true, //Added under FECS-11027
                        })
                    } else if (obj.fieldType == "BOOLEAN") {
                        this.displayColumns.push({
                            label: ciclArray[i],
                            fieldName: cicArray[i],
                            editable: isEditable,
                            sortable: true,
                            type: 'boolean',
                            initialWidth: width,
                        })
                    }
                    else {
                        let picklistFieldsCheck = false;
                        let picklistFields = fiedTypeObj.filter(x => x.fieldType == 'PICKLIST');
                        console.log('picklistFields::', JSON.parse(JSON.stringify(picklistFields)));
                        let isFieldAPicklist = picklistFields.filter(x => x.field == cicArray[i]);
                        if (isFieldAPicklist && isFieldAPicklist.length > 0)
                            picklistFieldsCheck = true;
                        console.log('picklistFields::', picklistFields);

                        let lookUpFieldsCheck = false;
                        let lookUpFields = fiedTypeObj.filter(x => x.fieldType == 'REFERENCE');
                        console.log('lookUpFields::', JSON.parse(JSON.stringify(lookUpFields)));
                        let isFieldALookUp = lookUpFields.filter(x => x.field == cicArray[i]);
                        if (isFieldALookUp && isFieldALookUp.length > 0)
                            lookUpFieldsCheck = true;
                        console.log('lookUpFieldsCheck::', lookUpFieldsCheck);

                        if (picklistFieldsCheck) {
                            this.displayColumns.push({
                                label: ciclArray[i],
                                fieldName: cicArray[i],//fieldName,changes as per universal understanding
                                type: 'picklist',
                                initialWidth: parseInt(width),
                               // wrapText: true,
                                sortable: true,
                                typeAttributes: {
                                    placeholder: 'Select Value',
                                    options: isFieldAPicklist[0].picklist,
                                    value: { fieldName: fieldName },
                                    context: { fieldName: 'Id' },
                                    variant: 'label-hidden',
                                    name: fieldName,
                                    label: ciclArray[i],
                                    editable: isEditable,
                                },
                                cellAttributes: {
                                    class: { fieldName: 'stageClass' }
                                }
                            });
                        } else if (lookUpFieldsCheck && obj.fieldType == "REFERENCE") {
                            var newField;
                            if (obj.fieldName.includes('__c')) {
                                newField = obj.fieldName.replace('__c', '__r');
                                console.log('Line number 473 ' + newField)
                            } else {
                                const idPattern = /Id/i;
                                newField = obj.fieldName.replace(idPattern, '');
                                console.log('Line number 477 ' + newField)
                            }
                            var combination = `dynamicName${i}`;
                            var key = `dynamicValue${i}`
                            if (obj.fieldName) {
                                const filterField = obj.fieldName;
                                console.log('Line number 484 ' + filterField);
                                tempRecords = tempRecords.map(row => {
                                    console.log('Line Number 485 ' + JSON.stringify(row));
                                    let parentObjvalues = row[newField];
                                    if (parentObjvalues && parentObjvalues != 'undefined') {
                                        console.log('Line number 487 ' + JSON.stringify(parentObjvalues));
                                        row[combination] = parentObjvalues.Name;
                                    }
                                    if (row[filterField] && row[filterField] != 'undefined') {
                                        row[key] = '/lightning/r/' + row[filterField] + '/view';
                                    }
                                    console.log('Line number 490 ' + JSON.stringify(row));
                                    return { ...row }
                                })
                            }
                            this.displayColumns.push({
                                label: ciclArray[i],
                                fieldName: cicArray[i], //fieldName,-changes as per universal understanding
                                type: 'lookupColumn',
                                initialWidth: parseInt(width),
                                sortable: true,
                               // wrapText: true,
                                typeAttributes: {
                                    placeholder: 'Search for record',
                                    objectApiName: this.objectName,
                                    fieldName: fieldName,
                                    context: { fieldName: 'Id' },
                                    value: { fieldName: combination },
                                    recordLink: { fieldName: key }, // Explicitly map the hyperlink field
                                    editable: isEditable,
                                    rowIndex: { fieldName: 'Id' },
                                    columnName: fieldName,
                                },
                                cellAttributes: {
                                    class: { fieldName: 'stageClass' }
                                }
                            });
                        }
                        else {
                            this.displayColumns.push({
                                label: ciclArray[i],
                                fieldName: cicArray[i],
                                editable: isEditable,
                                sortable: true,
                                initialWidth: width,
                               // wrapText: true //Added under FECS-11027
                            });
                        }
                    }
                }

                /*this.records = [...tempRecords];
                this.mainRecords = [...tempRecords];
                this.displayColumns = [... this.displayColumns];*/

                this.records = [...tempRecords];
                this.mainRecords = [...tempRecords];
                this.displayColumns = [...new Map(this.displayColumns.map(item => [item.fieldName, item])).values()];

                //added under modal popup columns:start
                if (this.columnManageSettingsApplicable) {
                    this.displayModalPopupColumns = this.displayColumns.map(col => ({
                        fieldName: col.fieldName === "Case_Number_frm" ? "Case_Number_frm__c" : col.fieldName,
                        label: col.label
                    }));
                } else {
                    this.originalMetadataColumns = this.displayColumns.map(col => ({
                        fieldName: col.fieldName === "Case_Number_frm" ? "Case_Number_frm__c" : col.fieldName,
                        label: col.label
                    }));
                }
                //added under modal popup columns:end
                this.totalRecords = this.records.length;
                console.log('Line number 796 ' + this.pagesize);
                console.log('Line number 797 ' + this.listSize);

                if (!this.listSize && !this.enableContinuousScrolling) {
                    console.log('Line number 795');
                    this.pageSize = this.pageSizeOptions[0];
                } else if (this.enableContinuousScrolling) {
                    if (colInfo[0].Initial_Infinite_Scrolling_Limit__c !== null && colInfo[0].Initial_Infinite_Scrolling_Limit__c !== undefined) {
                        console.log('Line number 799');
                        this.pageSize = colInfo[0].Initial_Infinite_Scrolling_Limit__c;
                    } else {
                        this.pageSize = 500;
                    }
                } else {
                    console.log('Line number 805');
                    this.pageSize = this.listSize;
                }
                this.paginationHelper();
                console.log('::::this.displayColumns::: ' + JSON.stringify(this.displayColumns));
                console.log('::::this.displayRecords::: ' + JSON.stringify(this.mainRecords));
                console.log('::::this.displayRecordsSize::: ' + this.mainRecords.length);
                console.log('::::this.displayModalPopupColumns::: ' + JSON.stringify(this.displayModalPopupColumns));
            })
            .catch(error => {
                /*FECS-11027 : Show Toast Event added: Start*/
                const e = new ShowToastEvent({
                    title: JSON.stringify(error.body?.exceptionType),
                    message: JSON.stringify(error.body?.message),
                    variant: 'error',
                    mode: 'pester'
                });
                this.dispatchEvent(e);
                /*FECS-11027 : If condition added: End*/
                console.log('error Line number 526 ' + JSON.stringify(error));
                console.log('error Line number 527 ' + error);

            });
    }

    handlePicklistValueChange(event) {
        event.stopPropagation();
        let dataReceived = event.detail.data;
        console.log('Line Number 781 ', JSON.parse(JSON.stringify(dataReceived)));
        if (dataReceived.eventFired == "lookup") {
            this.lookupChanged(dataReceived);
        } else {
            //Fetch the old value from the current records
            let recordToUpdate = this.recordsToDisplay.find(record => record.Id === dataReceived.context);
            this.picklistBefore = recordToUpdate ? recordToUpdate[dataReceived.name] : null;
            this.rowIdBefore = dataReceived.context;

            this.updatedItembefore['Id'] = this.rowIdBefore;
            this.updatedItembefore[dataReceived.name] = this.picklistbefore;
            console.log('Line Number 792:' + JSON.stringify(this.updatedItembefore));

            let updatedItem = {};
            console.log('line number 795 ' + updatedItem);
            updatedItem['Id'] = dataReceived.context;
            updatedItem[dataReceived.name] = dataReceived.value;
            console.log('Line Number 797: updatedItem', updatedItem);

            // Update separate draft values for before and after states
            this.updateDraftValues2(updatedItem);
        }
    }

    lookupChanged(dataReceived) {

        console.log('Inside lookup Method ');
        let recordToUpdate = this.recordsToDisplay.find(record => record.Id === dataReceived.context);
        console.log('Line number 839 ' + JSON.stringify(recordToUpdate));
        this.lookupBefore = recordToUpdate ? recordToUpdate[dataReceived.name] : null;
        this.rowIdBefore = dataReceived.context;

        this.updatedItembefore['Id'] = this.rowIdBefore;
        this.updatedItembefore[dataReceived.name] = this.lookupBefore;
        console.log('Line Number 822:' + JSON.stringify(this.updatedItembefore));

        let fieldIdVal = dataReceived.value != undefined ? dataReceived.value : null;
        console.log('Line number 825 ' + fieldIdVal);
        let field = dataReceived.field != undefined ? dataReceived.field : null;
        console.log('Line Number 827 ' + field);

        let updatedItem = {}
        updatedItem['Id'] = dataReceived.context;
        updatedItem[field] = fieldIdVal;
        console.log(updatedItem);
        this.updateDraftValues1(updatedItem);
        //this.updateDataValues(updatedItem);
    }

    updateDraftValues1(updatedItem) {

        const datatable = this.template.querySelector('c-lwc-lookup-custom-datatable-type');
        let currentDrafts = datatable?.draftValues || [];
        let copyDraftValues = [...currentDrafts];
        const index = copyDraftValues.findIndex(item => item.Id === updatedItem.Id);

        if (index > -1) {
            // Merge updated lookup field with existing row draft
            copyDraftValues[index] = {
                ...copyDraftValues[index],
                ...updatedItem
            };
        } else {
            copyDraftValues.push(updatedItem);
        }
        this.draftValues = [...copyDraftValues];
        console.log('Final merged draftValues (lookup):', JSON.stringify(this.draftValues));
    }

    updateDraftValues2(updatedItem) {
        
        const datatable = this.template.querySelector('c-lwc-lookup-custom-datatable-type');
        let currentDrafts = datatable?.draftValues || [];
        let copyDraftValues = [...currentDrafts];
        const index = copyDraftValues.findIndex(item => item.Id === updatedItem.Id);

        if (index > -1) {
            // Merge updated picklist field with existing row draft
            copyDraftValues[index] = {
                ...copyDraftValues[index],
                ...updatedItem
            };
        } else {
            copyDraftValues.push(updatedItem);
        }
        this.draftValues = [...copyDraftValues];
        console.log('Final merged draftValues:', JSON.stringify(this.draftValues));
    }

    getFieldTypes(data) {
        let promiseArr = [];
        for (var i = 0; i < data.length; i++) {
            console.log('objectName::', this.objectName, ' :: fieldName::', data[i]);
            promiseArr.push(getFieldTypeApex({ objectName: this.objectName, fieldName: data[i] }))
        }
        return Promise.all(promiseArr)
    }

    resetData() {
        console.log('reset data ')
        this.recordsToDisplay = [];
        this.records = [];
        this.displayColumns = [];
    }

    customButtonExist() {
        console.log('line number 714 ' + this.formatCustomButtons.length);
        /*FECS-11027 : If condition added: Start*/
        if (!this.formatCustomButtons.length) {
            this.formattedCustomButtons();
        }
        /*FECS-11027 : If condition added: End*/
    }

    get standardButtonExist() {
        return this.standardButtons.length > 0;
    }

    /*FECS-11027 :formattedCustomButtons Method Added : Start*/
    formattedCustomButtons() {
        this.formatCustomButtons = [];
        console.log('Line number 932 ' + this.buttonsApiName);
        console.log('Line number 933 ' + this.objectName);

        getCustomLabel({
            labelApi: this.buttonsApiName,
            ObjName: this.objectName
        })
            .then(result => {
                console.log('Line Number 757 ' + JSON.stringify(result));
                for (const [key, label] of Object.entries(result)) {
                    this.formatCustomButtons.push({ key, label, original: key });
                }
                console.log('Line number 761 ' + JSON.stringify(this.formatCustomButtons));
                this.customButtons = true;
            })
            .catch(error => {
                console.error('Error:', error);
            })
    }
    /*FECS-11027 :formattedCustomButtons Method Added : End*/

    handleCustomButton(event) {

        getButtonUrl({ buttonName: event.target.dataset.original })
            .then(result => {
                console.log(' Return URL ', result);
                window.open(result, '_blank');
            })
            .catch(error => {
                console.log(' Error from Link');
            })
    }

    handleStandardButton(event) {
        console.log('event', event.target.title);
        if (event.target.title == 'New') {
            window.open('/lightning/o/' + this.objectNameSelected + '/new?count=1&nooverride=1&useRecordTypeCheck=1', '_blank');
            // window.open('/lightning/o/Case/new?count=2&nooverride=1&useRecordTypeCheck=1&navigationLocation=LIST_VIEW&uid=171535013972180727&backgroundContext=%2Flightning%2Fo%2FCase%2Flist%3FfilterName%3D00B1H00000ACO3pUAH','_blank');
        }
    }

   /** handleRefresh() {
        this.searchKey = '';
        this.getRecordsWithColumnsDataJs();
    } */
    handleRefresh() {
        this.searchKey = '';
        const dropdownPage = this.template.querySelector('[data-id="recordsPerPage"]');
        console.log('line number 1244 ' + dropdownPage);
        if (dropdownPage) {
            dropdownPage.value = '10';
            this.pageSize = this.pageSizeOptions[0];
            console.log('dropdown page reset to 10 ');
        } else {
            console.warn('dropdownPage not found');
        }
        this.getRecordsWithColumnsDataJs();
    }

    doSorting(event) {
        this.sortBy = event.detail.fieldName;
        this.sortDirection = event.detail.sortDirection;
        this.sortData(this.sortBy, this.sortDirection);
    }

    sortData(fieldname, direction) {
        let parseData = JSON.parse(JSON.stringify(this.records));
        // Return the value stored in the field
        let keyValue = (a) => {
            return a[fieldname];
        };
        // cheking reverse direction
        let isReverse = direction === 'asc' ? 1 : -1;
        // sorting data
        parseData.sort((x, y) => {
            x = keyValue(x) ? keyValue(x) : ''; // handling null values
            y = keyValue(y) ? keyValue(y) : '';
            // sorting values based on direction
            return isReverse * ((x > y) - (y > x));
        });
        this.records = parseData;
        this.paginationHelper();

    }

    filters = {};
    handleFieldChange(event) {
        const { fieldApiName, newValue } = event.detail;

        // Update the filter object with the new value for the specific field
        this.filters = {
            ...this.filters,
            [fieldApiName]: newValue
        };
        console.log('Line number 829 (fieldchange):', this.filters);
        if (this.filters) {
            this.getRecordsWithColumnsDataJs();
        }
    }

    handleFiltersReset(event) {
        const resetDetails = event.detail;
        if (resetDetails.resetType == 'All') {
            Object.keys(this.filters).forEach(key => {
                delete this.filters[key];
            });
        }
        if (Object.keys(this.filters).length === 0) {
            this.getRecordsWithColumnsDataJs();
        }
    }

    handleCancel() {
        console.log('Line Number 993 ' + JSON.stringify(this.updatedItembefore));
        if (this.updatedItembefore !== null && this.updatedItembefore !== undefined) {
            this.draftValues = null;
            this.handleRefresh();
        }
    }

    //Below we are working on a modal-popup development activities for a)Column b)Filter.

    get objectApiName() {
        this.objectName = this.capitalizeFirstLetter(this.objectName);
        console.log('Line Number 1115 ' + this.objectName);
        return this.objectName;
    }

    capitalizeFirstLetter(str) {
        if (str && str.length > 0 && !str.endsWith('__c')) {
            return str.charAt(0).toUpperCase() + str.slice(1).toLowerCase(); // Capitalize first letter and lowercase the rest
        }
        return str;
    }

    @wire(getObjectInfo, { objectApiName: '$objectApiName' })
    objectInfoWire({ data, error }) {
        console.log('Line number 1125 ', data);
        console.log('Line Number 1126 ', error);

        if (data) {
            console.log('Line number 1129 ' + JSON.stringify(data));
            // Extract field names and labels
            const fields = data.fields;
            // Transform to lightning-combobox options format
            this.columnObjectInfo = Object.keys(fields).map(fieldName => {
                const field = fields[fieldName];
                return {
                    label: fieldName,
                    value: fieldName,
                    apiLabel: field.label,
                    fieldType: field.dataType,
                };
            });
            this.filterObjectInfo = this.columnObjectInfo.filter(item =>
                ['String', 'Reference', 'Boolean', 'Picklist'].includes(item.fieldType)
            );
            console.log('Line Number 1145 ', JSON.stringify(this.columnObjectInfo));
            console.log('Line number 1146 ' + JSON.stringify(this.filterObjectInfo));
        } else if (error) {
            console.error('Line number 1148 ' + error);
        }
    }

    handleAddColumn() {
        const newColumn = { fieldName: '', label: '' };
        this.displayModalPopupColumns = [...this.displayModalPopupColumns, newColumn];
        console.log('Line number 1155 ' + JSON.stringify(this.displayModalPopupColumns));
    }

    handleColumnFieldChange(event) {
        const fieldName = event.target.value;
        const columnIndex = event.target.dataset.index;
        console.log('Line Number 1161:columnIndex ' + columnIndex + 'fieldName: ' + fieldName);

        const fieldLabel = this.getColumnLabel(fieldName) || ''; // Provide a fallback for undefined or null labels
        if (this.displayModalPopupColumns[columnIndex]) {
            this.displayModalPopupColumns[columnIndex] = {
                fieldName: fieldName,
                label: fieldLabel,
            };
        }
        console.log('Line number 1170 ' + JSON.stringify(this.displayModalPopupColumns));
    }

    //Find the label for the selected field in columnObjectInfo array
    getColumnLabel(fieldName) {
        const field = this.columnObjectInfo.find(item => item.value === fieldName);
        return field ? field.apiLabel : '';
    }

    handleColumnLabelChange(event) {
        const newLabel = event.target.value;
        const columnIndex = event.target.dataset.index;
        if (this.displayModalPopupColumns[columnIndex]) {
            this.displayModalPopupColumns[columnIndex].label = newLabel;
        } else {
            console.error(`Column at index ${columnIndex} does not exist.`);
        }
        console.log('Line number 1187 ' + JSON.stringify(this.displayModalPopupColumns));
    }

    handleRemoveColumn(event) {
        const indexToRemove = event.target.dataset.index;
        this.displayModalPopupColumns.splice(indexToRemove, 1);
        console.log('Line number 1193 ' + JSON.stringify(this.displayModalPopupColumns));
    }

    handleOpenModal() {
        this.isModalOpen = true;
        //column::
        if (!this.columnManageSettingsApplicable) {
            this.displayModalPopupColumns = JSON.parse(JSON.stringify(this.originalMetadataColumns));
        } else {
            this.originalStateOfdisplayColumns = JSON.parse(JSON.stringify(this.displayModalPopupColumns));
        }
        console.log('Line number 1204 ', JSON.stringify(this.displayModalPopupColumns));
        console.log('Line number 1205 ', JSON.stringify(this.originalStateOfdisplayColumns));
        //filter::
        if (!this.filterManageSettingsApplicable) {
            this.displayModalPopupFilter = JSON.parse(JSON.stringify(this.originalMetadataFilter));
        } else {
            this.originalStateOfdisplayFilter = JSON.parse(JSON.stringify(this.displayModalPopupFilter));
        }
        console.log('Line number 1212 ', JSON.stringify(this.displayModalPopupFilter));
        console.log('Line number 1213 ', JSON.stringify(this.originalStateOfdisplayFilter));
        //paging::
        if (this.listSizeApplicable) {
            this.listSize = this.pageSize;
        } else {
            this.listSize = '';
        }
    }

    handleCloseModal() {
        this.isModalOpen = false;
        if ((this.columnManageSettingsApplicable && this.filterManageSettingsApplicable) && this.isFirstSave) {
            this.displayModalPopupColumns = JSON.parse(JSON.stringify(this.originalStateOfdisplayColumns));
            this.displayModalPopupFilter = JSON.parse(JSON.stringify(this.originalStateOfdisplayFilter));
        } else {
            this.enableContinuousScrolling = false;
            this.listSize = '';
        }
        console.log('Line number 1168 ', JSON.stringify(this.displayModalPopupColumns));
        console.log('Line number 1169 ', JSON.stringify(this.displayModalPopupFilter));
    }

    //Save the settings and perform required actions.
    saveSettings() {
        if (this.displayModalPopupColumns && this.displayModalPopupColumns.length === 0) {
            console.error('Error: displayModalPopupColumns is null or undefined.');
            alert('Please Select Minimum of 1 column to display');
            return;
        }
        const columnfieldNames = this.displayModalPopupColumns.map(item => item.fieldName);
        const columnuniqueFieldNames = new Set(columnfieldNames);

        if (columnfieldNames.length !== columnuniqueFieldNames.size) {
            const duplicates = columnfieldNames.filter((item, index) => columnfieldNames.indexOf(item) !== index);
            console.error('Duplicate column field found: ', duplicates);
            alert(`Error: Duplicate column field found - ${duplicates.join(', ')}`);
            return;
        }

        const filterfieldNames = this.displayModalPopupFilter.map(item => item.apiName);
        const filteruniqueFieldNames = new Set(filterfieldNames);
        if (filterfieldNames.length !== filteruniqueFieldNames.size) {
            const duplicates = filterfieldNames.filter((item, index) => filterfieldNames.indexOf(item) !== index);
            console.error('Duplicate filter field found: ', duplicates);
            alert(`Error: Duplicate filter field found - ${duplicates.join(', ')}`);
            return;
        }
        if (this.listSize && (this.listSize < 10 || this.listSize > 500)) {
            console.log('Error: listSize should be from 10 and 500.');
            alert('Please choose a list size from 10 to 500.');
            return;
        } else {
            // If no field-api duplicates
            console.log('Line number 1181 ', JSON.stringify(this.displayModalPopupColumns));
            console.log('Line number 1182 ', JSON.stringify(this.displayModalPopupFilter));
            if (this.displayModalPopupFilter.length === 0) {
                this.widgetStyleRequired = false;
            } else {
                this.widgetStyleRequired = true;
            }
            this.columnManageSettingsApplicable = true;
            this.filterManageSettingsApplicable = true;
            this.isFirstSave = true;
            this.getRecordsWithColumnsDataJs();
            this.handleCloseModal();

            console.log('Line Number 1202 ' + this.enableContinuousScrolling);
            if (this.enableContinuousScrolling) {
                this.hidePagination = true;
            } else {
                this.hidePagination = false;
            }
            if (this.listSize) {
                console.log('Line number 1222 ' + this.listSize);
                this.listSizeApplicable = true;
                let newSize = parseInt(this.listSize, 10);
                if (!isNaN(newSize) && newSize > 0) {
                    // Ensure it's not already in the options
                    if (!this.pageSizeOptions.includes(newSize)) {
                        this.pageSizeOptions = [...this.pageSizeOptions, newSize].sort((a, b) => a - b);
                    }
                    this.paginationHelper();
                }
            }
            if (this.childComponent) {
                this.childComponent.manageFilterSettings = this.filterManageSettingsApplicable;
                console.log('Line Number 1190 ' + this.filterManageSettingsApplicable);
                this.childComponent.callMethodFromParent();
            }
        }
    }

    handleRestoreDefault() {
        this.displayModalPopupColumns = JSON.parse(JSON.stringify(this.originalMetadataColumns));
        this.displayModalPopupFilter = JSON.parse(JSON.stringify(this.originalMetadataFilter));
        this.enableContinuousScrolling = false;
        this.listSizeApplicable = false;
        this.listSize = '';
    }

    //Below we are working on a modal-popup filter development activities::
    @track displayModalPopupFilter = [];
    @track originalStateOfdisplayFilter = [];
    eventMetaDataFilterValues = [];
    originalMetadataFilter = [];
    filterObjectInfo = []; //this is the information about metadata being shown in filter modalpop up combobox.
    @track filterManageSettingsApplicable = false;
    childComponent;

    renderedCallback() {
        this.handleChildLoaded();
    }

    // parent component (parentComponent.js)
    handleChildLoaded() {
        this.childComponent = this.template.querySelector('c-dynamic-list-view-widgets');
        console.log('Line Number 1220 ' + this.childComponent);
    }

    handleMetadataFetched(event) {
        this.eventMetaDataFilterValues = event.detail;
        console.log('Line number 1280 ', JSON.stringify(this.eventMetaDataFilterValues));

        if (this.eventMetaDataFilterValues && this.filterManageSettingsApplicable) {
            this.displayModalPopupFilter = this.eventMetaDataFilterValues.map(item => ({
                apiName: item.apiName,
                label: item.label
            }));

            if (!this.filterManageSettingsApplicable) {
                this.originalStateOfdisplayFilter = JSON.parse(JSON.stringify(this.originalMetadataFilter));
            }

        } else if (this.eventMetaDataFilterValues && !this.filterManageSettingsApplicable) {
            this.originalMetadataFilter = this.eventMetaDataFilterValues.map(item => ({
                apiName: item.apiName,
                label: item.label
            }));

            if (!this.filterManageSettingsApplicable) {
                this.originalStateOfdisplayFilter = JSON.parse(JSON.stringify(this.originalMetadataFilter));
            }
        }
    }

    handleAddFilter() {
        if (this.displayModalPopupFilter.length >= 6) {
            alert('Maximum of six filters allowed');
            return;
        }
        const newColumn = { apiName: '', label: '' };
        this.displayModalPopupFilter = [...this.displayModalPopupFilter, newColumn];
        console.log('Line number 1279 ' + JSON.stringify(this.displayModalPopupFilter));
    }

    handleRemoveFilter(event) {
        const indexToRemove = event.target.dataset.index;
        this.displayModalPopupFilter.splice(indexToRemove, 1);
        console.log('Line number 1285 ' + JSON.stringify(this.displayModalPopupFilter));
    }

    handleFilterNameChange(event) {
        const fieldName = event.target.value;
        const columnIndex = event.target.dataset.index;
        console.log('Line Number 1291:columnIndex ' + columnIndex + 'fieldName: ' + fieldName);

        const fieldLabel = this.getFilterLabel(fieldName) || ''; // Provide a fallback for undefined or null labels
        if (this.displayModalPopupFilter[columnIndex]) {
            this.displayModalPopupFilter[columnIndex] = {
                apiName: fieldName,
                label: fieldLabel,
            };
        }
        console.log('Line number 1300 ' + JSON.stringify(this.displayModalPopupFilter));
    }

    //Find the label for the selected field in filterObjectInfo array
    getFilterLabel(fieldName) {
        const field = this.filterObjectInfo.find(item => item.value === fieldName);
        return field ? field.apiLabel : '';
    }

    handleFilterLabelChange(event) {
        const newLabel = event.target.value;
        const columnIndex = event.target.dataset.index;
        if (this.displayModalPopupFilter[columnIndex]) {
            this.displayModalPopupFilter[columnIndex].label = newLabel;
        } else {
            console.error(`Column at index ${columnIndex} does not exist.`);
        }
        console.log('Line number 1317 ' + JSON.stringify(this.displayModalPopupFilter));
    }

    //Functionality for infinite scrolling::
    @track listSize = '';
    @track enableContinuousScrolling = false;
    hidePagination = false;
    listSizeApplicable = false;
    isScrolling = false;  // Flag to prevent multiple triggers
    @track lastFetchedRecordId = null;  // To store the last fetched record ID
    scrollTimeout = null;  // Timeout to lock scrolling for 10 seconds

    handleNumberChange(event) {
        this.listSize = event.target.value;
        console.log('Line number 1313 ' + this.listSize);
    }

    handleCheckboxChange(event) {
        this.enableContinuousScrolling = event.target.checked;
        console.log('Line number 1321 ' + this.enableContinuousScrolling);
    }

    get isCheckboxDisabled() {
        if (this.listSize == null) {
            return false;
        } else {
            return (this.listSize !== '');
        }
    }

    resetPageSize() {
        this.listSize = null;
        this.listSizeApplicable = false;
        this.pageSize = this.pageSizeOptions[0];
        this.paginationHelper();
    }

    async handleScroll() {

        if (!this.enableContinuousScrolling || this.isScrolling || this.scrollTimeout) {
            console.log('Line number debug 1537 ');
            return;
        }

        this.isScrolling = true;
        try {
            console.log('Line Number 1462 ' + this.lastFetchedRecordId);
            let currentRecords = this.recordsToDisplay;
            let lastRecord = currentRecords[currentRecords.length - 1];
            console.log('Line Number 1465 ' + lastRecord?.Id);

            if (lastRecord?.Id === this.lastFetchedRecordId) {
                console.log('Duplicate fetch detected, skipping...');
                this.showToast('No additional records were found', 'info');
                return;
            }
            //do not alter below line.
            this.lastFetchedRecordId = lastRecord?.Id;

            // Fetch new records
            let tempRecords = await getNextBatchRecords({
                'objectName': this.objectNameSelected,
                'userId': this.currentUserId1,
                'ownerCheck': this.showOwner,
                'filters': this.filters,
                manageColumnSettings: this.columnManageSettingsApplicable,
                colFilterInfo: this.columnManageSettingsApplicable ? this.displayModalPopupColumns : {},
                lastRecordId: lastRecord?.Id
            });
            console.log('Line number 1574 ' + JSON.stringify(tempRecords));

            if (tempRecords && tempRecords.data && Array.isArray(tempRecords.data)) {
                let newRecords = JSON.parse(JSON.stringify(tempRecords.data));

                let fieldNames = tempRecords.columnsInfo?.[0]?.Columns__c?.split(',') || [];
                let fieldTypesArray = await this.getFieldTypes(fieldNames);
                console.log('Line Number 1581 ', fieldTypesArray);

                // Convert fieldTypesArray (array) into fieldTypes (key-value object)
                let fieldTypes = fieldTypesArray.reduce((acc, fieldObj) => {
                    if (fieldObj.field && fieldObj.fieldType) {
                        acc[fieldObj.field] = fieldObj.fieldType;
                    }
                    return acc;
                }, {});

                if (fieldNames.includes('Case_Number_frm__c')) {
                    console.log('Formatting Case_Number_frm__c field');
                    newRecords = newRecords.map(row => ({
                        ...row,
                        Case_Number_frm: `/lightning/r/${row.Id}/view`
                    }));
                }

                // Check for refernce field types to modify the required new records as per data-table.
                fieldNames.forEach((fieldName, index) => {
                    let fieldType = fieldTypes[fieldName];
                    console.log('Line Number 1588 ' + fieldType);
                    if (fieldType == "REFERENCE") {
                        console.log(`Processing reference field: ${fieldName}`);

                        let newField;
                        if (fieldName.includes('__c')) {
                            newField = fieldName.replace('__c', '__r');
                        } else {
                            newField = fieldName.replace(/Id/i, '');
                        }

                        let combination = `dynamicName${index}`;
                        let key = `dynamicValue${index}`;

                        newRecords = newRecords.map(row => {
                            let parentObjValues = row[newField];

                            if (parentObjValues) {
                                row[combination] = parentObjValues.Name;
                            }

                            if (row[fieldName]) {
                                row[key] = `/lightning/r/${row[fieldName]}/view`;
                            }
                            return { ...row };
                        });
                    }
                });

                if (newRecords.length > 0) {
                    this.recordsToDisplay = [...this.recordsToDisplay, ...newRecords];
                    console.log('Total records after adding:', this.recordsToDisplay.length);
                } else {
                    console.log('No additional records were found');
                    this.showToast('No additional records were found', 'info');
                }
            } else {
                console.log('No additional records were found');
                this.showToast('No additional records were found', 'info');
            }
        } catch (error) {
            console.error('Error fetching records: ', error);
            this.showToast('Error fetching records', 'error');
        } finally {
            this.isScrolling = false;
            this.scrollTimeout = setTimeout(() => {
                this.scrollTimeout = null;
                console.log('3 seconds passed, can trigger next scroll event.');
            }, 3000);
        }
    }

    pageScroll() {
        const scrollTop = window.pageYOffset || document.documentElement.scrollTop;
        const windowHeight = window.innerHeight;
        const documentHeight = document.documentElement.scrollHeight;
        // Check if the user has scrolled to the end of the page
        if (scrollTop + windowHeight + 1 >= documentHeight) {
            console.log('Reached the end of the page ' + this.enableContinuousScrolling);
            console.log('Reached the end of the page ' + this.objectNameSelected);
            console.log('Reached the end of the -1575 ' + this.currentActiveTab);

            if (this.enableContinuousScrolling && this.objectNameSelected == this.currentActiveTab) {
                this.handleScroll();
            }
        }
    }

    //Show toast event message for infinite scrolling information 
    showToast(message, variant) {
        const event = new ShowToastEvent({
            title: 'Information',
            message: message,
            variant: variant,
            mode: 'pester',
        });
        this.dispatchEvent(event);
    }

    //data-table excel download functionality.
    recordsToDownload = [];
    exportData() {
        this.isExport = true;
        getRecordsWithColumnsData({
            'objectName': this.objectNameSelected,
            'userId': this.currentUserId1,
            'ownerCheck': this.showOwner,
            'filters': this.filters,
            manageColumnSettings: this.columnManageSettingsApplicable,
            colFilterInfo: this.columnManageSettingsApplicable ? this.displayModalPopupColumns : {},
            isExcelExport: this.isExport
        })
            .then(async exportResult => {
                console.log('Export Result:', exportResult);
                this.isExport = false;
                this.recordsToDownload = exportResult.data;
                console.log('Records to download:', this.recordsToDownload);

                const columnHeaders = exportResult.columnsInfo[0].Column_Headers__c.split(',');
                const columnFields = exportResult.columnsInfo[0].Columns__c.split(',');
                console.log('Line number 1614 ' + columnFields);

                let columnFieldsArray = await this.getFieldTypes(columnFields);
                console.log('Line Number 1616 ', columnFieldsArray);
                // Convert columnFieldsArray (array) into columnTypes (key-value object)
                let columnTypes = columnFieldsArray.reduce((acc, fieldObj) => {
                    if (fieldObj.field && fieldObj.fieldType) {
                        acc[fieldObj.field] = fieldObj.fieldType;
                    }
                    return acc;
                }, {});

                if (!this.recordsToDownload || this.recordsToDownload.length === 0) {
                    this.showToast('No data available for export.', 'info');
                    return;
                }
                // Start CSV content with column headers
                let csvContent = columnHeaders.join(',') + '\n';
                console.log('Line Number 1624 ' + csvContent);

                // Iterate over each record to create rows in CSV
                this.recordsToDownload.forEach(record => {
                    let row = columnFields.map(field => {
                        console.log('Line Number 1626 ' + field + ' FieldType ' + columnTypes[field]);
                        let cellData;
                        if (columnTypes[field] == 'BOOLEAN') {
                            cellData = (record[field] === true) ? 'TRUE' : 'FALSE';
                        } else {
                            cellData = record[field] || '';
                        }
                        if (columnTypes[field] == 'REFERENCE') {
                            if (field.endsWith("Id")) {
                                let relatedField = field.replace("Id", "");
                                return `"${(record[relatedField]?.Name || '').toString().replace(/"/g, '""')}"`;
                            } else if (field.endsWith("__c")) {
                                let relatedField = field.replace("__c", "__r");
                                return `"${(record[relatedField]?.Name || '').toString().replace(/"/g, '""')}"`;
                            }
                        } else {
                            return `"${cellData.toString().replace(/"/g, '""')}"`;
                        }
                    }).join(',');
                    // Append each row to the CSV content
                    csvContent += row + '\n';
                });
                console.log('Generated CSV Content:', csvContent);

                // Create a Blob for the CSV download
                let blob = new Blob([csvContent], { type: 'application/octet-stream' });

                // Handle different browser compatibility for downloading
                if (navigator.msSaveBlob) {
                    navigator.msSaveBlob(blob, 'exported_data.csv');
                } else {
                    let url = URL.createObjectURL(blob);
                    let link = document.createElement('a');
                    link.href = url;
                    link.setAttribute('download', 'exported_data.csv');
                    document.body.appendChild(link);
                    link.click();
                    document.body.removeChild(link);
                    URL.revokeObjectURL(url);
                }
            })
            .catch(error => {
                this.isExport = false;
                console.error('Error during export:', error);
            });
    }
}