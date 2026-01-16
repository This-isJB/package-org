/**
 * @module             : Real_Estate_Module
 * @description        : LWC component used to display ppi and add them to the batch invoice
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Batch Invoice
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
import getPPIS from "@salesforce/apex/GetPpiForBatchInvoiceGeneration.wirePPIS";

//Salesforce object schema api names
import PPI_ID_FIELD from "@salesforce/schema/Payment_Plan_Item__c.Id";
import BATCH_INVOICE_ID_FIELD from "@salesforce/schema/Payment_Plan_Item__c.Batch_Invoices__c";
import BATCH_INVOICE_FLAG_FIELD from "@salesforce/schema/Payment_Plan_Item__c.Batch_Invoice_Flag__c";
import BATCH_INVOICE_ID from "@salesforce/schema/Batch_Invoices__c.Id";
import PPI_SELECTED_FLAG_FIELD from "@salesforce/schema/Batch_Invoices__c.PPI_Selected_Flag__c";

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
  { label: "Property", fieldName: "Property_Name__c", type: "text" },
  { label: "Unit", fieldName: "Unit_name__c", type: "text" },
  { label: "Milestone", fieldName: "milestone_name_fml__c", type: "text" },
  { label: "Due Date", fieldName: "Actual_Due_Date__c", type: "text" }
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
  ppidats;
  //Wires
  //wire payment plan items which are not invoiced and passing filter criteria mentioned in batch invoice record
  @wire(getPPIS, { recordId: "$recordId" })
  wiredDataMethod(result) {
    this.wiredPPIS = result;
    if (result.data) {
      this.ppidatas = result.data;
      this.PaymentPlanItems = this.ppidatas.map((record) => ({
        ...record,
        linkName: "/" + record.Id
      }));
    } else if (result.error) {
      console.error("Error fetching data:", result.error);
    }
  }

  //Events
  //method to handle ppi selection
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

  //method used to update selected ppi with relation to batch invoice record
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
      fields[PPI_ID_FIELD.fieldApiName] = itemId;
      fields[BATCH_INVOICE_ID_FIELD.fieldApiName] = this.recordId;
      fields[BATCH_INVOICE_FLAG_FIELD.fieldApiName] = true;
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
        this.createBatchInvoiceRecordInput();
        this.selectedRecordIds = [];
        this.selectedRecordMap = {};
        return refreshApex(this.wiredPPIS);
      })
      .catch((error) => {
        console.error("Error shortlisting unit.", error);
        this.showToast("Error", "Error updating Payment Plan Item", "error");
      });
  }

  //Helper methods
  //method to update batch invoice record field ppi selected flag to true
  createBatchInvoiceRecordInput() {
    const fields = {};
    fields[BATCH_INVOICE_ID.fieldApiName] = this.recordId;
    fields[PPI_SELECTED_FLAG_FIELD.fieldApiName] = true;
    const recordInput = { fields };
    updateRecord(recordInput)
      .then(() =>
        this.showToast("Success", "Batch Invoice Record Updated", "success")
      )
      .catch((error) => {
        console.error("Error updating Batch Invoice record", error);
        this.showToast("Error", "Error updating Batch Invoice record", "error");
      });
  }

  //Salesforce function calls
  //show toast function call
  showToast(title, message, variant) {
    const toastEvent = new ShowToastEvent({
      title: title,
      message: message,
      variant: variant
    });
    this.dispatchEvent(toastEvent);
  }

  //method to refresh the wire
  refresh() {
    return refreshApex(this.wiredPPIS);
  }
}