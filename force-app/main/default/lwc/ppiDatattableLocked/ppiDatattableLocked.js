import { LightningElement,wire,api } from 'lwc';
import getppitems from '@salesforce/apex/pstpaymentPlan.getppitems';

const actions = [
    { label: 'Delete', name: 'delete' },
];
const COLUMNS = [
    {
      label: 'ID',
      fieldName: 'linkName',
      type: 'url',
      typeAttributes: {
        label: { fieldName: 'Name' },
        target: '_self'
      }
    },

    { 
      label: 'Item Name', 
      fieldName: 'Receivable_Item_fml__c',
      editable: false,
      displayReadOnlyIcon: true
    },

    {
      label: 'Payment Plan Item', 
      fieldName: 'Payment_Plan_Item_Name__c',
      sortable:"true",
      editable: false,
      displayReadOnlyIcon: true
    },

    {
      label: 'Amount', 
      fieldName: 'Amount__c',
      typeAttributes: { currencyCode: 'EUR'},
      editable: false,
      displayReadOnlyIcon: true
    },

    {
      label: 'Actual %', 
      fieldName: 'Installment_Percentage__c',
      editable: false,
      displayReadOnlyIcon: true
    },

    {
      label: 'Actual Due Date', 
      fieldName: 'Actual_Due_Date__c',
      editable: false,
      displayReadOnlyIcon: true   
    },

    {
      label: 'Actual Milestone', 
      fieldName: 'milestone_name_fml__c',
      editable: false,
      displayReadOnlyIcon: true
    },

    {
      label: 'Proposed Milestone',
      fieldName: 'Proposed_mIlestone_fml__c1',
      editable: false,
      displayReadOnlyIcon: true
    },

    {
      label: 'Proposed %', 
      fieldName: 'Proposed__c',
      editable: false,
      displayReadOnlyIcon: true
    },

    {
      label: 'Proposed Amount', 
      fieldName: 'Proposed_Amount__c',
      editable: false,
      displayReadOnlyIcon: true
    },

    {
      label: 'Proposed Due Date',
      fieldName: 'Proposed_Due_Date__c',
      editable: false,
      displayReadOnlyIcon: true
    }   
]

export default class PpiDatattableLocked extends LightningElement {

    columns = COLUMNS;
    records;
    @api recordId ;

    @wire(getppitems, { recordId: '$recordId' })
    wiredTempItemsFunction (result) {
        this.wiredtempitems = result;
        const { data, error } = result;
        if (data) {
            this.records = JSON.parse(JSON.stringify(data)); 
            this.records.forEach(record => {
                record.linkName = '/' + record.Id;
                record.accountNameClass = 'slds-cell-edit';
            });
            this.error = undefined;
        }
    }
}