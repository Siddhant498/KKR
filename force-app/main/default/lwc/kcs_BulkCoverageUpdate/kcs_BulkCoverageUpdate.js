import {
    LightningElement,
    track,
    wire,
    api
} from 'lwc';
import {
    getPicklistValues,
    getObjectInfo
} from 'lightning/uiObjectInfoApi';
import {
    getRecord,
    getFieldValue
} from 'lightning/uiRecordApi';

import {
    NavigationMixin
} from 'lightning/navigation';
import {
    ShowToastEvent
} from 'lightning/platformShowToastEvent';
import { loadScript } from "lightning/platformResourceLoader";
import workbook from "@salesforce/resourceUrl/xlsx";
import AccountObj from '@salesforce/schema/Account';
import TerritoryField from '@salesforce/schema/Account.Territory__c';
import userName from '@salesforce/schema/User.Name';
import createRMsForSelectedAccounts from '@salesforce/apex/KCS_BulkCoverageController.createRMsForSelectedAccounts';
import fetchAccountTeamMembers from '@salesforce/apex/KCS_BulkCoverageController.fetchAccountTeamMembers';
import fetchAccountDetailsByRM from '@salesforce/apex/KCS_BulkCoverageController.fetchAccountDetailsByRM';
import removeAccountTeamMember from '@salesforce/apex/KCS_BulkCoverageController.removeRMsFromSelectedAccounts';

export default class Kcs_BulkCoverageUpdate extends NavigationMixin(LightningElement) {
    
    removeRM = false;
    addRM = false;
    showSpinner = false;
    showRemoveConfirmation = false;
    librariesLoaded = false;
    showRemoveRMscreen = false;
    showFirstScreen = true;
    showSecondScreen = false;
    showThirdScreen = false;
    searchcurrentRM = '';
    selectedTerritoryLabel = '';
    selectedTerritoryValue = '';
    newRMId = '';
    newRMName = '';
    removeRMId = '';
    newRMPrimRole = '';
    newRMSecRole = '';
    searchKey = '';
    searchCompany = '';
    searchRM = '';
    selectedAction = '';
    selectedRowsCount = 0;
    territoryMap = {};
    sortBy;
    sortDirection;
    sortedBy;
    sortedDirection;
    recordTypeId;
    rowNumberOffset;

    @api recordId; // to hold account team member record id

    @track selectedRows = [];
    @track selectedRowsAddRM = [];
    @track selectedCompanyIds = [];
    @track territoryOptions = [];
    @track existingTeamMemberPrimary = [];
    @track existingTeamMemberSecondary = [];
    @track existingTeamMemberPriAndSec = [];
    @track existingTeamMemberWithoutPrimary = [];
    @track exstingTeamMemberWithoutSecondary = [];
    @track accountsWithoutRM = [];
    @track companiesWithRM = [];
    @track filteredexistingTeamMemPri = [];
    @track filteredexstingTeamMemSec = [];
    @track filteredexistingTeamMemPriAndSec = [];
    @track filteredexistingTeamMemWithoutPri = [];
    @track filteredexstingTeamMemWithoutSec = [];
    @track filteredaccountsWithoutRM = [];
    @track filteredcompaniesWithRM = [];
    @track selectedRMUser = [];
    @track recordsToDisplay = [];
    @track recordsToDisplayExiPri = [];
    @track recordsToDisplayExiSec = [];
    @track recordsToDisplayExiPriAndSec = [];
    @track recordsToDisplayAddRM = [];
    @track recordsToDisplayAddRM1 = [];
    @track recordsToDisplayAddRM2 = [];
    @track withoutRMTableSelectedRow = []; 
    @track WithouPrimaryTableSelectedRow = []; 
    @track withoutSecondaryTableSelectedRow = []; 
    @track withoutRMTableSelectedRowId = []; 
    @track WithouPrimaryTableSelectedRowId = []; 
    @track withoutSecondaryTableSelectedRowId = [];                           
    @track xlsHeader = []; // store all the headers of the the tables
    @track workSheetNameList = []; // store all the sheets name of the the tables
    @track xlsData = []; // store all tables data
    @track filename = "Add RM Coverage Team Details.xlsx"; // Name of the file
    @track actionOptions = [{
            label: 'Add RM',
            value: 'addRM'
        },
        {
            label: 'Remove RM',
            value: 'removeRM'
        }
    ];

