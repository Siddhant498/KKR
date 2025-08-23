import { LightningElement, wire, track, api } from 'lwc';
import getlwcconfigs from '@salesforce/apex/KCSLWCogfigctrl.getconfigs';
import getLWCdata from '@salesforce/apex/GWS_LWCConfigcontroller.getLwcdata';
import FORM_FACTOR from '@salesforce/client/formFactor';



export default class Gws_LWCConfigComponet extends LightningElement {

       
        @track trades = [];
        @track columns = [];
        @api recordId;
        @api recId;
        @track LWCtitle;
        isMobileflag=false;//to be changed
        //Trades Under Account
        @api LWCConfigName;
        @track LWCConfigs=[];
        @track filtersVisible = false;
        @track filterConfig = [];
        @track tradesdatatable = [];
        @track filteredTradesData = [];
        @track sortedBy;
        @track dynamicFilters = {};
        @track sortedDirection = 'asc';
        @track  mobilecolumns = [];
        // @track isMobileflag=true;
       
        @track currentPage = 1;
        @track processedData = [];
        @track pageSize = 10; // Default, will be set from config
        @track totalPages = 1;
        @track pageSizeOptions = [];
        /* @track pageSizeOptions = [
            { label: '10', value: 10 },
            { label: '20', value: 20 },
            { label: '30', value: 30 },
            { label: '50', value: 50 },
            { label: '100', value: 100 }
        ]; */
        @track isLoading = false;
        @track chunkSize = 5000; // Default, will be set from metadata if available

    
        //return FORM_FACTOR === 'Small';
        get isMobile() {
            return true;
           // return FORM_FACTOR === 'Small';
        }
 
    
    
    //plus4300to get the lwcconfigs
        @wire(getlwcconfigs, { lwcconfigname: '$LWCConfigName' })
        wiredLWCConfigs({ error, data }) {
            if (data) {
                this.LWCConfigs = data;
                if (data.columns) {
                    let col = data.columns;
                    if (typeof col === 'string') {
                     
                            col = JSON.parse(col);
                                      }
                    this.columns = col;
                }
                if (data.query) {
                    this.query = data.query;
                }
                 if (data.title) {
                    this.LWCtitle = data.title;
                }
                if (data.pageSize) {
               
                this.pageSize = parseInt(data.pageSize, 10);
                console.log('Page Size:', this.pageSize);
                }
               
                if (data.pageSizeOptions) {
                         this.pageSizeOptions = JSON.parse(data.pageSizeOptions);
 
                    console.log('Page Size Options:', this.pageSizeOptions);
                }
                if (data.chunkSize) {
                    this.chunkSize = parseInt(data.chunkSize, 10);
                    console.log('Chunk Size:', this.chunkSize);
                }
          
                if (data.filters) {
                    try {
                        // Add type flags for template usage
                        this.filterConfig = JSON.parse(data.filters).map(f => ({
                            ...f,
                            typeIsDate: f.type === 'date',
                            typeIsNumber: f.type === 'number',
                            typeIsPicklist: f.type === 'picklist'
                        }));
                        this.dynamicFilters = {};
                        this.filterConfig.forEach(f => {
                            this.dynamicFilters[f.fieldName] = '';
                        });
                    } catch (e) {
                        this.filterConfig = [];
                    }
                }
            
               
                // Now configs are loaded, start loading trades
                this.loadAllTrades();


            } else if (error) {
                console.error(error);
            }
        }
    
