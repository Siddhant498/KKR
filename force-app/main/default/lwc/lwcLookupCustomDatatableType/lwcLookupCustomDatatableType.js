import LightningDatatable from 'lightning/datatable';
import DataTableLookupColumn from './lookupColumn.html';
import DatatablePicklistTemplate from './picklistColumn.html';
 
export default class LWCLookupCustomDatatableType extends LightningDatatable {
    static customTypes = {
        lookupColumn: {
            template: DataTableLookupColumn,
            //editTemplate :DataTableLookupColumn,
            standardCellLayout: true,
            typeAttributes: ['placeholder','objectApiName','fieldName', 'value', 'context', 'editable','recordLink','rowIndex','columnName']
        },
        picklist: {
            template: DatatablePicklistTemplate,
            standardCellLayout: true,
            typeAttributes: ['placeholder', 'options', 'value', 'context', 'variant','name','label','editable']
        },

    };

}