    @track ExstingcolumnsPrimary = [{
            label: 'Company Id',
            fieldName: 'companyId',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Company Name',
            fieldName: 'companyName',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Current RM',
            fieldName: 'currentRM',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Target RM Id',
            fieldName: 'TargetRMId',
            type: 'text'
        },
        {
            label: 'Target RM',
            fieldName: 'newRM',
            type: 'text',
            cellAttributes: {
                style: 'background-color: #D8BFD8; font-wiight: bold;'
            }
        },
        {
            label: 'Target Primary Role',
            fieldName: 'primaryRole',
            type: 'text',
            cellAttributes: {
                style: 'background-color: #D8BFD8; font-wiight: bold;'
            }
        },
        {
            label: 'Target Secondary Role',
            fieldName: 'secondaryRole',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Territory',
            fieldName: 'territory',
            type: 'text',
            sortable: 'true'
        },
    ]
    @track ExstingcolumnsSeconadry = [{
            label: 'Company Id',
            fieldName: 'companyId',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Company Name',
            fieldName: 'companyName',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Current RM',
            fieldName: 'currentRM',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Target RM Id',
            fieldName: 'TargetRMId',
            type: 'text'
        },
        {
            label: 'Target RM',
            fieldName: 'newRM',
            type: 'text',
            sortable: 'true', cellAttributes: {
                style: 'background-color: #D8BFD8; font-wiight: bold;'
            }
        },
        {
            label: 'Target Primary Role',
            fieldName: 'primaryRole',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Target Secondary Role',
            fieldName: 'secondaryRole',
            type: 'text',
            cellAttributes: {
                style: 'background-color: #D8BFD8; font-wiight: bold;'
            }
        },
        {
            label: 'Territory',
            fieldName: 'territory',
            type: 'text',
            sortable: 'true'
        },
    ]
    @track ExstingcolumnsPrimaryAndSeconadry = [{
            label: 'Company Id',
            fieldName: 'companyId',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Company Name',
            fieldName: 'companyName',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Current RM',
            fieldName: 'currentRM',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Target RM Id',
            fieldName: 'TargetRMId',
            type: 'text'
        },
        {
            label: 'Target RM',
            fieldName: 'newRM',
            type: 'text',
            cellAttributes: {
                style: 'background-color: #D8BFD8; font-wiight: bold;'
            }
        },
        {
            label: 'Target Primary Role',
            fieldName: 'primaryRole',
            type: 'text',
            sortable: 'true',
            cellAttributes: {
                style: 'background-color: #D8BFD8; font-wiight: bold;'
            }
        },
        {
            label: 'Target Secondary Role',
            fieldName: 'secondaryRole',
            type: 'text',
            sortable: 'true',
            cellAttributes: {
                style: 'background-color: #D8BFD8; font-wiight: bold;'
            }
        },
        {
            label: 'Territory',
            fieldName: 'territory',
            type: 'text',
            sortable: 'true'
        },
    ]

    @track columnsOnRemoveRM = [{
            label: 'Company Id',
            fieldName: 'companyId',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Company Name',
            fieldName: 'companyName',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Current RM',
            fieldName: 'currentRM',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Target RM Id',
            fieldName: 'TargetRMId',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Target RM',
            fieldName: 'rm',
            type: 'text',
            sortable: 'true',
            cellAttributes: {
                style: 'background-color: #D8BFD8; font-wiight: bold;'
            }
        },
        {
            label: 'Target RM Primary Role',
            fieldName: 'primaryRole',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Target RM Secondary Role',
            fieldName: 'secondaryRole',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Territory',
            fieldName: 'territory',
            type: 'text',
            sortable: 'true'
        },
    ]

    @track NewColumns = [{
        label: 'Company Id',
        fieldName: 'companyId',
        type: 'text',
        sortable: 'true'
        },
        {
            label: 'Company Name',
            fieldName: 'companyName',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Current RM',
            fieldName: 'currentRM',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Target RM Id',
            fieldName: 'TargetRMId',
            type: 'text'
        },
        {
            label: 'Target RM',
            fieldName: 'newRM',
            type: 'text'
        },
        {
            label: 'Target Primary Role',
            fieldName: 'primaryRole',
            type: 'text',
            cellAttributes: {
                style: 'background-color: #D8BFD8; font-wiight: bold;'
            }
        },
        {
            label: 'Target Secondary Role',
            fieldName: 'secondaryRole',
            type: 'text'
        },
        {
            label: 'Territory',
            fieldName: 'territory',
            type: 'text',
            sortable: 'true'
        },
    ]
    @track NewColumnsPri = [{
            label: 'Company Id',
            fieldName: 'companyId',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Company Name',
            fieldName: 'companyName',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Current RM',
            fieldName: 'currentRM',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Target RM Id',
            fieldName: 'TargetRMId',
            type: 'text'
        },
        {
            label: 'Target RM',
            fieldName: 'newRM',
            type: 'text'
        },
        {
            label: 'Target Primary Role',
            fieldName: 'primaryRole',
            type: 'text',
            cellAttributes: {
                style: 'background-color: #D8BFD8; font-wiight: bold;'
            }
        },
        {
            label: 'Target Secondary Role',
            fieldName: 'secondaryRole',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Territory',
            fieldName: 'territory',
            type: 'text',
            sortable: 'true'
        },
    ]

    @track NewColumnsSec = [{
            label: 'Company Id',
            fieldName: 'companyId',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Company Name',
            fieldName: 'companyName',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Current RM',
            fieldName: 'currentRM',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Target RM Id',
            fieldName: 'TargetRMId',
            type: 'text'
        },
        {
            label: 'Target RM',
            fieldName: 'newRM',
            type: 'text'
        },
        {
            label: 'Target Primary Role',
            fieldName: 'primaryRole',
            type: 'text',
            sortable: 'true'
        },
        {
            label: 'Target Secondary Role',
            fieldName: 'secondaryRole',
            type: 'text',
            cellAttributes: {
                style: 'background-color: #D8BFD8; font-wiight: bold;'
            }
        },
        {
            label: 'Territory',
            fieldName: 'territory',
            type: 'text',
            sortable: 'true'
        },
    ]

    @wire(getObjectInfo, {
        objectApiName: AccountObj
    })
    accObjInfo({data,error}){
        if(data){ 
            this.recordTypeId = Object.values(data.recordTypeInfos).find(item => item.name === 'CKA').recordTypeId;
        }
    }