       // @api recordId; // Accept record Ids (array or string)
    
    
        get Params() {
            // Build params object for Apex
            let params = {};
            if (this.recordId) {
                params.LWCRecId = this.recordId;
            }
        
            return params;
        }
    //plus4300to get the data from controller
loadAllTrades(lastId = null, allTrades = []) {
    this.isLoading = true;
        getLWCdata({
            lwcconfigname: this.LWCConfigName,
            params: this.Params,
            lastId: lastId,
            limitSize: this.chunkSize
        })
        .then(data => {
            allTrades = allTrades.concat(data);
           // console.log('Trades data received after:', JSON.stringify(this.allTrades));
            console.log('data.length ', JSON.stringify(data.length ));
            if (data.length === this.chunkSize) {
                // More records to fetch, get next chunk
                const nextLastId = data[data.length - 1].Id;
                this.loadAllTrades(nextLastId, allTrades);

            } else {
        
                //         this.tradesdatatable = [...this.trades];
                //         this.filteredTradesData = [...this.trades]; // Ensure filteredTradesData is set on load
                //         this.currentPage = 1; // Reset to first page
                //         this.setDataforapplyfilter();//method to add data to  filters
                //         this.updatePagination();
                // All records loaded

                this.trades = allTrades;
                this.formatdata(this.columns, allTrades);

                this.filteredTradesData = [...this.trades];
                this.tradesdatatable = [...this.trades];
                this.isLoading = false;
                this.currentPage = 1;
                this.setDataforapplyfilter();//method to add data to  filters
                this.updatePagination();
              //  console.log('Trades data received after:', JSON.stringify(this.trades));
              //  console.log('dynamicFilters:', JSON.stringify(this.tradesdatatable));

            }
        })
        .catch(error => {
            console.error(error);
            this.isLoading = false;
        });
    }


    //plus4300to get the data from controller
        // @wire(getLWCdata, { lwcconfigname: '$LWCConfigName', params: '$Params' })
        // wiredTrades({ error, data }) {
        //     this.isLoading = true;
        //     if (data) {
        //         this.formatdata(this.columns, data);
                

        //         this.tradesdatatable = [...this.trades];
        //         this.filteredTradesData = [...this.trades]; // Ensure filteredTradesData is set on load
        //         this.currentPage = 1; // Reset to first page
        //         this.setDataforapplyfilter();//method to add data to  filters
        //         this.updatePagination();

        //         console.log('Trades data received after:', JSON.stringify(this.trades));
        //         console.log('dynamicFilters:', JSON.stringify(this.dynamicFilters));
        //         this.isLoading = false;
        //     } else if (error) {
        //         console.error(error);
        //         this.isLoading = false;
        //     }
        // }
    
        //28/7 commented for fix
        // get filteredTrades() {
        //     return this.filteredTradesData !== undefined ? this.filteredTradesData : this.trades;
        // }
    
        get totalAmount() {
            // Try to get the amount field from columns metadata, fallback to 'Amount__c'
            let amountField = 'Amount__c';
            if (this.columns && this.columns.length > 0) {
                const amountCol = this.columns.find(col =>
                    col.label && col.label.toLowerCase().includes('amount') && col.fieldName
                );
                if (amountCol) {
                    amountField = amountCol.fieldName;
                }
            }
            return this.tradesdatatable.reduce((total, trade) => total + (Number(trade[amountField]) || 0), 0);
        }
    
        handleFilterChange(event) {
            const field = event.target.dataset.id;
            this.filters[field] = event.target.value;
        }
         toggleFilterVisibility() {
            this.filtersVisible = !this.filtersVisible;
        }
        handleDynamicFilterChange(event) {
            const field = event.target.dataset.id;
    
            this.dynamicFilters[field] = event.target.value;
           //  this.dynamicFilters[field] = '';
        
        }

