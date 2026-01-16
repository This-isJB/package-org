/**
 * @module            : Real_Estate_Module
 * @description       : An lwc component to show ppi or unit sale based on the batch communication and adding those items under batch communication record page
 * @namespace         :
 * @author            : SREERAM.R & NISHA TONY
 * @group             : Batch Communication
 * @last modified on  : 27-06-2024
 * @last modified by  : Nisha
 **/
import { LightningElement, api, wire, track } from "lwc";

//Salesforce Functions
import { CurrentPageReference } from "lightning/navigation";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { NavigationMixin } from "lightning/navigation";
import { refreshApex } from "@salesforce/apex";

//Apex Classes
import getppiforBatchCommunication from "@salesforce/apex/BatchCommunicationPpiSearch.getppiforBatchCommunication";
import getunitSaleforBatchCommunication from "@salesforce/apex/BatchCommunicationUnitSaleSearch.getunitSaleforBatchCommunication";
import updatePaymentPlanRecords from "@salesforce/apex/BatchCommunication.updatePaymentPlanRecords";
import updateUnitSaleRecords from "@salesforce/apex/BatchCommunication.updateUnitSaleRecords";
import updateAddedItemsCheckbox from "@salesforce/apex/BatchCommunication.updateAddedItemsCheckbox";
//data table columns
const colum = [
  {
     label: "Payment Plan", fieldName: "Name" 
    
  },
  { label: "Customer Company", fieldName: "Account_Name_fml__c" },
  { label: "Customer Contact", fieldName: "Contact_Name_fml__c" },
  { label: "Project", fieldName: "Project_Name_fml__c" },
  { label: "Property", fieldName: "Property_Name__c" },
  { label: "Unit", fieldName: "Unit_name__c" },
  { label: "Milestone", fieldName: "milestone_name_fml__c" },
  { label: "Amount", fieldName: "Amount__c", type: "Currency" },
  { label: "Due date", fieldName: "Actual_Due_Date__c", type: "Date" },
  { label: "Status", fieldName: "Status__c", type: "Text" }
];

const colums = [
  { label: "Unit Sale", fieldName: "Name" },
  { label: "Project", fieldName: "Project_Name_fml__c" },
  { label: "Property", fieldName: "Property_Name_fml__c" },
  { label: "Unit", fieldName: "Unit_Name_fml__c" },
  { label: "Customer Contact", fieldName: "Contact_Name_fml__c" },
  { label: "Customer Company", fieldName: "Account_Name__c" },
  {
    label: "Unit Price",
    fieldName: "Unit_Price_after_Discount__c",
    type: "Currency"
  },
  {
    label: "Expected Handover Date",
    fieldName: "Expected_HandOver_Date__c",
    type: "Date"
  },
  { label: "Status", fieldName: "Status__c", type: "Text" }
];

