/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 11-16-2024
 * @last modified by  : SREERAM.R
**/
import LightningDatatable from 'lightning/datatable';
import   picklistColumn from './picklistColumn.html';
import   pickliststatic from './pickliststatic.html';

   export default class LWCCustomDatatable extends LightningDatatable {
    static customTypes = {
        picklistColumn: {
            template: pickliststatic,
            editTemplate:   picklistColumn,
            standardCellLayout: true,
            typeAttributes: ['label', 'placeholder', 'options', 'value', 'context', 'variant', 'name']
        }
    };
   }