  formatdata(columns, data) {
    //format the data
                const nestedFields = (this.columns || [])
                .map(col => col.fieldName)
                .filter(f => f && f.includes('.'));
                // Find all columns of type 'url' (hyperlink) from metadata
                const urlColumns = (this.columns || []).filter(col => col.type === 'url');
                this.trades = data.map(row => {
                    let newRow = { ...row };
                    nestedFields.forEach(fieldPath => {
                        const parts = fieldPath.split('.');
                        let value = row;
                        for (let part of parts) {
                            value = value && value[part];
                        }
                        newRow[fieldPath] = value !== undefined && value !== null ? value : '';
                    });
                    // Dynamically add hyperlink fields for all url columns from metadata
                    urlColumns.forEach(col => {
                        // Dynamic handling for any <relationship>__r.Name field
                        const relNameMatch = col.fieldName.match(/^(\w+__r)\.Name$/);
                        if (relNameMatch) {
                            const rel = relNameMatch[1];
                            const relObj = row[rel];
                            const relId = relObj && relObj.Id ? relObj.Id : '';
                            const relLabel = relObj && relObj.Name ? relObj.Name : '';
                            newRow[col.fieldName] = relId ? ('/' + relId) : '';
                            newRow[col.fieldName + '_label'] = relLabel;
                        } else {
                            // Fallback for other url columns
                            const getNestedValue = (obj, path) => {
                                if (!path) return undefined;
                                return path.split('.').reduce((acc, part) => acc && acc[part], obj);
                            };
                            let urlValue = null;
                            let labelOverride = null;
                            const idField = col.typeAttributes && col.typeAttributes.recordIdField;
                            const idValue = getNestedValue(newRow, idField);
                            urlValue = idValue ? (idValue.startsWith('/') ? idValue : '/' + idValue) : null;
                            labelOverride = getNestedValue(newRow, col.typeAttributes && col.typeAttributes.label && col.typeAttributes.label.fieldName);
                            newRow[col.fieldName] = urlValue;
                            if (labelOverride) {
                                newRow[`${col.fieldName}_label`] = labelOverride;
                            }
                        }
                    });
                    return newRow;
                });
    
  }

            setDataforapplyfilter()
            {
 
                //plus 4300 apply dynamic filters
                // Dynamically set picklist options for filters based on trades data
                if (this.filterConfig && this.trades.length > 0) {
                    this.filterConfig = this.filterConfig.map(f => {
                        let options = f.options;
                        if (f.type === 'picklist') {
                            // Dynamic handling for any <relationship>__r.Name field
                            const relNameMatch = f.fieldName.match(/^(\w+__r)\.Name$/);
                            if (relNameMatch) {
                                const labelField = f.fieldName + '_label';
                                const uniqueVals = [...new Set(this.trades.map(t => t[labelField]).filter(v => v !== undefined && v !== null && v !== ''))];
                                options = uniqueVals.map(v => ({ label: v, value: v }));
                            } else {
                                const uniqueVals = [...new Set(this.trades.map(t => t[f.fieldName]).filter(v => v !== undefined && v !== null && v !== ''))];
                                options = uniqueVals.map(v => ({ label: v, value: v }));
                            }
                        }
                        return {
                            ...f,
                            options,
                            value: this.dynamicFilters ? this.dynamicFilters[f.fieldName] : ''
                        };
                    });
                }
        }

        clearFilters() {
            // Clear all filter values for all types
            this.loading = true;
            this.filterConfig = this.filterConfig.map(f => {
                let options = f.options;
                if (f.type === 'picklist') {
                    // Dynamic handling for any <relationship>__r.Name field
                    const relNameMatch = f.fieldName.match(/^(\w+__r)\.Name$/);
                    if (relNameMatch) {
                        const labelField = f.fieldName + '_label';
                        const uniqueVals = [...new Set(this.trades.map(t => t[labelField]).filter(v => v !== undefined && v !== null && v !== ''))];
                        options = uniqueVals.map(v => ({ label: v, value: v }));
                    } else {
                        const uniqueVals = [...new Set(this.trades.map(t => t[f.fieldName]).filter(v => v !== undefined && v !== null && v !== ''))];
                        options = uniqueVals.map(v => ({ label: v, value: v }));
                    }
                }
                return {
                    ...f,
                    options,
                    value: '' // Use empty string for all types for LWC input/combobox clearing
                };
            });
            Object.keys(this.dynamicFilters).forEach(key => {
                this.dynamicFilters[key] = '';
            });
            // Force UI update by toggling filtersVisible
            this.filtersVisible = false;
            setTimeout(() => {
                this.filtersVisible = true;
                this.filterConfig = [...this.filterConfig];
                this.dynamicFilters = { ...this.dynamicFilters };
              //  this.tradesdatatable = [...this.trades];
                this.filteredTradesData = [...this.trades];
                this.currentPage = 1;
                this.updatePagination();
            }, 0);

            this.loading = false;
        }

