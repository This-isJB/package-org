/**
 * @module            : Real_Estate_Module
 * @description       : LWC component used for distribution of receipts into payment plan items
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : Receipt Distribution
 * @last modified on  : 11-14-2024
 * @last modified by  : SREERAM.R
 **/
import { LightningElement, api, wire, track } from "lwc";

//Salesforce functions
import { updateRecord } from "lightning/uiRecordApi";
import { createRecord } from "lightning/uiRecordApi";
import { refreshApex } from "@salesforce/apex";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

//Apex class
import methodName from "@salesforce/apex/GetPpisForReciptDistribution.methodName";
import getReciptAmount from "@salesforce/apex/GetPpisForReciptDistribution.getReciptAmount";
import getCheque from "@salesforce/apex/ChequeDataController.getCheque";
import fetchCheque from "@salesforce/apex/ChequeDataController.fetchCheque";

//Salesforce object schema api names
import RECEIPT_AMOUNT_FIELD from "@salesforce/schema/Receipt__c.Amount__c";
import RECEIPT_DISTRIBUTED_AMOUNT_FIELD from "@salesforce/schema/Receipt__c.Distributed_Amount__c";
import PAYMENT_PLAN_ITEM_ID_FIELD from "@salesforce/schema/Payment_Plan_Item__c.Id";
import RECEIPT_ID_FIELD from "@salesforce/schema/Receipt__c.Id";
import PAYMENT_PLAN_ITEM_RECEIVED_AMOUNT_FIELD from "@salesforce/schema/Payment_Plan_Item__c.Received_Amount__c";
import CHEQUE_LOOKUP_FIELD from "@salesforce/schema/Payment_Plan_Item__c.Cheque__c";
import CHEQUE_ID_FIELD from "@salesforce/schema/Cheque__c.Id";
import CHEQUE_DISTRIBUTED_AMOUNT_FIELD from "@salesforce/schema/Cheque__c.Cheque_Amount_Distributed__c";

export default class Receipt_distribution extends LightningElement {
  //Variables
  isComboboxRequired = false;
  @track amountValues = {};
  originalReceivedAmounts = {};
  @api recordId;
  wiredResult;
  reciptvalue;
  @track PaymentPlanItems = [];
  fields = [RECEIPT_AMOUNT_FIELD, RECEIPT_DISTRIBUTED_AMOUNT_FIELD];
  wiredData;
  reciptamount;
  receiptDistributedamount;
  receiptUnitSaleId;
  isVisible = false;
  Cheque;
  cheques;
  picklistValues = [];
  chequeReceived;
  chequeAmount;
  chequeReceivedAmount;
  selectedCheque;
  wiredCheques;
  distributedAmount;
  newreceivedamount;
  chequeid;
  ppiRecordId;
  amountIncrease;

  //Wires
  //wire to get payment plan items for distribution
  @wire(methodName, { recordId: "$recordId" })
  wiredDataMethod(result) {
    this.wiredResult = result;
    if (result.data) {
      this.wiredData = result;
      this.PaymentPlanItems = result.data;
      // alert("Data fetched: " + JSON.stringify(result.data));
      this.PaymentPlanItems.forEach((item) => {
        this.originalReceivedAmounts[item.Id] = item.pfxisvs__Received_Amount__c;
        // alert("Data fetched: " + JSON.stringify(item.pfxisvs__Received_Amount__c));
      });
    } else if (result.error) {
      console.error("Error fetching data:", result.error);
    }
  }

  //wire to get receipt field values
  @wire(getReciptAmount, { recordId: "$recordId" })
  wiredDataMethods(result) {
    this.reciptvalue = result;
    if (result.data) {
      this.reciptamount = result.data.pfxisvs__Amount__c;
      this.receiptDistributedamount = result.data.pfxisvs__Distributed_Amount__c;
      this.receiptUnitSaleId = result.data.pfxisvs__Unit_Sale__c;
      // alert("Data fetched: " + JSON.stringify(this.reciptamount));
      // alert("Data fetched: " + JSON.stringify(this.receiptDistributedamount));
      // alert("Data fetched: " + JSON.stringify(this.receiptUnitSaleId));
      // alert("Data fetched: " + JSON.stringify(this.reciptvalue));
    } else if (result.error) {
      console.error("Error fetching data:", result.error);
    }
  }

  //wire to get cheques for displaying in combo box
  @wire(fetchCheque, { recordId: "$recordId" })
  picklistValuesResult3(result) {
    this.cheques = result;
    if (result.data) {
      this.picklistValues = result.data.map((item) => ({
        label: item.Name,
        value: item.Id
      }));
      if (result.data.length > 0) {
        this.isVisible = true;
        this.isComboboxRequired = true;
        this.isAddButtonDisabled = true;
      }
    } else if (result.error) {
      console.error("Error retrieving picklist values:", result.error);
    }
  }

