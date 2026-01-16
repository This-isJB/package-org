import { LightningElement,api,wire } from 'lwc';
import methodName from '@salesforce/apex/get_ppis_for_recipt_distribution.methodName';
import getReciptAmount from '@salesforce/apex/get_ppis_for_recipt_distribution.getReciptAmount';
import fetchCheque from '@salesforce/apex/ChequeDataController.fetchCheque';
import { updateRecord } from 'lightning/uiRecordApi';
import { createRecord } from 'lightning/uiRecordApi';
import {refreshApex} from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import NAME_FIELD from "@salesforce/schema/Receipt__c.Amount__c";
import INDUSTRY_FIELD from "@salesforce/schema/Receipt__c.Distributed_Amount__c";
import id_field from '@salesforce/schema/Payment_Plan_Item__c.Id';
import ids_field from '@salesforce/schema/Receipt__c.Id';
import Amount_received_field from '@salesforce/schema/Payment_Plan_Item__c.Received_Amount__c';
import Cheque_lookup_field from '@salesforce/schema/Payment_Plan_Item__c.Cheque__c';
import distributed_amount_field from '@salesforce/schema/Receipt__c.Distributed_Amount__c';

const column = [
    { label: 'Unit', fieldName: 'Unit_name__c'},
    { label: 'Item', fieldName: 'Payment_Plan_Item_Name__c'},
    { label: 'PPI', fieldName: 'Name'},
    { label: 'Amount', fieldName: 'Amount__c'},
    { label: 'Due Date', fieldName: 'Actual_Due_Date__c'},
    { label: 'Amount Received', fieldName: 'Received_Amount__c',editable:'true'},
    { label: 'Status', fieldName: 'Status__c'}
];

export default class Receipt_distribution extends LightningElement {
    reciptamountfield = NAME_FIELD;
    chequedistributedamount = INDUSTRY_FIELD;
    originalReceivedAmounts = {};
    draftValues=[];
    cols = column;
    @api recordId;
    wiredResult;
    reciptvalue;
    PaymentPlanItems = [];
    fields = [ NAME_FIELD, INDUSTRY_FIELD];
    wiredData;
    reciptamount;
    receiptUnitSaleId;
    reciptDistributedamount;

    limitDecimalPlaces(number, decimalPlaces) {
        const factor = 10 ** decimalPlaces;
        return Math.round(number * factor) / factor;
    }

    @wire(methodName, { recordId: '$recordId' })
    wiredDataMethod(result) {
        this.wiredResult = result;
        if (result.data) {
            this.wiredData = result;
            this.PaymentPlanItems = result.data;
            this.PaymentPlanItems.forEach(item => {
                this.originalReceivedAmounts[item.Id] = item.Received_Amount__c;
            });
        } else if (result.error) {
            console.error('Error fetching data:', result.error);
        }
    }

    @wire(getReciptAmount, { recordId: '$recordId' })
    wiredDataMethods(result) {
        this.reciptvalue = result;
        if (result.data) {
            this.reciptamount = result.data.Amount__c;
            this.reciptDistributedamount = result.data.Distributed_Amount__c;
            this.receiptUnitSaleId = result.data.Unit_Sale__c;
        } else if (result.error) {
            console.error('Error fetching data:', result.error);
        }
    }

    saveupdate(event) {
        const idToAmountMapdraft = {};
        const differenceMap = {};
        event.detail.draftValues.forEach(item => {
            idToAmountMapdraft[item.Id] = parseFloat(item.Received_Amount__c);
            differenceMap[item.Id] = parseFloat(item.Received_Amount__c) - this.originalReceivedAmounts[item.Id];
        });
        const mergedIdToAmountMap = { ...this.idToAmountMap, ...idToAmountMapdraft };
        const sumOfAmounts = Math.floor(Object.values(mergedIdToAmountMap).reduce((total, amount) => total + amount, 0));
        const sumOfDifferences = Object.values(differenceMap).reduce((total, difference) => total + difference, 0);
        console.log('Merged Id To Amount Map:', JSON.stringify(mergedIdToAmountMap));
        console.log('Sum of Amounts:', sumOfAmounts);
        let totalreciptamount = parseFloat(this.reciptamount);
        // alert(totalreciptamount);
        let totalreciptamountdistributed = parseFloat(this.limitDecimalPlaces(this.reciptDistributedamount,2));
        // alert(totalreciptamountdistributed);
        let distributedamountplussumofamount = parseFloat(this.limitDecimalPlaces(totalreciptamountdistributed+sumOfDifferences,2));
        // alert(distributedamountplussumofamount);
        if (totalreciptamount >= totalreciptamountdistributed && distributedamountplussumofamount <= totalreciptamount ) {
            this.SavingProcess(mergedIdToAmountMap, sumOfDifferences ,distributedamountplussumofamount,differenceMap);
        } else {
            const toastEvent = new ShowToastEvent({
                title: 'Error',
                message: 'Enter a lower value',
                variant: 'error'
            });
            this.dispatchEvent(toastEvent);
            }
    }