    @wire(getPicklistValues, {
        recordTypeId: '$recordTypeId',
        fieldApiName: TerritoryField
    })
    wiredTerritories({
        data,
        error
    }) {
        if (data) {
            this.territoryOptions = [{
                label: 'None',
                value: ''
            }, ...data.values.map(terriItem => {
                this.territoryMap[terriItem.value] = terriItem.label;
                return {
                    label: terriItem.label,
                    value: terriItem.value
                };
            })];
        } else if (error) {
            console.error('error ---', error);
        }
    }

    @wire(getRecord, {
        recordId: '$newRMId',
        fields: userName
    })
    fetchRMName({
        data,
        error
    }) {
        if (data) {
            this.newRMName = getFieldValue(data, userName);
        } else if (error) {
            console.error(error);
        }
    }

    fetchAccountDetails() {
        let inputParams = {
            userId: this.newRMId,
            userPrimaryRole: this.newRMPrimRole,
            userSecondaryRole: '',
        };
        fetchAccountTeamMembers({
            inputs: JSON.stringify(inputParams)
        }).then(result => {
            this.xlsHeader = [];
	        this.workSheetNameList = [];
	        this.xlsData = [];
        
            this.existingTeamMemberPrimary = this.prepareTeamMemberData(result.teamMembersWithPrimaryRole, false, false, false, false);
            this.filteredexistingTeamMemPri = [...this.existingTeamMemberPrimary];
            this.xlsFormatter(this.existingTeamMemberPrimary, "Existing Coverage (Primary)", this.ExstingcolumnsPrimary);

            this.existingTeamMemberSecondary = this.prepareTeamMemberData(result.teamMembersWithSecondaryRole, false, false, false, false);
            this.filteredexstingTeamMemSec = [...this.existingTeamMemberSecondary];
            this.xlsFormatter(this.existingTeamMemberSecondary, "Existing Coverage (Secondary)", this.ExstingcolumnsSeconadry);
            
            this.existingTeamMemberPriAndSec = this.prepareTeamMemberData(result.teamMembersWithPrimaryAndSecondaryRole, false, false, false, false);
            this.filteredexistingTeamMemPriAndSec = [...this.existingTeamMemberPriAndSec];
            this.xlsFormatter(this.existingTeamMemberPriAndSec, "Existing Coverage (Full)", this.ExstingcolumnsPrimaryAndSeconadry);

            this.accountsWithoutRM = result.accountsWithoutRM.map(record => {
                return {
                    Id: record.Id,
                    companyId : record.Id,
                    currentRM: record.Relationship_Manager__c,
                    newRM: this.newRMName,
                    TargetRMId : this.newRMId,
                    primaryRole: this.newRMPrimRole,
                    secondaryRole: record.KCS_Secondary_Role__c,
                    companyName: record.Name,
                    territory: record.Territory__c

                };
            });
            this.filteredaccountsWithoutRM = [...this.accountsWithoutRM];
            this.xlsFormatter(this.accountsWithoutRM, "Target Coverage (New)", this.NewColumns);

            this.existingTeamMemberWithoutPrimary = this.prepareTeamMemberData(result.teamMembersWithoutPrimaryRole, true, false, true, true);
            this.filteredexistingTeamMemWithoutPri = [...this.existingTeamMemberWithoutPrimary];
            this.xlsFormatter(this.existingTeamMemberWithoutPrimary, "Target Coverage (Primary)", this.NewColumnsPri);

            this.exstingTeamMemberWithoutSecondary = this.prepareTeamMemberData(result.teamMembersWithoutSecondaryRole, false, true, false, true);
            this.filteredexstingTeamMemWithoutSec = [...this.exstingTeamMemberWithoutSecondary];
            this.xlsFormatter(this.exstingTeamMemberWithoutSecondary, "Target Coverage (Secondary)", this.NewColumnsSec);
            this.showSpinner = false;

            this.updateTablePagination("withoutRMTable",this.filteredaccountsWithoutRM,true);
            this.updateTablePagination("withoutPriTable",this.filteredexistingTeamMemWithoutPri,true);
            this.updateTablePagination("withoutSecTable",this.filteredexstingTeamMemWithoutSec,true);
            this.updateTablePagination("exiPriTable",this.filteredexistingTeamMemPri,true);
            this.updateTablePagination("exiSecTable",this.filteredexstingTeamMemSec,true);
            this.updateTablePagination("exiPriAndSecTable",this.filteredexistingTeamMemPriAndSec,true);

        }).catch(error => {
            console.error('error ---', error);
        });

    }

    prepareTeamMemberData(dataList, useInputValuesPri, useInputValuesSec, overrideSecondary, addAccountAndUserId){
        let mappedData = []; 
        if(dataList){
            mappedData = dataList.map(record => {
            let primary = useInputValuesPri ? this.newRMPrimRole : record.TeamMemberRole;
            let secondary;
            if(overrideSecondary){
                secondary = record.TeamMemberRole;
            } else {
                secondary = useInputValuesSec ? this.newRMPrimRole : record.KCS_Secondary_Role__c
            }
            let mappedRecord = {
                Id: record.Id,
                companyId : record.AccountId,
                currentRM: record.Account.Relationship_Manager__c,
                newRM: this.newRMName,
                TargetRMId : this.newRMId,
                primaryRole: primary,
                secondaryRole: secondary,
                companyName: record.Account.Name,
                territory: record.Account.Territory__c
            };
            if(addAccountAndUserId){
                mappedRecord.AccountId = record.AccountId;
                mappedRecord.UserId = this.newRMId;
            }
            return mappedRecord;
        });
    }
       return mappedData ; 
    }