        applyFilters() {
            // Filter trades in the UI based on dynamicFilters
            this.filteredTradesData = this.trades.filter(trade => {
                return this.filterConfig.every(f => {
                    const filterVal = this.dynamicFilters[f.fieldName];
                    if (!filterVal && filterVal !== 0) return true; // No filter applied for this field
                    let tradeVal = trade[f.fieldName];
                    // Dynamic handling for any <relationship>__r.Name field
                    const relNameMatch = f.fieldName.match(/^(\w+__r)\.Name$/);
                    if (relNameMatch) {
                        tradeVal = trade[f.fieldName + '_label'];
                    }
                    if (f.type === 'date') {
                        return tradeVal && String(tradeVal).startsWith(String(filterVal));
                    }
                    if (f.type === 'number') {
                        return Number(tradeVal) === Number(filterVal);
                    }
                    if (f.type === 'picklist') {
                        return tradeVal != null && (String(tradeVal).toLowerCase() === String(filterVal).toLowerCase());
                    }
                    // For text, do a case-insensitive string match
                    // return tradeVal && String(tradeVal).toLowerCase() === String(filterVal).toLowerCase();
                });
            });
            this.tradesdatatable = [...this.filteredTradesData];
            this.currentPage = 1;
            this.updatePagination();
        }
    
        handleSort(event) {
        const { fieldName: sortedBy, sortDirection } = event.detail;
        const cloneData = [...this.tradesdatatable];
       // Determine the data type of the field
       // const dataType = typeof cloneData[sortedBy];
          
        // Sort the data based on the data type
        cloneData.sort((a, b) => {
            let aField = a[sortedBy];
            let bField = b[sortedBy];
    
                    // Handle undefined values
            if (aField === undefined) return sortDirection === 'asc' ? 1 : -1;
            if (bField === undefined) return sortDirection === 'asc' ? -1 : 1;
    
            // Determine the data type of the field
            const dataType = typeof aField;
         
            // Handle sorting based on data type
            let comparison = 0;
            if (dataType === 'string') {
                comparison = aField.localeCompare(bField);
            } else if (dataType === 'number') {
                comparison = aField - bField;
            } else if (dataType === 'object' && aField instanceof Date) {
                comparison = aField - bField;
            }
    
            return sortDirection === 'asc' ? comparison : -comparison;
        
        });
    
        // Update the data and sort details
        this.tradesdatatable = cloneData;
        this.sortedBy = sortedBy;
        this.sortedDirection = sortDirection;
    }

    updatePagination() {
        this.totalPages = Math.ceil(this.filteredTradesData.length / this.pageSize) || 1;
        this.tradesdatatable = this.filteredTradesData.slice(
            (this.currentPage - 1) * this.pageSize,
            this.currentPage * this.pageSize
        );
    }


handlePageChange(event) {
    const action = event.target.dataset.action;
    if (action === 'first') this.currentPage = 1;
    else if (action === 'prev' && this.currentPage > 1) this.currentPage--;
    else if (action === 'next' && this.currentPage < this.totalPages) this.currentPage++;
    else if (action === 'last') this.currentPage = this.totalPages;
    this.updatePagination();
}

handlePageSizeChange(event) {
    this.pageSize = parseInt(event.detail.value, 10);
    this.currentPage = 1;
    this.updatePagination();
}

get paginationInfo() {
    const start = ((this.currentPage - 1) * this.pageSize) + 1;
    const end = Math.min(this.currentPage * this.pageSize, this.filteredTradesData.length);
    return `${start} - ${end} of ${this.filteredTradesData.length}`;
}

get paginationInfo() {
    return `Page ${this.currentPage} of ${this.totalPages} (${this.filteredTradesData.length} records)`;
}
get isFirstDisabled() {
    return this.currentPage === 1;
}
get isPrevDisabled() {
    return this.currentPage === 1;
}
get isNextDisabled() {
    return this.currentPage === this.totalPages;
}
get isLastDisabled() {
    return this.currentPage === this.totalPages;
}

 
// connectedCallback() {
//     // Set pageSize from metadata if available
//     this.loadAllTrades();
// }

}