  //wire to get details of cheque being distributed
  @wire(getCheque, { recordId: "$chequeid" })
  wiredChequeData(result) {
    this.selectedCheque = result;
    if (result.data) {
      this.chequeReceived = result.data;
      this.chequeAmount = result.data.pfxisvs__Amount__c;
      this.amountDistributed = result.data.pfxisvs__Pending_Cheque_Amount__c;
      this.chequeReceivedAmount = result.data.pfxisvs__Cheque_Amount_Distributed__c;
      this.amountValues[this.ppiRecordId] =
        result.data.pfxisvs__Pending_Cheque_Amount__c;
    } else if (result.error) {
      console.error("Error retrieving picklist values:", result.error);
    }
  }

  //Events
  //onchange event to set amount received input field value change to an variable
  amountreceivedchange2(event) {
    const recordId = event.target.closest("lightning-layout-item").dataset.id;
    this.amountValues[recordId] = event.target.value;
    this.amountDistributed = event.target.value;
  }

  //onchange event to set cheque id to variable
  cheque(event) {
    this.ppiRecordId = event.target.closest("lightning-layout-item").dataset.id;
    this.chequeid = event.target.value;
    this.isAddButtonDisabled = false;
  }

  //event to start distribution to an ppi
  handleAddClick(event) {
    const recordId = event.currentTarget.dataset.recordId;
    const selectedRecord = this.PaymentPlanItems.find(
      (item) => item.Id === recordId
    );
    const Amount = selectedRecord.pfxisvs__Amount__c;
    const currentReceivedAmount = selectedRecord.pfxisvs__Received_Amount__c;
    const startingAmount =
      selectedRecord.Amount__c - selectedRecord.pfxisvs__Received_Amount__c;
    let newReceivedAmount =
      parseFloat(currentReceivedAmount) + parseFloat(this.amountDistributed);
    const endingAmount =
      selectedRecord.Amount__c -
      (parseFloat(currentReceivedAmount) + parseFloat(this.amountDistributed));
    let difference = this.limitDecimalPlaces(
      newReceivedAmount - currentReceivedAmount,
      2
    );
    let remainingamount = (
      this.reciptamount - this.receiptDistributedamount
    ).toFixed(2);
    let chequeAmount = this.chequeAmount;
    let chequeDistributedAmount = this.chequeReceivedAmount;
    let chequeAmountPendingForDistribution =
      parseFloat(chequeAmount) - parseFloat(chequeDistributedAmount);
    this.amountIncrease = difference;
    // alert("Data fetched: " + JSON.stringify(newReceivedAmount));
    // alert("Data fetched: " + JSON.stringify(Amount));
    // alert("Data fetched: " + JSON.stringify(difference));
    // alert("Data fetched: " + JSON.stringify(remainingamount));
    // alert("Data fetched: " + JSON.stringify(chequeAmountPendingForDistribution));
    // alert("Data fetched: " + JSON.stringify(difference));
    if (chequeAmount) {
      if (
        newReceivedAmount <= Amount &&
        difference <= remainingamount &&
        chequeAmountPendingForDistribution >= difference
      ) {
        const recordInput = {
          fields: {
            [PAYMENT_PLAN_ITEM_ID_FIELD.fieldApiName]: recordId,
            [PAYMENT_PLAN_ITEM_RECEIVED_AMOUNT_FIELD.fieldApiName]:
              newReceivedAmount,
            [CHEQUE_LOOKUP_FIELD.fieldApiName]: this.chequeid
          }
        };
        updateRecord(recordInput)
          .then(() => {
            this.updateReceipt(difference);
            this.createNewRecord(
              difference,
              recordId,
              this.chequeid,
              startingAmount,
              endingAmount
            );
            this.updateCheque(this.chequeid);
            refreshApex(this.reciptvalue);
            refreshApex(this.wiredResult);
            refreshApex(this.wiredData);
            refreshApex(this.cheques);
            refreshApex(this.selectedCheque);
            refreshApex(this.amountValues);
            this.amountValues[recordId] = 0;
            this.amountDistributed = 0;
            refreshApex(this.cheques);
            refreshApex(this.amountValues);
          })
          .catch((error) => {
            const toastEvent = new ShowToastEvent({
              title: "Error occurred",
              message: error.body.message,
              variant: "error"
            });
            this.dispatchEvent(toastEvent);
          });
      } else {
        const toastEvent = new ShowToastEvent({
          title: "Enter an lower value",
          message: "Enter an lower value for distribution",
          variant: "error"
        });
        this.dispatchEvent(toastEvent);
      }
    } else {
      if (newReceivedAmount <= Amount && difference <= remainingamount) {
        const recordInput = {
          fields: {
            [PAYMENT_PLAN_ITEM_ID_FIELD.fieldApiName]: recordId,
            [PAYMENT_PLAN_ITEM_RECEIVED_AMOUNT_FIELD.fieldApiName]:
              newReceivedAmount,
            [CHEQUE_LOOKUP_FIELD.fieldApiName]: this.chequeid
          }
        };
        updateRecord(recordInput)
          .then(() => {
            refreshApex(this.reciptvalue);
            this.amountValues[recordId] = 0;
            refreshApex(this.wiredResult);
            refreshApex(this.wiredData);
            refreshApex(this.reciptvalue);
            this.updateReceipt(difference);
            this.createNewRecord(
              difference,
              recordId,
              this.chequeid,
              startingAmount,
              endingAmount
            );
            this.chequeid = "";
            this.amountDistributed = 0;
            refreshApex(this.wiredResult);
            refreshApex(this.wiredData);
            refreshApex(this.amountValues);
            refreshApex(this.cheques);
          })
          .catch((error) => {
            const toastEvent = new ShowToastEvent({
              title: "Error occurred",
              message: error.body.message,
              variant: "error"
            });
            this.dispatchEvent(toastEvent);
          });
      } else {
        const toastEvent = new ShowToastEvent({
          title: "Enter an lower value",
          message: "Enter an lower value for distribution",
          variant: "error"
        });
        this.dispatchEvent(toastEvent);
      }
    }
  }