    updateTablePagination(dataId, records, setTotalRecords){
        const table = this.template.querySelector(`[data-id ="${dataId}"]`);
        if(table){
            table.records = records;
            if(setTotalRecords){
                table.totalRecords = records.length;
            } 
            table.loadAllDetails();
        }
    }

    handleChange(event) {
        const fieldvalue = event.target.value;
        const fieldname = event.target.dataset.name;
        if (fieldname === 'newRM') {
            this.newRMId = fieldvalue;
        } else if (fieldname === 'newPriRole') {
            this.newRMPrimRole = fieldvalue;
        } else if (fieldname === 'newSecondaryRole') {
            this.newRMSecRole = fieldvalue;
        } else if (fieldname === 'removeRM') {
            this.removeRMId = fieldvalue;
        }
    }

    handleActionChange(event) {
        this.actionError = '';
        this.selectedAction = event.target.value;
        if (this.selectedAction === 'removeRM') {
            this.addRM = false;
            this.removeRM = true;

        } else if (this.selectedAction === 'addRM') {
            this.removeRM = false;
            this.addRM = true;
        }
    }

    handleCompanyChangeAddRM(event) {
        this.searchCompany = event.target.value.toLowerCase();
        this.applyFiltersForAddRM();
    }

    handleCurrentRMChangeAddRM(event) {
        this.searchRM = event.target.value.toLowerCase();
        this.applyFiltersForAddRM();
    }

    handleTerritoryChangeAddRM(event) {
        this.showSpinner = true;
        this.selectedTerritoryValue = event.target.value;
        this.selectedTerritoryLabel = this.territoryMap[this.selectedTerritoryValue] || '';
        this.applyFiltersForAddRM();
    }

    filterRecords(list){
        return list.filter(record => {
          const matchAccName = this.searchCompany ? (record.companyName ? record.companyName.toLowerCase().includes(this.searchCompany) : false) : true;
            const matchTer = this.selectedTerritoryLabel ? record.territory === this.selectedTerritoryLabel : true;
            const matchCurrrentRM = this.searchRM ? (record.currentRM ? record.currentRM.toLowerCase().includes(this.searchRM) : false) : true;
            return matchAccName && matchTer && matchCurrrentRM;
        });
    }

    applyFiltersForAddRM() {
  
        this.filteredexistingTeamMemPri = this.filterRecords(this.existingTeamMemberPrimary);
        this.filteredexstingTeamMemSec = this.filterRecords(this.existingTeamMemberSecondary);
        this.filteredexistingTeamMemPriAndSec = this.filterRecords(this.existingTeamMemberPriAndSec);
        this.filteredexistingTeamMemWithoutPri = this.filterRecords(this.existingTeamMemberWithoutPrimary);
        this.filteredexstingTeamMemWithoutSec = this.filterRecords(this.exstingTeamMemberWithoutSecondary);
        this.filteredaccountsWithoutRM = this.filterRecords(this.accountsWithoutRM);
        
        this.updateTablePagination("withoutRMTable",this.filteredaccountsWithoutRM,true);
        this.updateTablePagination("withoutPriTable",this.filteredexistingTeamMemWithoutPri,true);
        this.updateTablePagination("withoutSecTable",this.filteredexstingTeamMemWithoutSec,true);
        this.updateTablePagination("exiPriTable",this.filteredexistingTeamMemPri,true);
        this.updateTablePagination("exiSecTable",this.filteredexstingTeamMemSec,true);
        this.updateTablePagination("exiPriAndSecTable",this.filteredexistingTeamMemPriAndSec,true);
        this.showSpinner = false;  
    }
    
    handleSelectedAccount(event){
        let updatedItemsSet = new Set();
        
        if(event.detail.config.action == 'selectAllRows') {
            this.withoutRMTableSelectedRowId = [];
            this.filteredaccountsWithoutRM.map((ele) => {
                this.withoutRMTableSelectedRowId.push(ele.Id);
            });
        } else if(event.detail.config.action == 'deselectAllRows') {
            this.withoutRMTableSelectedRowId = [];
        }
        // List of selected items we maintain.
        let selectedItemsSet = new Set(this.withoutRMTableSelectedRowId);
        // List of items currently loaded for the current view.
        let loadedItemsSet = new Set();
        this.recordsToDisplayAddRM.map((ele) => {
            loadedItemsSet.add(ele.Id);
        });
        if (event.detail.selectedRows) {
            event.detail.selectedRows.map((ele) => {
                updatedItemsSet.add(ele.Id);
            });
            // Add any new items to the selectedRows list
            updatedItemsSet.forEach((id) => {
                if (!selectedItemsSet.has(id)) {
                    selectedItemsSet.add(id);
                }
            });
        }
        loadedItemsSet.forEach((id) => {
            if (selectedItemsSet.has(id) && !updatedItemsSet.has(id)) {
                // Remove any items that were unselected.
                selectedItemsSet.delete(id);
            }
        });
        this.withoutRMTableSelectedRowId = [...selectedItemsSet];
        this.withoutRMTableSelectedRow = this.filteredaccountsWithoutRM.filter(row => 
            this.withoutRMTableSelectedRowId.includes(row.Id)
        );
    }

