/**
 * @module            : Real_Estate_Module
 * @description       : LWC component used to display units and add them to the batch handover
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : Batch Handover
 * @last modified on  : 06-25-2024
 * @last modified by  : SREERAM.R
 **/
import { LightningElement, api, wire, track } from "lwc";

//Salesforce functions
import { refreshApex } from "@salesforce/apex";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { updateRecord } from "lightning/uiRecordApi";
import { NavigationMixin } from "lightning/navigation";

//Apex class
import getUnits from "@salesforce/apex/GetUnitsForHandoverGeneration.getUnits";

//Salesforce object schema api names
import UNIT_ID_FIELD from "@salesforce/schema/Units__c.Id";
import BATCH_HANDOVER_FIELD from "@salesforce/schema/Units__c.Batch_Unit_Handover__c";
import BATCH_HANDOVER_FLAG_FIELD from "@salesforce/schema/Units__c.Batch_Handover_Flag__c";
import BATCH_HANDOVER_ID_FIELD from "@salesforce/schema/Batch_Unit_Handover__c.Id";
import BATCH_HANDOVER_UNIT_ADDED_FLAG_FIELDS from "@salesforce/schema/Batch_Unit_Handover__c.Units_Added_Flag__c";

//Table columns
const colum = [
  {
    label: "Unit Number",
    fieldName: "linkName",
    type: "url",
    typeAttributes: {
      label: { fieldName: "Name" },
      target: "_self"
    }
  },
  { label: "Unit Price", fieldName: "Unit_Price__c", type: "Text" },
  { label: "Type", fieldName: "Type__c", type: "Text" },
  { label: "Property", fieldName: "PropertyName__c", type: "Text" },
  {
    label: "Holding By Individual",
    fieldName: "Holding_Individual__c",
    type: "Text"
  },
  {
    label: "Holding By Corporate",
    fieldName: "Holding_Company__c",
    type: "Text"
  }
];

export default class BatchUnitHandoverSearch extends NavigationMixin(
  LightningElement
) {
  //Variables
  col = colum;
  @api recordId;
  wiredUnits;
  units;
  @track selectedRecordIds = [];
  selectedRecordMap = {};
  unitDatas;
  //Wires
  //wire method to get all unit
  @wire(getUnits, { recordId: "$recordId" })
  wiredDataMethod(result) {
    this.wiredUnits = result;
    if (result.data) {
      this.unitDatas = result.data;
      this.units = this.unitDatas.map((record) => ({
        ...record,
        linkName: "/" + record.Id
      }));
    } else if (result.error) {
      console.log("Error fetching data:", result.error);
    }
  }

  //Events
  //method used to update selected units with relation to batch handover record
  addUnits() {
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
      fields[UNIT_ID_FIELD.fieldApiName] = itemId;
      fields[BATCH_HANDOVER_FIELD.fieldApiName] = this.recordId;
      fields[BATCH_HANDOVER_FLAG_FIELD.fieldApiName] = true;
      return { fields };
    });
    const unitPromises = recordInputs.map((recordInput) =>
      updateRecord(recordInput, { ifUnmodifiedSince: this.lastModifiedDate })
    );
    Promise.all(unitPromises)
      .then(() => {
        this.showToast(
          "Success",
          "Selected Units are added to batch handover successfully",
          "success"
        );
        this.selectedRecordIds = [];
        this.selectedRecordMap = {};
        this.updateBatchHandover();
        return refreshApex(this.wiredUnits);
      })
      .catch((error) => {
        console.error("Error shortlisting unit.", error);
        this.showToast(
          "Error",
          "Error adding units to batch handover",
          "error"
        );
      });
  }

  //method to handle ppi selection
  handleRowSelection(event) {
    const selectedRows = event.detail.selectedRows;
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

  //Helper methods
  //method to update batch handover unit added field to true
  updateBatchHandover() {
    const fields = {};
    fields[BATCH_HANDOVER_ID_FIELD.fieldApiName] = this.recordId;
    fields[BATCH_HANDOVER_UNIT_ADDED_FLAG_FIELDS.fieldApiName] = true;
    const recordInput = { fields };
    updateRecord(recordInput)
      .then(() => console.log("Batch Handover Record Updated"))
      .catch((error) => {
        console.error("Error updating Batch Invoice record", error);
        this.showToast("Error", "Error updating Batch Invoice record", "error");
      });
  }

  //Salesforce function calls
  //method to refresh the wire
  refresh() {
    return refreshApex(this.wiredUnits);
  }

  //show toast function call
  showToast(title, message, variant) {
    const toastEvent = new ShowToastEvent({
      title: title,
      message: message,
      variant: variant
    });
    this.dispatchEvent(toastEvent);
  }
}