export default class BatchCommunicationPPIsearch extends NavigationMixin(
  LightningElement
) {
  //Variables
  col = colum;
  cols = colums;
  @track allPpi = [];
  @track allUsales = [];
  @track data;
  @track error;
  @track totalRecountCount = 0;
  @track items = [];
  @track recordCount = 20;
  @track loadMoreStatus = "";
  @track targetDatatable;
  @track selectedRecordIds = [];

  @track isbatchforPPI = false;
  @track isbatchforUnitsale = false;
  varBACId;
  varNotiFor;
  @api objectApiName;
  @track FilterValues = {
    projectName: null,
    unitName: null,
    contactName: null,
    accountName: null,
    milestoneName: null,
    dueToDate: null,
    dueFromDate: null
  };
  

  //Wires
  @wire(CurrentPageReference)
  currentPageReferenceHandler(pageRef) {
    if (pageRef) {
      console.log("pageRef:", pageRef);
      // Get the query parameters
      const { state } = pageRef;
      const { c__varBACId, c__varNotiFor } = state;
      this.varBACId = c__varBACId;
      this.varNotiFor = c__varNotiFor;

      console.log('varNotiFor:', this.varNotiFor);
      console.log('isbatchforPPI:', this.isbatchforPPI);

      if (c__varNotiFor === "Payment Plan") {
        this.isbatchforPPI = true;
        console.log('Setting isbatchforPPI to true');
        this.loadAllPPIs();
      } else if (c__varNotiFor === "Unit Sale") {
        this.isbatchforUnitsale = true;
        console.log('Setting isbatchforUnitsale to true');
        this.loadAllUnitsales();
      }
    }
  }

  //Events
  //A function for handling a load more functionality, typically used in scenarios where you have a list of items and want to load more items incrementally
  handleLoadMore() {
    this.recordCount += 20; // Increase the record count by 20
    this.loadMoreStatus = "Loading"; // Set the loading status
    if (this.recordCount <= this.totalRecountCount) {
      // If there are more items to load
      this.data = this.items.slice(0, this.recordCount);
    } else {
      // If all items are loaded
      this.loadMoreStatus = ""; // Clear the loading status
    }
  }
  //A function to manage row selection in a table or data grid, where you can select individual rows or all rows, and deselect rows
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
        this.selectedRecordMap = {};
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
  // A function to set filters based on the details from an event, which are used for filtering wired ppis and unit sale records
  searchfilter(event) {
    this.FilterValues = {
      projectName: event.detail.project || null,
      unitName: event.detail.unit || null,
      contactName: event.detail.contact || null,
      accountName: event.detail.account || null,
      milestoneName: event.detail.milestone || null,
      dueFromDate: event.detail.dueFrom || null,
      dueToDate: event.detail.dueTo || null
    };

    if (this.varNotiFor === "Payment Plan") {
      console.log("FilterValues", JSON.stringify(this.FilterValues));
      this.loadPPI();
    } else if (this.varNotiFor === "Unit Sale") {
      this.loadUnitsales();
    }
  }
  //A method designed to update either Payment Plan records or Unit Sale records based on the context (this.varNotiFor) & navigate to batch communication record page
  handleAdditem() {
    if (this.selectedRecordIds.length === 0) {
      this.showToast(
        "Warning",
        "Please select at least 1 record to proceed",
        "warning"
      );
      return;
    }
    const varBACId = this.varBACId.trim();
    console.log("varBACId:", varBACId);
    console.log("selectedRecordIds:", this.selectedRecordIds);
    if (!varBACId || !varBACId.startsWith("a0r")) {
      this.showToast("error", "Error", "Invalid BAC ID");
      return;
    }
    if (this.varNotiFor === "Payment Plan") {
      updatePaymentPlanRecords({
        varBACId: varBACId,
        recordIds: this.selectedRecordIds
      })
        .then(() => {
          this.showToast(
            "success",
            "Success",
            "Payment Plan records updated successfully"
          );
          this[NavigationMixin.Navigate]({
            type: "standard__recordPage",
            attributes: {
              recordId: varBACId,
              objectApiName: "Batch_Communication__c",
              actionName: "view"
            }
          });
          return updateAddedItemsCheckbox({ recordId: varBACId });
        })
        .catch((error) => {
          this.showToast("error", "Error", error.body.message);
        });
    } else if (this.varNotiFor === "Unit Sale") {
      updateUnitSaleRecords({
        varBACId: varBACId,
        recordIds: this.selectedRecordIds
      })
        .then(() => {
          this.showToast(
            "success",
            "Success",
            "Unit Sale records updated successfully"
          );
          this[NavigationMixin.Navigate]({
            type: "standard__recordPage",
            attributes: {
              recordId: varBACId,
              objectApiName: "Batch_Communication__c",
              actionName: "view"
            }
          });
          return updateAddedItemsCheckbox({ recordId: varBACId });
        })
        .catch((error) => {
          this.showToast("error", "Error", error.body.message);
        });
    }
  }

  //Helper methods
  // A method to load all ppi s before applying any filters
  loadAllPPIs() {
    getppiforBatchCommunication({
      filters: this.FilterValues
    })
      .then((result) => {
        //this.allPpi = result;
        //this.data = this.allPpi;
        
        this.allPpi = result.map(record => ({
          ...record,
          linkName: `/${record.Id}`
        }));
        this.data = this.allPpi; // Assign mapped data to the table's data property
        this.error = undefined; // Clear any previous error

        
        this.processData(result);
      })
      .catch((error) => {
        this.error = error;
        console.error("Error retrieving Payment Plan Items:", error);
      });
  }
  // A method to load all unit sales before applying any filters
  loadAllUnitsales() {
    console.log('Inside load all unitsales');
    getunitSaleforBatchCommunication({
      filters: this.FilterValues
    })
      .then((result) => {
        this.allUsales = result;
        this.data = this.allUsales;
        this.processData(result);

      })
      .catch((error) => {
        this.error = error;
        console.error("Error retrieving Payment Plan Items:", error);
      });
  }
  // Depending on the value of this.varNotiFor, it calls either this.loadPPI() or this.loadUnitsales()
  async loadPPI() {
    try {
      const result = await this.getLoadMethod();
      if (result) {
        this.loadppisData(result);
      }
    } catch (error) {
      console.error("Error loading PPIs:", error);
    }
  }
  // Returns a promise from the getppiforBatchCommunication method, which fetches data based on the filters.
  async getLoadMethod() {
    console.log(
      "FilterValues inside getLoadMethod",
      JSON.stringify(this.FilterValues)
    );
    try {
      const result = await getppiforBatchCommunication({
        filters: this.FilterValues
      });
      console.log("Resolved loadMethod value:", result);
      return result;
    } catch (error) {
      console.error("Error fetching loadMethod:", error);
      throw error; // Re-throw the error to be caught in loadPPI
    }
  }
  // Executes the load method (promise), handles the result, and processes the data
  loadppisData(result) {
    this.allPpi = result;
    this.data = this.allPpi;
    console.log("all ppi inside load method:", this.data);
    this.processData(result);
  }
  // Depending on the value of this.varNotiFor, it calls this.loadUnitsales()
  async loadUnitsales() {
    try {
      const result = await this.getLoadMethodUS();
      if (result) {
        this.loadUSData(result);
      }
    } catch (error) {
      console.error("Error loading Unit Sales:", error);
    }
  }


  // Returns a promise from the getunitSaleforBatchCommunication method, which fetches data based on the filters.
  async getLoadMethodUS() {
    console.log(
      "FilterValues inside getLoadMethod", 
      JSON.stringify(this.FilterValues)
    );
    try {
      const result = await getunitSaleforBatchCommunication({
        filters: this.FilterValues
      });
      console.log("Resolved loadMethod value:", result);
      return result;
    } catch (error) {
      console.error("Error fetching loadMethod:", error);
      throw error; // Re-throw the error to be caught in loadPPI
    }
  }
  // Executes the load method (promise), handles the result, and processes the data
  loadUSData(result) {
    this.allUsales = result;
    this.data = this.allUsales;
    console.log("all ppi inside load method:", this.data);
    this.processData(result);
  }

  //  A method to add link to the record and calling the load initial data method
  processData(data) {
    console.log ('process data get all us',JSON.stringify(data));
    const result = JSON.parse(JSON.stringify(data));
    result.forEach((record) => {
      record.linkAccount = "/" + record.Id;
    });
    this.totalRecountCount = result.length;
    this.items = result;
    this.loadInitialData();
  }
  // A method responsible for loading the initial set of data to display, typically a subset of the total available data
  loadInitialData() {
    this.data = this.items.slice(0, this.recordCount);
    if (this.totalRecountCount > this.recordCount) {
      this.loadMoreStatus = "Load More";
    }
  }

  //Salesforce function calls
  // A method designed to display toast notifications using the ShowToastEvent in a Salesforce Lightning Web Component (LWC)
  showToast(variant, title, message) {
    const event = new ShowToastEvent({
      title: title,
      message: message,
      variant: variant
    });
    this.dispatchEvent(event);
  }
}