  //Helper methods
  //to update distributed cheques distributed amount field
  updateCheque(chequeId) {
    let distributedAmount = this.limitDecimalPlaces(
      parseFloat(this.chequeReceivedAmount) + parseFloat(this.amountIncrease),
      2
    );
    const recordInput = {
      fields: {
        [CHEQUE_ID_FIELD.fieldApiName]: chequeId,
        [CHEQUE_DISTRIBUTED_AMOUNT_FIELD.fieldApiName]: distributedAmount
      }
    };
    updateRecord(recordInput)
      .then(() => {
        const toastEvent = new ShowToastEvent({
          title: "Cheque Update",
          message: "Cheque Updated",
          variant: "success"
        });
        this.dispatchEvent(toastEvent);
        refreshApex(this.cheques);
      })
      .catch((error) => {
        const toastEvent = new ShowToastEvent({
          title: "Error",
          message: "error occurred" + error.body.message,
          variant: "error"
        });
        this.dispatchEvent(toastEvent);
      });
  }

  //update receipt distributed amount field
  updateReceipt(distributedamount) {
    let newdistributeamount = this.limitDecimalPlaces(
      this.receiptDistributedamount + distributedamount,
      2
    );
    const recordInput = {
      fields: {
        [RECEIPT_ID_FIELD.fieldApiName]: this.recordId,
        [RECEIPT_DISTRIBUTED_AMOUNT_FIELD.fieldApiName]: newdistributeamount
      }
    };
    updateRecord(recordInput)
      .then(() => {
        const toastEvent = new ShowToastEvent({
          title: "Record Update",
          message: "Receipt Updated",
          variant: "success"
        });
        this.dispatchEvent(toastEvent);
        this.draftValues = [];
        return refreshApex(this.reciptvalue);
      })
      .catch((error) => {
        const toastEvent = new ShowToastEvent({
          title: "Error",
          message: "error occurred" + error.body.message,
          variant: "error"
        });
        this.dispatchEvent(toastEvent);
      });
  }

  //create receipt distribution record
  createNewRecord(
    difference,
    recordid,
    chequeid,
    startingRemainingAmount,
    endingRemainingAmount
  ) {
    const fields = {
      pfxisvs__Receipt__c: this.recordId,
      pfxisvs__Amount__c: difference,
      pfxisvs__Payment_Plan_Item__c: recordid,
      pfxisvs__Cheque__c: chequeid,
      pfxisvs__Unit_Sale__c: this.receiptUnitSaleId,
      pfxisvs__Pending_Amount_Before_Distribution__c: startingRemainingAmount,
      pfxisvs__Pending_Amount_After_Distribution__c: endingRemainingAmount
    };


    const recordInput = { apiName: "pfxisvs__receipt_distributions__c", fields };
    // alert("Data fetched: " + JSON.stringify(recordInput));
    createRecord(recordInput)
      .then((record) => {
        console.log("New record created with Id:", record.id);
      })
      .catch((error) => {
        console.error("Error creating record:", error);
        const event = new ShowToastEvent({
          title: "Error creating record",
          message: error.body.message,
          variant: "error"
        });
        this.dispatchEvent(event);
      });
  }

  //method to limit number of decimal places to 2
  limitDecimalPlaces(number, decimalPlaces) {
    const factor = 10 ** decimalPlaces;
    return Math.round(number * factor) / factor;
  }

  //Getters
  //getter method to set received amount to zero if no amount is received for the ppi
  get calculatedAmounts() {
    return this.PaymentPlanItems.map((record) => {
      return {
        ...record,
        receivedAmount: this.amountValues[record.Id] || 0
      };
    });
  }
}