    handleSelectedPrimaryRole(event){
        let updatedItemsSet = new Set();
        if(event.detail.config.action == 'selectAllRows') {
            this.WithouPrimaryTableSelectedRowId = [];
            this.filteredexistingTeamMemWithoutPri.map((ele) => {
                this.WithouPrimaryTableSelectedRowId.push(ele.Id);
            });
        } else if(event.detail.config.action == 'deselectAllRows') {
            this.WithouPrimaryTableSelectedRowId = [];
        }
        // List of selected items we maintain.
        let selectedItemsSet = new Set(this.WithouPrimaryTableSelectedRowId);
        // List of items currently loaded for the current view.
        let loadedItemsSet = new Set();
        this.recordsToDisplayAddRM1.map((ele) => {
            loadedItemsSet.add(ele.Id);
        });
        if (event.detail.selectedRows) {
            event.detail.selectedRows.map((ele) => {
                updatedItemsSet.add(ele.Id);
            });
            // Add any new items to the selectedRows list
            updatedItemsSet.forEach((id) => {
                if (!selectedItemsSet.has(id)) {
                    selectedItemsSet.add(id);
                }
            });
        }
        loadedItemsSet.forEach((id) => {
            if (selectedItemsSet.has(id) && !updatedItemsSet.has(id)) {
                // Remove any items that were unselected.
                selectedItemsSet.delete(id);
            }
        });
        this.WithouPrimaryTableSelectedRowId = [...selectedItemsSet];
         this.WithouPrimaryTableSelectedRow = this.filteredexistingTeamMemWithoutPri.filter(row => 
             this.WithouPrimaryTableSelectedRowId.includes(row.Id)
         );
    }

    handleSelectedSecondaryRole(event){
       let updatedItemsSet = new Set();
       if(event.detail.config.action == 'selectAllRows') {
        this.withoutSecondaryTableSelectedRowId = [];
        this.filteredexstingTeamMemWithoutSec.map((ele) => {
            this.withoutSecondaryTableSelectedRowId.push(ele.Id);
        });
        }   else if(event.detail.config.action == 'deselectAllRows') {
        this.withoutSecondaryTableSelectedRowId = [];
        }
        // List of selected items we maintain.
        let selectedItemsSet = new Set(this.withoutSecondaryTableSelectedRowId);
        // List of items currently loaded for the current view.
        let loadedItemsSet = new Set();
        this.recordsToDisplayAddRM2.map((ele) => {
           loadedItemsSet.add(ele.Id);
        });
        if (event.detail.selectedRows) {
            event.detail.selectedRows.map((ele) => {
               updatedItemsSet.add(ele.Id);
           });
           // Add any new items to the selectedRows list
            updatedItemsSet.forEach((id) => {
                if (!selectedItemsSet.has(id)) {
                   selectedItemsSet.add(id);
                }
           });
        }
        loadedItemsSet.forEach((id) => {
            if (selectedItemsSet.has(id) && !updatedItemsSet.has(id)) {
               // Remove any items that were unselected.
               selectedItemsSet.delete(id);
           }
        });
        this.withoutSecondaryTableSelectedRowId = [...selectedItemsSet];
        this.withoutSecondaryTableSelectedRow = this.filteredexstingTeamMemWithoutSec.filter(row => 
           this.withoutSecondaryTableSelectedRowId.includes(row.Id)
        );
    }

