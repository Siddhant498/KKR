import LightningDatatable from 'lightning/datatable';
import lookupColumn from './lookupColumn.html';
import comboboxColumn from './comboboxColumn.html';

export default class KcsLookupCustomDatatableType extends LightningDatatable {
    static customTypes = {
        lookupColumn: {
            template: lookupColumn,
            standardCellLayout: true,
            typeAttributes: ['value', 'fieldName', 'object', 'context', 'name', 'fields', 'target', 'filter', 'fieldType']
        },

        comboboxColumn : {
            template: comboboxColumn,
            standardCellLayout: true,
            typeAttributes: ['label', 'placeholder', 'object','options', 'value', 'context', 'variant', 'fieldName','fieldType']
        }
    };
}