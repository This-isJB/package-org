/**
 * @module             : Real_Estate_Module
 * @description        : LWC component to add payment plan items to late payment fine generation batch
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Late Payment Fee Generation
 * @last modified on   : 06-25-2024
 * @last modified by   : SREERAM.R
 **/
import { LightningElement, api, wire, track } from "lwc";

//Salesforce functions
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { updateRecord } from "lightning/uiRecordApi";
import { refreshApex } from "@salesforce/apex";
import { NavigationMixin } from "lightning/navigation";

//Apex class
import getPPIS from "@salesforce/apex/GetPPIForLatePaymentGeneration.wirePPIS";

//Salesforce object schema api names
import PAYMENT_PLAN_ITEM_ID_FIELD from "@salesforce/schema/Payment_Plan_Item__c.Id";
import LATE_PAYMENT_FEE_BATCH_GENERATION_LOOKUP_ID_FIELD from "@salesforce/schema/Payment_Plan_Item__c.Late_Payment_Fee_Batch_Generation__c";
import LATE_PAYMENT_FEE_BATCH_GENERATION_FLAG_FIELD from "@salesforce/schema/Payment_Plan_Item__c.Late_Payment_Generation_Flag__c";
import LATE_PAYMENT_FEE_BATCH_GENERATION_ID from "@salesforce/schema/Late_Payment_Fee_Batch_Generation__c.Id";
import PAYMENT_PLAN_ITEM_SELECTED_FLAG_FIELD from "@salesforce/schema/Late_Payment_Fee_Batch_Generation__c.PPI_Selected_Flag__c";

//Table columns
const colum = [
  {
    label: "Payment Plan Item",
    fieldName: "linkName",
    type: "url",
    typeAttributes: {
      label: { fieldName: "Payment_Plan_Item_Name__c" },
      target: "_self"
    }
  },
  { label: "Property", fieldName: "Property_Name__c", type: "Text" },
  { label: "Unit", fieldName: "Unit_name__c", type: "Text" },
  { label: "Unit Sale", fieldName: "Unit_Sale_Formula__c", type: "Text" },
  { label: "Due Date", fieldName: "Actual_Due_Date__c", type: "Date" },
  {
    label: "Payment Completed Date",
    fieldName: "Payment_Completed_Date__c",
    type: "Date"
  },
  { label: "Status", fieldName: "Status__c", type: "Text" }
];

export default class BatchInvoicePPISearchTable extends NavigationMixin(
  LightningElement
) {
  //Variables
  col = colum;
  @api recordId;
  wiredPPIS;
  PaymentPlanItems;
  @track selectedRecordIds = [];
  selectedRecordMap = {};
  ppiDatas;
  //Wires
  //wire to get ppis which are up for payment payment calculation
  @wire(getPPIS, { recordId: "$recordId" })
  wiredDataMethod(result) {
    this.wiredPPIS = result;
    if (result.data) {
      this.ppiDatas = result.data;
      this.PaymentPlanItems = this.ppiDatas.map((record) => ({
        ...record,
        linkName: "/" + record.Id
      }));
    } else if (result.error) {
      console.error("Error fetching data:", result.error);
    }
  }

  //Events
  //handle selection of records
  handleRowSelection(event) {
    const selectedRows = event.detail.selectedRows;
    JSON.stringify();
    switch (event.detail.config.action) {
      case "selectAllRows":
        this.selectedRecordMap = {};
        selectedRows.forEach((row) => {
          this.selectedRecordMap[row.Id] = true;
        });
        break;

      case "rowSelect":
        selectedRows.forEach((row) => {
          this.selectedRecordMap[row.Id] = true;
        });
        break;

      case "rowDeselect":
        for (const id in this.selectedRecordMap) {
          if (!selectedRows.find((selectedRow) => selectedRow.Id === id)) {
            delete this.selectedRecordMap[id];
          }
        }
        break;

      case "deselectAllRows":
        for (const id in this.selectedRecordMap) {
          if (!selectedRows.find((selectedRow) => selectedRow.Id === id)) {
            delete this.selectedRecordMap[id];
          }
        }
        break;

      default:
        break;
    }
    this.selectedRecordIds = Object.keys(this.selectedRecordMap);
  }

  //updated selected ppi relating them to late payment generation record
  addPPIS() {
    if (this.selectedRecordIds.length === 0) {
      this.showToast(
        "Warning",
        "Please select at least 1 Payment Plan Item to proceed",
        "warning"
      );
      return;
    }
    const recordInputs = this.selectedRecordIds.map((itemId) => {
      const fields = {};
      fields[PAYMENT_PLAN_ITEM_ID_FIELD.fieldApiName] = itemId;
      fields[LATE_PAYMENT_FEE_BATCH_GENERATION_LOOKUP_ID_FIELD.fieldApiName] =
        this.recordId;
      fields[LATE_PAYMENT_FEE_BATCH_GENERATION_FLAG_FIELD.fieldApiName] = true;
      return { fields };
    });
    const unitPromises = recordInputs.map((recordInput) =>
      updateRecord(recordInput, { ifUnmodifiedSince: this.lastModifiedDate })
    );
    Promise.all(unitPromises)
      .then(() => {
        this.showToast(
          "Success",
          "Selected Payment Plan Item are updated successfully",
          "success"
        );
        this.updateLatePaymentFeeBatchGenerationRecord();
        this.selectedRecordIds = [];
        this.selectedRecordMap = {};
        return refreshApex(this.wiredPPIS);
      })
      .catch((error) => {
        console.log("Error shortlisting unit.", error);
        this.showToast("Error", "Error updating Payment Plan Item", "error");
      });
  }

  //Helper methods
  //update the late payment generation record field payment plan selected to true
  updateLatePaymentFeeBatchGenerationRecord() {
    const fields = {};
    fields[LATE_PAYMENT_FEE_BATCH_GENERATION_ID.fieldApiName] = this.recordId;
    fields[PAYMENT_PLAN_ITEM_SELECTED_FLAG_FIELD.fieldApiName] = true;
    const recordInput = { fields };
    updateRecord(recordInput)
      .then(() =>
        console.log("Late Payment Fee Batch Generation Record Updated")
      )
      .catch((error) => {
        console.error("Error updating Batch Invoice record", error);
        this.showToast(
          "Error",
          "Error updating Late Payment Fee Batch Generation Record",
          "error"
        );
      });
  }

  //Salesforce function calls
  //refresh the wire
  refresh() {
    return refreshApex(this.wiredPPIS);
  }

  //call show toast method
  showToast(title, message, variant) {
    const toastEvent = new ShowToastEvent({
      title: title,
      message: message,
      variant: variant
    });
    this.dispatchEvent(toastEvent);
  }
}