    handleCancel() {
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'Account',
                actionName: 'list'
            },
            state: {
                filterName: 'Recent'
            }
        });
    }

    handlePrevious() {
        this.showFirstScreen = true;
        this.showSecondScreen = false;
        this.showRemoveRMscreen = false;
    }

    handleNext() {
        if (this.addRM == false && this.removeRM == false) {
            this.showToast('Error', 'Please select one action to perform.', 'error');
            return;
        }

        if (this.addRM && (!this.newRMId || !this.newRMPrimRole)) {
            this.showToast('Error', 'Please enter all the required fields', 'error');
            return;
        }

        if (this.removeRM && (!this.removeRMId)) {
            this.showToast('Error', 'Please select RM', 'error');
            return;
        }

        if (this.addRM) {
            this.showSpinner = true;
            this.fetchAccountDetails();
            this.showSecondScreen = true;
            this.showFirstScreen = false;
        }

         // For Remove RM functionality 
        if (this.removeRM) {
            this.showSpinner = true;
            this.searchKey = '';
            this.searchcurrentRM = '';
            this.selectedTerritoryValue = '';
            this.fetchDetailsToRemvoeRM();
        }
    }

    // For Remove RM functionality 
    fetchDetailsToRemvoeRM() {
        fetchAccountDetailsByRM({
            rmUserId: this.removeRMId,
            territory: this.selectedTerritoryValue,
            companyId: this.selectedCompany,
            institutionType: this.selectedInstitutionType
        }).then(result => {
            this.showRemoveRMscreen = true;
            this.showFirstScreen = false;
            this.companiesWithRM = result.map(record => {
                return {
                    // ...record,
                    Id: record.Id,
                    rm: (record.UserId == this.removeRMId ? record.User.Name : ''),
                    currentRM: record.Account.Relationship_Manager__c,
                    companyName: record.Account.Name,
                    companyId: record.AccountId,
                    TargetRMId : record.UserId,
                    primaryRole: record.TeamMemberRole,
                    secondaryRole: record.KCS_Secondary_Role__c,
                    territory: record.Account.Territory__c,
                    institutionType: record.Account.CPGC_Institution_Type__c

                };
            });

            this.filteredcompaniesWithRM = [...this.companiesWithRM];
            this.showSpinner = false;
            let paginationComp = this.template.querySelector("c-k-c-s_-paginator");
            if (paginationComp) {
                this.template.querySelector("c-k-c-s_-paginator").records = this.filteredcompaniesWithRM;
                this.template.querySelector("c-k-c-s_-paginator").totalRecords = this.filteredcompaniesWithRM.length;
                this.template.querySelector("c-k-c-s_-paginator").loadAllDetails();
            }
        }).catch(error => {
            console.error('error ---', error);
        });
    }

     // For Remove RM functionality 
    handleTerritoryChangeRM(event) {
        this.showSpinner = true;
        this.selectedTerritoryValue = event.target.value;
        this.selectedTerritoryLabel = this.territoryMap[this.selectedTerritoryValue] || '';
        this.applyFilters();
    }

     // For Remove RM functionality 
    handleCompanyChange(event) {
        this.searchKey = event.target.value;
        this.applyFilters();
    }
    
     // For Remove RM functionality 
    handleCurrentRMChange(event) {
        this.searchcurrentRM = event.target.value;
        this.applyFilters();
    }

     // For Remove RM functionality 
    applyFilters() {
        this.filteredcompaniesWithRM = this.companiesWithRM.filter(record => {
            const matchAccName = this.searchKey ? record.companyName.toLowerCase().includes(this.searchKey.toLowerCase()) : true;
            const matchTer = this.selectedTerritoryLabel ? record.territory === this.selectedTerritoryLabel : true;
            const matchCurrentRM = this.searchcurrentRM ? (record.currentRM ? record.currentRM.toLowerCase().includes(this.searchcurrentRM.toLowerCase()) : false) : true;
            return matchAccName && matchTer && matchCurrentRM;
        });
        let paginationComp = this.template.querySelector("c-k-c-s_-paginator");
        if (paginationComp) {
            this.template.querySelector("c-k-c-s_-paginator").records = this.filteredcompaniesWithRM;
            this.template.querySelector("c-k-c-s_-paginator").totalRecords = this.filteredcompaniesWithRM.length;
            this.template.querySelector("c-k-c-s_-paginator").loadAllDetails();
        }
        this.showSpinner = false;
    }
    handleSave() {
      let insertAccTeamMembers = this.withoutRMTableSelectedRow.map(record => ({
            AccountId: record.Id,
            UserId: this.newRMId,
            TeamMemberRole:record.primaryRole
      }));

      let UpdateAccTeamMembers = [...this.WithouPrimaryTableSelectedRow, ...this.withoutSecondaryTableSelectedRow].map(member => ({
          AccountId: member.AccountId,
            UserId: member.UserId,
            TeamMemberRole:member.primaryRole,
            KCS_Secondary_Role__c:member.secondaryRole

      }));
      this.selectedRowsAddRM = [...insertAccTeamMembers, ...UpdateAccTeamMembers];
        if (this.selectedRowsAddRM.length > 0) {
            this.selectedRowsCount = this.selectedRowsAddRM.length;
            this.showThirdScreen = true;
           
        } else {
            this.showToast('Error', 'Please select at least one record to update.', 'error');
        }
        
    }

    handleConfirmAddRM() {
        const parsedata = JSON.parse(JSON.stringify(this.selectedRowsAddRM));
        createRMsForSelectedAccounts({
            members : parsedata
        }).then(result => {
            this.showToast('Success', 'Your coverage update is currently being processed. You will receive an email once it is complete.', 'success');
            this.showSecondScreen = false;
            this.showThirdScreen = false;
            this.newRMId = '';
            this.newRMPrimRole = '';
            this.withoutRMTableSelectedRowId = [];
			this.WithouPrimaryTableSelectedRowId = [];
			this.withoutSecondaryTableSelectedRowId = [];
            this.showFirstScreen = true;
        }).catch(error => {
            console.log(' !!! Error ::: ' + JSON.stringify(error));
        });
    }

    handleNoAddRM(){
    this.showThirdScreen = false;
    }

    showToast(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(evt);
    }

    handleRemoveLogic() {
        if (this.selectedCompanyIds.length > 0) {
            this.showRemoveConfirmation = true;
        } else {
            this.showToast('Error', 'Please select at least one record to remove.', 'error');
        }
    }

    handleRemoveConfirm() {
        removeAccountTeamMember({
            selectedAccountTeamMemIds: this.selectedCompanyIds
        }).then(result => {
            this.showToast('Success', 'Your coverage update is currently being processed. You will receive an email once it is complete.', 'success');
            this.showRemoveConfirmation = false;
            this.showRemoveRMscreen = false;
            this.removeRMId = '';
            this.selectedCompanyIds = [];
            this.showFirstScreen = true;
        }).catch(error => {
            console.log(' !!! Error ::: ' + JSON.stringify(error));
        });
    }

    handleNo() {
        this.showRemoveConfirmation = false;
    }

    handleSelectedRows(event) {
        let updatedItemsSet = new Set();

        if(event.detail.config.action == 'selectAllRows') {
            this.selectedCompanyIds = [];
            this.filteredcompaniesWithRM.map((ele) => {
                this.selectedCompanyIds.push(ele.Id);
            });
        } else if(event.detail.config.action == 'deselectAllRows') {
            this.selectedCompanyIds = [];
        }

        // List of selected items we maintain.
        let selectedItemsSet = new Set(this.selectedCompanyIds);
        // List of items currently loaded for the current view.
        let loadedItemsSet = new Set();
        this.recordsToDisplay.map((ele) => {
            loadedItemsSet.add(ele.Id);
        });
        if (event.detail.selectedRows) {
            event.detail.selectedRows.map((ele) => {
                updatedItemsSet.add(ele.Id);
            });
            // Add any new items to the selectedRows list
            updatedItemsSet.forEach((id) => {
                if (!selectedItemsSet.has(id)) {
                    selectedItemsSet.add(id);
                }
            });
        }
        loadedItemsSet.forEach((id) => {
            if (selectedItemsSet.has(id) && !updatedItemsSet.has(id)) {
                // Remove any items that were unselected.
                selectedItemsSet.delete(id);
            }
        });
        this.selectedCompanyIds = [...selectedItemsSet];
    }

     // For Remove RM functionality 
    handleExportExcel() {
        // Prepare Remove RM AccountTeamMembers data
        const removeRMdata = [
            ['Company Id','Company Name', 'Current RM', 'Target RM Id' ,'Target RM', 'Target RM Primary Role', 'Target RM Secondary Role', 'Territory'],
            ...this.companiesWithRM.map(accTeamMember => {
                return [
                    `"${accTeamMember.companyId}"`,
                    `"${accTeamMember.companyName}"`, // Wrap company name within double quotes
                    `"${accTeamMember.currentRM}"`,
                    `"${accTeamMember.TargetRMId}"`,
                    `"${accTeamMember.rm}"`,
                    `"${accTeamMember.primaryRole !== undefined ? accTeamMember.primaryRole : ''}"`,
                    `"${accTeamMember.secondaryRole !== undefined ? accTeamMember.secondaryRole : ''}"`,
                    `"${accTeamMember.territory !== undefined ? accTeamMember.territory : ''}"`
                ];
            })
        ];

        // Convert data to CSV format
        const csvData = removeRMdata.map(row => row.join(',')).join('\n');

        // Create a data URI for the CSV content
        const csvURI = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csvData);

        // Create a download link and trigger download
        const a = document.createElement('a');
        a.href = csvURI;
        a.download = 'Remove RM AccountTeamMembers.csv';
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
    }

     // For Remove RM functionality 
    doSorting(event) {
        this.sortBy = event.detail.fieldName;
        this.sortDirection = event.detail.sortDirection;
        this.sortData(this.sortBy, this.sortDirection);
    }

     // For Remove RM functionality 
    sortData(fieldname, direction) {
        let parseData = JSON.parse(JSON.stringify(this.companiesWithRM));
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
        this.companiesWithRM = parseData;
        this.filteredcompaniesWithRM = parseData;
         this.template.querySelector("c-k-c-s_-paginator").records = this.filteredcompaniesWithRM;
         this.template.querySelector("c-k-c-s_-paginator").loadAllDetails();
    }

     // For Remove RM functionality 
    //Capture the event fired from the paginator component
    handlePaginatorChange(event) {
        this.recordsToDisplay = event.detail.tableData;
        if (this.recordsToDisplay && this.recordsToDisplay.length > 0) {
            this.rowNumberOffset = this.recordsToDisplay[0].rowNumber - 1;
        }
        this.selectedCompanyIds = event.detail.selectedRowIds;
    }
  
    handlePaginatorChangeExiPri(event){
        this.recordsToDisplayExiPri  = event.detail.tableData;
        if (this.recordsToDisplayExiPri && this.recordsToDisplayExiPri.length > 0) {
            this.rowNumberOffset = this.recordsToDisplayExiPri[0].rowNumber - 1;
        }
    }
 
    handlePaginatorChangeExiSec(event){
        this.recordsToDisplayExiSec  = event.detail.tableData;
        if (this.recordsToDisplayExiSec && this.recordsToDisplayExiSec.length > 0) {
            this.rowNumberOffset = this.recordsToDisplayExiSec[0].rowNumber - 1;
        }
    }
    
    handlePaginatorChangeExiPriAndSec(event){
        this.recordsToDisplayExiPriAndSec  = event.detail.tableData;
        if (this.recordsToDisplayExiPriAndSec && this.recordsToDisplayExiPriAndSec.length > 0) {
            this.rowNumberOffset = this.recordsToDisplayExiPriAndSec[0].rowNumber - 1;
        }
    }
    
    handlePaginatorChangeAddRM(event){
        this.recordsToDisplayAddRM = event.detail.tableData;

        if (this.recordsToDisplayAddRM && this.recordsToDisplayAddRM.length > 0) {
            this.rowNumberOffset = this.recordsToDisplayAddRM[0].rowNumber - 1;
        }
        this.withoutRMTableSelectedRowId = event.detail.selectedRowIds;
    }

    handlePaginatorChangeAddRM1(event){
        this.recordsToDisplayAddRM1 = event.detail.tableData;
        if (this.recordsToDisplayAddRM1 && this.recordsToDisplayAddRM1.length > 0) {
            this.rowNumberOffset = this.recordsToDisplayAddRM1[0].rowNumber - 1;
        }
        this.WithouPrimaryTableSelectedRowId = event.detail.selectedRowIds;
    }

    handlePaginatorChangeAddRM2(event){
        this.recordsToDisplayAddRM2 = event.detail.tableData;
        if (this.recordsToDisplayAddRM2 && this.recordsToDisplayAddRM2.length > 0) {
            this.rowNumberOffset = this.recordsToDisplayAddRM2[0].rowNumber - 1;
        }
        this.withoutSecondaryTableSelectedRowId = event.detail.selectedRowIds;
    }

    handleSort(event) {
        const dataTableId = event.target.dataset.id;
        this.sortedBy = event.detail.fieldName;
        this.sortedDirection = event.detail.sortDirection;
        this.sortedData(dataTableId, this.sortedBy, this.sortedDirection);
    }

    sortedData(dataTableId, fieldname, direction) {
        let parseData;
        if (dataTableId === 'exeTeamMemPri') {
            parseData = JSON.parse(JSON.stringify(this.filteredexistingTeamMemPri));
        } else if (dataTableId === 'exeTeamMemSec') {
            parseData = JSON.parse(JSON.stringify(this.filteredexstingTeamMemSec));
            
         } else if (dataTableId === 'exeTeamMemPriAndSec') {
            parseData = JSON.parse(JSON.stringify(this.filteredexistingTeamMemPriAndSec));
            
         } else if (dataTableId === 'accWithoutRM') {
            parseData = JSON.parse(JSON.stringify(this.filteredaccountsWithoutRM));
           
        } else if (dataTableId === 'exeTeamMemWithoutPri') {
            parseData = JSON.parse(JSON.stringify(this.filteredexistingTeamMemWithoutPri));

        } else if (dataTableId === 'exeTeamMemWithoutSec') {
            parseData = JSON.parse(JSON.stringify(this.filteredexstingTeamMemWithoutSec));
        }

        let keyValue = (a) => {
            return a[fieldname] ? a[fieldname] : '';
        };

        parseData.sort((a, b) => {
            let valueA = keyValue(a).toString().toLowerCase();
            let valueB = keyValue(b).toString().toLowerCase();

            return direction === 'asc' ? (valueA > valueB ? 1 : -1) : (valueA < valueB ? 1 : -1);
        });
        if (dataTableId === 'exeTeamMemPri') {
            this.filteredexistingTeamMemPri = [...parseData];
        } else if (dataTableId === 'exeTeamMemSec') {
            this.filteredexstingTeamMemSec = [...parseData];
        } else if (dataTableId === 'exeTeamMemPriAndSec') {
            this.filteredexistingTeamMemPriAndSec = [...parseData];
        } else if (dataTableId === 'accWithoutRM') {
            this.filteredaccountsWithoutRM = parseData;
        } else if (dataTableId === 'exeTeamMemWithoutPri') {
            this.filteredexistingTeamMemWithoutPri = parseData;
        } else if (dataTableId === 'exeTeamMemWithoutSec') {
            this.filteredexstingTeamMemWithoutSec = parseData;
        }

        this.updateTablePagination("withoutRMTable",this.filteredaccountsWithoutRM,false);
        this.updateTablePagination("withoutPriTable",this.filteredexistingTeamMemWithoutPri,false);
        this.updateTablePagination("withoutSecTable",this.filteredexstingTeamMemWithoutSec,false);
        this.updateTablePagination("exiPriTable",this.filteredexistingTeamMemPri,false);
        this.updateTablePagination("exiSecTable",this.filteredexstingTeamMemSec,false);
        this.updateTablePagination("exiPriAndSecTable",this.filteredexistingTeamMemPriAndSec,false);
    }

    renderedCallback() {
        if (this.librariesLoaded) return;
        this.librariesLoaded = true;
        Promise.all([loadScript(this, workbook + "/xlsx/xlsx.full.min.js")])
        .then(() => {
            console.log("success");
        })
        .catch(error => {
            console.log("failure");
        });
    }
    
    // formating the data to send as input to  xlsxMain component
    xlsFormatter(data, sheetName, columns) {
        let Header =  columns.map(col => col.label);
        let fieldKeys = columns.map(col => col.fieldName);
        this.xlsHeader.push(Header);
        this.workSheetNameList.push(sheetName);
        if(data.length > 0){
            const filterdData = data.map(row => {
                let newRow = {};
                fieldKeys.forEach(key => {
                    newRow[key] = row[key];
                });
                return newRow;
            }) ;
            this.xlsData.push(filterdData);
        } else {
            this.xlsData.push([]);
        }
    }

    handleExportExcelAddRM() {
        const XLSX = window.XLSX;
        let xlData = this.xlsData;
        let xlHeader = this.xlsHeader;
        let ws_name = this.workSheetNameList;
        let createXLSLFormatObj = Array(xlData.length).fill([]);
    
        /* form header list */
        xlHeader.forEach((item, index) => createXLSLFormatObj[index] = [item])
    
        /* form data key list */
        xlData.forEach((item, selectedRowIndex)=> {
            if(!item || item.length === 0){
                return;
            }
              let xlsRowKey = Object.keys(item[0]);
              item.forEach((value, index) => {
                  var innerRowData = [];
                  xlsRowKey.forEach(item=>{
                      innerRowData.push(value[item]);
                  })
                  createXLSLFormatObj[selectedRowIndex].push(innerRowData);
              })
    
          });
        /* creating new Excel */
        var wb = XLSX.utils.book_new();
    
        /* creating new worksheet */
        var ws = Array(createXLSLFormatObj.length).fill([]);
        for (let i = 0; i < ws.length; i++) {
          /* converting data to excel format and puhing to worksheet */
          let data = XLSX.utils.aoa_to_sheet(createXLSLFormatObj[i]);
          ws[i] = [...ws[i], data];
    
          /* Add worksheet to Excel */
          XLSX.utils.book_append_sheet(wb, ws[i][0], ws_name[i]);
        }
    
        /* Write Excel and Download */
        XLSX.writeFile(wb, this.filename);
    }
}