    SavingProcess(idToAmountMapdraft, sumOfAmounts, offerdistributedamount,differenceMap) {
        console.log('Inside SavingProcess - Merged Id To Amount Map:', JSON.stringify(idToAmountMapdraft));
        console.log('Inside SavingProcess - Sum of Amounts:', sumOfAmounts);
        console.log(JSON.stringify(idToAmountMapdraft));
        this.distributedAmount = offerdistributedamount;
        const recordInputs = event.detail.draftValues.map(draft => {
            const fields = {};
            fields[id_field.fieldApiName] = draft.Id;
            fields[Amount_received_field.fieldApiName] = draft.Received_Amount__c;
            fields[Cheque_lookup_field.fieldApiName] = draft.Cheque__c;
            return { fields };
        });
        Promise.all(recordInputs.map(recordInput => updateRecord(recordInput)))
            .then(() => {
                this.draftValues = [];
                refreshApex(this.wiredResult);
                refreshApex(this.wiredData);
                this.updateRecipt();
                this.createNewRecord(offerdistributedamount,differenceMap);
            })
            .catch(error => {
                console.error(error);
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error updating records',
                        message: error.body.message,
                        variant: 'error'
                    })
                );
            });
    }

    distributedAmount;
    updateRecipt() {
        const recordInput = {
            fields: {
                [ids_field.fieldApiName]: this.recordId,
                [distributed_amount_field.fieldApiName]: this.distributedAmount
            }
        };
        updateRecord(recordInput)
            .then(response=>{
                const toastEvent = new ShowToastEvent({
                    title: 'Record Update',
                    message: 'Receipt Updated',
                    variant: 'success'
                });
                this.dispatchEvent(toastEvent);
                this.draftValues=[];
                return refreshApex(this.reciptvalue);
            })
            .catch(error=>{
                const toastEvent = new ShowToastEvent({
                    title: 'Error',
                    message: 'error occured'+error.body.message,
                    variant: 'error'
                });
                this.dispatchEvent(toastEvent);
            });
    }

    createNewRecord(amount, draft) {
        const recordIds = Object.keys(draft);
        for (const recordId of recordIds) {
            const fields = {};
            fields['Receipt__c'] = this.recordId;
            fields['Amount__c'] = draft[recordId];
            fields['Payment_Plan_Item__c'] = recordId;
            fields['Unit_Sale__c'] = this.receiptUnitSaleId;
            const recordInput = { apiName: 'receipt_distributions__c', fields };
            createRecord(recordInput)
            .then(record => {
                console.log('New record created with Id:', record.id);
            })
            .catch(error => {
                console.error('Error creating record:', error);
                const event = new ShowToastEvent({
                    title: 'Error creating record',
                    message: error.body.message,
                    variant: 'error',
                });
                this.dispatchEvent(event);
            });
        }
    }

    lookupChanged(event) {
        console.log(event.detail.data);
        event.stopPropagation();
        let dataRecieved = event.detail.data;
        let accountIdVal = dataRecieved.value != undefined ? dataRecieved.value : null;
        let updatedItem = { Id: dataRecieved.context, AccountId: accountIdVal  };
        console.log(updatedItem);
        this.updateDraftValues(updatedItem);
        this.updateDataValues(updatedItem);
    }

    handleCellChange(event) {
        this.updateDraftValues(event.detail.draftValues[0]);
    }

    @wire(fetchCheque, {})
    wireData(result) {
        this.contactData = result;
        if (result.data) {
            this.data = JSON.parse(JSON.stringify(result.data));
            console.log(this.data);
            this.data.forEach(ele => {
                ele.accountLink = ele.AccountId != undefined ? '/' + ele.AccountId : '';
                ele.accountName = ele.AccountId != undefined ? ele.Account.Name : '';
            })
            this.lastSavedData = JSON.parse(JSON.stringify(this.data));
        } else if (result.error) {
            console.log(result.error);
            this.data = undefined;
        }
    };
    
}