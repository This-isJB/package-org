/**
 * @module             : Real_Estate_Module
 * @description        : Payment Plan Amendment Functionality of Post Sale Transaction
 * @namespace          :
 * @author             : Nisha Tony
 * @group              : Post Sale Transaction Variation Agreement
 * @last modified on   : 05-29-2024
 * @last modified by   : Nisha Tony
 **/
import { LightningElement, wire, api, track } from "lwc";

//Salesforce functions
import { refreshApex } from "@salesforce/apex";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { deleteRecord } from "lightning/uiRecordApi";
import { createRecord } from "lightning/uiRecordApi";

//Apex class
import getppitems from "@salesforce/apex/PstAmendmentPaymentPlanRetrieve.getppitems";
import getppitemsInvoiced from "@salesforce/apex/PstAmendmentPaymentPlanRetrieve.getppitemsInvoiced";
import getreceivableItems from "@salesforce/apex/PstAmendmentPaymentPlanRetrieve.getreceivableItems";
import getPaymentPlanItems from "@salesforce/apex/PstAmendmentPaymentPlanRetrieve.getPaymentPlanItems";
import getmilestone from "@salesforce/apex/PstAmendmentPaymentPlanRetrieve.getmilestone";
import saveDraftValues from "@salesforce/apex/PstAmendmentPaymentPlanRetrieve.saveDraftValues";
import updatePendingAmountZeroFlag from "@salesforce/apex/PstAmendmentPaymentPlanRetrieve.updatePendingAmountZeroFlag";

//Salesforce object schema api names
import PROPOSED_MILESTONE from "@salesforce/schema/Payment_Plan_Item__c.Proposed_Milestone__c";

//Table columns
const actions = [{ label: "Delete", name: "delete" }];
const COLUMNS = [
  {
    label: "ID",
    fieldName: "linkName",
    type: "url",
    typeAttributes: {
      label: { fieldName: "Name" },
      target: "_self"
    }
  },
  {
    label: "Payment Plan Item",
    fieldName: "Payment_Plan_Item_Name__c",
    sortable: "true",
    editable: false,
    displayReadOnlyIcon: true
  },
  {
    label: "Amount",
    fieldName: "Total_Amount_Excluding_Tax__c",
    typeAttributes: {
      currencyCode: "EUR"
    },
    editable: false,
    displayReadOnlyIcon: true
  },
  {
    label: "Actual %",
    fieldName: "Installment_Percentage__c",
    editable: false,
    displayReadOnlyIcon: true
  },
  {
    label: "Actual Due Date",
    fieldName: "Actual_Due_Date__c",
    editable: false,
    displayReadOnlyIcon: true
  },
  {
    label: "Actual Milestone",
    fieldName: "milestone_name_fml__c",
    editable: false,
    displayReadOnlyIcon: true
  },
  {
    label: "Proposed %",
    fieldName: "Proposed__c",
    type: "percentage",

    editable: true,
    displayReadOnlyIcon: true
  },
  {
    label: "Proposed Milestone",
    fieldName: "Proposed_Milestone__c",
    type: "lookup",
    typeAttributes: {
      placeholder: "Choose Milestone",
      object: "Payment_Plan_Item__c",
      fieldName: PROPOSED_MILESTONE.fieldApiName,
      label: "Milestone",
      value: { fieldName: "Proposed_Milestone__c" },
      context: { fieldName: "Id" },
      variant: "label-hidden",
      name: "Milestone",
      fields: ["Milestone__c.Name"],
      target: "_self"
    },
    editable: false,
    cellAttributes: {
      class: { fieldName: "accountNameClass" }
    }
  },
  {
    label: "Proposed Amount Ex.Tax",
    fieldName: "Proposed_Amount__c",
    type: "currency",
    editable: true
  },
  {
    label: "Proposed Due Date",
    fieldName: "Proposed_Due_Date__c",
    type: "date-local",
    typeAttributes: {
      day: "numeric",
      month: "numeric",
      year: "numeric"
    },
    editable: true
  },
  {
    type: "action",
    typeAttributes: {
      rowActions: actions
    }
  }
];
const filter = {
  criteria: [
    {
      fieldPath: "Name",
      operator: "like",
      value: "HH%"
    }
  ]
};

export default class PpiDatatable extends LightningElement {
  //Variables
  columns = COLUMNS;
  filter = filter;
  showSpinner = false;
 // @track amounts = 0;
  unitsaleId;
  propertyId;
  unitId;
  contactId;
  accountId;
  offerId;
  enquiryId;
  taxPercent;
  paymentmasterId;
  ppiId;
  ppiItemName;
  ppiItemId;
  ppiItemAmount;
  ppiduedate;
  ppiPendingPercent;
  records;
  lastSavedData;
  data;
  picklistValues;
  picklistValues2;
  projectId;
  milespicklistValues;
  idToAmountMap = {};
  idToPercentMap = {};
  milestoneItemDataMap = {};
  ppiItemDataMap = {};
  receivableItemDataMap = {};
  privateChildren = {};
  @api recordId;
  @track draftValues = [];
  @track wiredtempitems = [];
  @track wiredInvoicedPpi;
  @track totalAmountInvoicedPpi = 0;
  @track totalPercentInvoicedPpi = 0;
  @track totalReceivableAmount;
  @track totalPayoutPercentage;
  @track ppiTotalAmount = 0;
  @track ppitempicklistvalues = [];
  @track totalRecAmountInt;
  @track calculatedSumOfAmounts;
  @track sumOfAmounts;
  @track pendingAmount = 0;
  @track pendingPpiAmount = 0;
  @track initialValue;
  @track milestoneIds = [];
  @track context;
  @track value;
  @track label;
  @track name;
  @track milestoneId;
  @track ppitems;
  @track error;
  @track milestonepicklistvalues = [];
  @track paymentpalnitemsvalue = [];

  @track lastDisplayOrder; // Variable to store the last Display_Order__c value
  @track isPendingAmountZero = false;
  
  //Wires
  /* 1. To get Payment plan items of status 'Invoiced' and calculating the value of total amount of those ppi s */
  @wire(getppitemsInvoiced, { recordId: "$recordId" })
  wiredPpiInvoicedFunction(result) {
    this.wiredInvoicedPpi = result; // stores the result object from the wire service in the component’s property wiredInvoicedPpi
    const { data } = result; 
    if (data) {
      
      //console.log("wired getppiinvoiced", data);
      this.totalAmountInvoicedPpi = data.reduce(
        (acc, record) => acc + record.Total_Amount_Excluding_Tax__c,
        0
      );

       //Calculating the Total Amount of Invoiced PPI:
      //console.log("Total Amount of Invoiced PPI:", this.totalAmountInvoicedPpi);
      this.pendingPpiAmount = this.calculatependingPpiAmount(data); //Calling calculatependingPpiAmount to Calculate the Pending PPI Amount
      // Calculating the Total Percentage of Invoiced PPI
      this.totalPercentInvoicedPpi = data.reduce(
        (acc, record) => acc + (record.Installment_Percentage__c || 0),
        0
      );
      /*
      console.log(
        "Total Percentage of Invoiced PPI:",
        this.totalPercentInvoicedPpi
      );
      */
    }
  }

  /* 2. To get Payment plan items of status 'Not invoiced' and 'Pending Verification' and displaying it for the lightning datatable */
  @wire(getppitems, { recordId: "$recordId" })
  wiredTempItemsFunction(result) {
    
    const { data, error } = result; 
    if (data) {
      this.wiredtempitems = result.data; // Store the result from the wire service in the component's property, wiredtempitems
      // Store the last Display_Order__c value
      if (this.wiredtempitems && this.wiredtempitems.length > 0) {
        this.lastDisplayOrder = this.wiredtempitems[this.wiredtempitems.length - 1].Name__r.Display_Order__c;
       // console.log('Last Display Order:', this.lastDisplayOrder);

        // Increment lastDisplayOrder by 1
        const incrementedLastDisplayOrder = parseInt(this.lastDisplayOrder, 10) + 1;
       // console.log('Incremented Last Display Order:', incrementedLastDisplayOrder);
        this.fetchPaymentPlanItemMasterWithLastOrder(incrementedLastDisplayOrder.toString());
    }

      // Create and store maps from the fetched data
      this.idToAmountMap = this.createIdToAmountMap(data);
      this.idToPercentMap = this.createIdToPercentMap(data);


      this.records = JSON.parse(JSON.stringify(data)); // Deep copy of the data to avoid mutating the original records
      //console.log("wired getppi", this.records);


      // Iterate over the records to modify each record as needed
      this.records.forEach((record) => {
        record.linkName = "/" + record.Id; // Add link to the record's Id
        record.accountNameClass = "slds-cell-edit"; // Add a class to the account name for styling
      });
      this.error = undefined; 

      // Store specific values from the records
      this.totalReceivableAmount = this.records[0]?.Total_Receivable_Amount__c;
      this.unitsaleId = this.records[0]?.Unit_Sale__c;
      this.projectId = this.records[0]?.Unit_Sale__r.Project__c;
      this.propertyId = this.records[0]?.Unit_Sale__r.Property__c;
      this.unitId = this.records[0]?.Unit_Sale__r.Unit__c;
      this.milestoneId = this.records[0]?.Milestone__c;
      this.contactId = this.records[0]?.Unit_Sale__r.Primary_Contact__c;
      this.accountId = this.records[0]?.Unit_Sale__r.Corporate_customer__c;
      this.offerId = this.records[0]?.Unit_Sale__r.Offer__c;
      this.enquiryId = this.records[0]?.Unit_Sale__r.Enquiry__c;
      this.taxPercent = this.records[0]?.Unit_Sale__r.Tax_Percent__c;

      // Perform calculations and store the results
      this.totalPayoutPercentage = this.calculateTotalPayoutPercentage(data);
      this.calculatedSumOfAmounts = this.calculateSumOfAmounts(data);
      this.pendingPpiAmount = this.calculatependingPpiAmount(data);
      this.ppiTotalAmount =
        this.calculatedSumOfAmounts + this.totalAmountInvoicedPpi;
    } else if (error) {
      this.error = error;
      this.records = undefined;
    } else {
      this.error = undefined;
      this.records = undefined;
    }
    this.lastSavedData = this.records; // Store the last saved data
    this.showSpinner = false; // Hide the spinner
  }

  fetchPaymentPlanItemMasterWithLastOrder(lastDisplayOrder) {
    // Your logic that depends on lastDisplayOrder being updated
   // console.log('Processing with lastDisplayOrder:', lastDisplayOrder);
    getPaymentPlanItems({ lastDisplayOrder })
    .then((result) => {
      this.paymentpalnitemsvalue = result; // Store the result from the wire service in the component's property, paymentpalnitemsvalue
      if (result) {
      //  console.log('Payment Item Master Records Order:', result);
        // Create picklist values from the fetched data and populate ppiItemDataMap
        this.picklistValues2 = result.map((item) => {
          // Populate ppiItemDataMap
          this.ppiItemDataMap[item.Id] = {
            amount: item.Amount_Excluding_Tax__c,
            name: item.Name
          };
          // Return picklist value
          return {
            label: item.Name,
            value: item.Id
          };
        });
        if (this.lastDisplayOrder) {
          console.log('Last Display Order from previous data:', this.lastDisplayOrder);
        }
      }
    })
    .catch((error) => {
      // Handle error
   //  console.error('Error fetching payment plan items:', error);
    });
    // Add your specific logic here
  }

  /* 3. To get Receivable Item details from the selected receivable item under PST record */
  @wire(getreceivableItems, { recordId: "$recordId" })
  picklistValuesResult(result) {
    this.ppitempicklistvalues = result; // Store the result from the wire service in the component's property, ppitempicklistvalues
    console.log("Raw Result:", JSON.stringify(this.ppitempicklistvalues));

    if (result.data) {
      // creates an array of picklist values (picklistValues) from the fetched data
      this.picklistValues = result.data.map((item) => ({
        label: item.Name__c, // Each item in result.data is mapped to an object with label (Name__c field) and value (Id field).
        value: item.Id
      }));
      /* creates a map (receivableItemDataMap) where each key is the item's Id, and the value is an object containing the
            amount (Amount_Excluding_Tax__c field) of that item.*/
      this.receivableItemDataMap = {};
      result.data.forEach((item) => {
        this.receivableItemDataMap[item.Id] = {
          amount: item.Amount_Excluding_Tax__c
          
        };
      });
    }
  }

  /* 4. To get Payment plan Item object details under PST record */
  /*
  @wire(getPaymentPlanItems)
  picklistValuesResult2(result) {
    this.paymentpalnitemsvalue = result; // Store the result from the wire service in the component's property, paymentpalnitemsvalue
    if (result.data) {
      // Create picklist values from the fetched data
      this.picklistValues2 = result.data.map((item) => ({
        label: item.Name,
        value: item.Id
      }));
      this.ppiItemDataMap = {};
      result.data.forEach((item) => {
        this.ppiItemDataMap[item.Id] = {
          amount: item.Amount_Excluding_Tax__c,
          name: item.Name 
        };
      });
    }
  }
  
  
  @wire(getPaymentPlanItems)
  picklistValuesResult2(result) {
      this.paymentpalnitemsvalue = result; // Store the result from the wire service in the component's property, paymentpalnitemsvalue
      if (result.data) {
        console.log('Payment Item Master Records Order:', result.data);
          // Create picklist values from the fetched data and populate ppiItemDataMap
          this.picklistValues2 = result.data.map((item) => {
              // Populate ppiItemDataMap
              this.ppiItemDataMap[item.Id] = {
                  amount: item.Amount_Excluding_Tax__c,
                  name: item.Name
              };
              // Return picklist value
              return {
                  label: item.Name,
                  value: item.Id
              };
          });
          if(this.lastDisplayOrder){
          console.log ('Last Display Order from previous data:',this.lastDisplayOrder);
          }
      } else if (result.error) {
          // Handle error
          console.error('Error fetching payment plan items:', result.error);
      }
  }
  
 */
  /* 5. To fetch all Milestone records from related Property of PST record */
  @wire(getmilestone, { recordId: "$recordId" })
  milestoneValuesResult(result) {
    this.milestonepicklistvalues = result; // Store the result from the wire service in the component's property,milestonepicklistvalues
    if (result.data) {
      this.milestoneIds = result.data.map((item) => item.Name); // Create an array of milestone names
      // Create picklist values from the fetched data
      this.milespicklistValues = result.data.map((item) => ({
        label: item.Name,
        value: item.Id
      }));
      // Create a map to store data related to each milestone item
      this.milestoneItemDataMap = {};
      result.data.forEach((item) => {
        this.milestoneItemDataMap[item.Id] = {
          amount: item.Amount_Excluding_Tax__c
        };
      });
    }
  }

  //Events
  /* Used for managing and storing items received as events (event.detail) in a structured way under this.privateChildren, organized by their name and guid */
  handleItemRegister(event) {
    event.stopPropagation(); // Prevents the event from propagating further up the DOM tree
    const item = event.detail; // Extracts the item detail from the event
    // Check if the privateChildren property has a property with the item's name
    if (!Object.prototype.hasOwnProperty.call(this.privateChildren, item.name))
      this.privateChildren[item.name] = {}; // If not, create an empty object for it
    this.privateChildren[item.name][item.guid] = item; // Add the item to the privateChildren under its name and GUID
  }

  /* A function to handle the change events in a Salesforce Lightning Web Component (LWC).*/
  handleChange(event) {
    event.preventDefault(); // Prevents the default action associated with the event from being executed
    this.showSpinner = true; // Sets the showSpinner property to true to indicate a loading state
  }

  /* A function to reset the component state to its previous state, typically before any unsaved changes were made by the user */
  handleCancel(event) {
    event.preventDefault();
    this.records = JSON.parse(JSON.stringify(this.lastSavedData)); // Resets the records to the last saved data
    this.handleWindowOnclick("reset"); // Calls the handleWindowOnclick method with 'reset' as the argument
    this.draftValues = []; 
  }

  /*  A function to handle events triggered when a cell in a data table or form is edited.*/
  handleCellChange(event) {
    event.preventDefault(); 
    this.updateDraftValues(event.detail.draftValues[0]); // Calls updateDraftValues method and passing the first item from draftValues
  }

  /* 5. A function to handle changes in values from various sources, typically through events */
  handleValueChange(event) {
    event.stopPropagation(); // Stops the event from propagating further up the DOM
    let dataReceived = event.detail.data; // Extracts data from the event
    let updatedItem;
    // Switch statement that checks the label property of the dataReceived object to determine how to process the change
    switch (dataReceived.label) {
      case "Milestone":
        //constructs an updatedItem object with the Id and Proposed_Milestone__c properties based on the context and value from dataReceived.
        updatedItem = {
          Id: dataReceived.context,
          Proposed_Milestone__c: dataReceived.value
        };
        this.setClassesOnData(
          dataReceived.context,
          "accountNameClass",
          "slds-cell-edit slds-is-edited"
        );
        break;
      default:
        this.setClassesOnData(dataReceived.context, "", "");
        break;
    }
    this.updateDraftValues(updatedItem); // Updates draft values with the updated item
    this.updateDataValues(updatedItem); // Updates data values with the updated item
  }

  /* A function to manage the editing process of a data item in Lightning Web Component. */
  handleEdit(event) {
    let dataReceived = event.detail.data; //extracts the data property from the event's detail, which contains information about the item being edited.
    //console.log("Data Received in ppi:", dataReceived);
    this.handleWindowOnclick(dataReceived.context); //Calls a method handleWindowOnclick with the context provided in the event data.
    //Switch statement to check the label property of the received data to determine what specific actions to take.
    switch (dataReceived.label) {
      case "Milestone":
        this.setClassesOnData(
          dataReceived.context,
          "accountNameClass",
          "slds-cell-edit"
        );
        break;
      default:
        this.setClassesOnData(dataReceived.context, "", "");
        break;
    }
  }

  /* A function to handle the save operation of draft values in a Lightning Web Component (LWC). 
        It validates the proposed amounts and percentages against certain conditions before proceeding with the save operation */
  handleSave(event) {
    event.preventDefault();
    this.draftValues = event.detail.draftValues;
    //console.log("--- check draft value--", this.draftValues);
  // Ensure totalPayoutPercentage is a valid number
    const totalPayoutPercentage = parseFloat(this.totalPayoutPercentage) || 0;
    const totalPercentInvoicedPpi =
      parseFloat(this.totalPercentInvoicedPpi) || 0;
    /*
    console.log(
      "Total Percentage of Invoiced PPI under handle save:",
      this.totalPercentInvoicedPpi
    );

    console.log(
      "Total percentage before saving :" + this.totalPayoutPercentage
    );
    */
    // Add both percentages and store the result in a variable
    const totalCombinedPercentage =
      totalPayoutPercentage + totalPercentInvoicedPpi;
    this.ppiPendingPercent = parseFloat(
      (100.0 - totalCombinedPercentage).toFixed(2)
    );
    console.log("Pending Percentage :" + this.ppiPendingPercent);
    const idToAmountMapdraft = {};
    const idToPercentMapdraft = {};
    let validAmount = true;
    let validPercentage = true;
    this.draftValues.forEach((item) => {
      console.log(`Processing item with Id: ${item.Id},
            Proposed Amount: ${item.Proposed_Amount__c}, 
            Proposed Percent: ${item.Proposed__c}`);
      // Parse and store Proposed Amount if available in draftvalue
      if (item.Proposed_Amount__c !== undefined) {
        // Ensure the value is a float and format it to 2 decimal places as a string
        const formattedAmount = parseFloat(item.Proposed_Amount__c).toFixed(2);
        idToAmountMapdraft[item.Id] = parseFloat(formattedAmount);
        //To calculate total amount doesnt exceed the required value
        const mergedIdToAmountMap = {
          ...this.idToAmountMap,
          ...idToAmountMapdraft
        };
        /*
        console.log(
          " Merged Id To Amount Map:",
          JSON.stringify(mergedIdToAmountMap)
        );
        */
        this.calculatedSumOfAmounts = parseFloat(
          Object.values(mergedIdToAmountMap)
            .reduce((total, amount) => total + amount, 0)
            .toFixed(2)
        );
        const totalRecAmountInt = parseFloat(
          this.totalReceivableAmount.toFixed(2)
        );
        this.pendingPpiAmount = parseFloat(
          (
            totalRecAmountInt -
            (this.calculatedSumOfAmounts + this.totalAmountInvoicedPpi)
          ).toFixed(2)
        );
        this.ppiTotalAmount = parseFloat(
          (this.calculatedSumOfAmounts + this.totalAmountInvoicedPpi).toFixed(2)
        );
        //Validation to check if amount exceeds total receivable amount
        if (this.ppiTotalAmount > this.totalReceivableAmount) {
          validAmount = false;
        }
      }
      // Parse and store Proposed Percent if available
      if (item.Proposed__c !== undefined) {
        //console.log(`Proposed Percent: ${item.Proposed__c}`); // Debug Statement
        idToPercentMapdraft[item.Id] = parseFloat(item.Proposed__c).toFixed(2);

        // To calculate if total percent from the draft values of datatable should not 100 percentage
        const mergedIdToPercentMap = {
          ...this.idToPercentMap,
          ...idToPercentMapdraft
        };
        console.log(
          " Merged Id To Percent Map:",
          JSON.stringify(mergedIdToPercentMap)
        );
        const valuesArray = Object.values(mergedIdToPercentMap); // ["12.00", "5", "5", "5", ..., "5"]
      //  console.log("VALUES ARRAY" + valuesArray);
        const total = valuesArray.reduce(
          // eslint-disable-next-line no-shadow
          (total, amount) => total + parseFloat(amount),
          0
        ); // Sum of all values
       // console.log("tOTAL %" + total);
        const newTotalPayoutPercentage = parseFloat(
          (total + this.totalPercentInvoicedPpi).toFixed(2)
        ); // Format to two decimal places and convert to float
       // console.log("NEW TOTAL %" + newTotalPayoutPercentage);
        // Assign the calculated new total payout percentage to the class-level variable
        this.newTotalPayoutPercentage = newTotalPayoutPercentage;
        console.log(
          "Total percentage inside handle save :" + newTotalPayoutPercentage
        );
        if (newTotalPayoutPercentage > 100) {
          validPercentage = false;
        }
      }
    });
    // Proceed with saving if validations pass for both amount and percentage entered in datatable
    if (validAmount && validPercentage) {
      this.SavingProcess();
    } else {
      let errorMessage = "";
      if (!validAmount) {
        errorMessage +=
          "PPI total amount " +
          this.ppiTotalAmount +
          " cannot be greater than total Receivable Amount " +
          this.totalReceivableAmount +
          ". ";
      }
      if (!validPercentage) {
        errorMessage +=
          "Total payout percentage " +
          this.newTotalPayoutPercentage +
          " cannot be greater than 100%.";
      }

      const toastEvent = new ShowToastEvent({
        title: "Error updating records",
        message: errorMessage,
        variant: "error"
      });
      this.dispatchEvent(toastEvent);
      //console.error("Error updating records:", errorMessage); // Log the error for debugging
    }
  }
  // A function to handle user-initiated actions on data table rows, specifically deleting a record
  handleRowAction(event) {
    const actionName = event.detail.action.name;
    const row = event.detail.row;
    if (actionName === "delete") {
      this.deleteRecord(row.Id);
    }
  }
  // Designed to delete a record based on its recordId. It uses Promises to handle the asynchronous deletion operation and shows a toast message to indicate success or failure.
  deleteRecord(recordId) {
    deleteRecord(recordId)
      .then(() => {
        // Success case
        this.dispatchEvent(
          new ShowToastEvent({
            title: "Success",
            message: "Record deleted successfully",
            variant: "success"
          })
        );
        refreshApex(this.records);
        refreshApex(this.wiredtempitems);
      })
      .catch((error) => {
        // Error case
       // console.error("Error deleting record:", error);
        this.dispatchEvent(
          new ShowToastEvent({
            title: "Error",
            message: "Error deleting record",
            variant: "error"
          })
        );
      });
  }
  //Sets ppiItemId and ppiItemName based on the input's value and the data map.
  namechange(event) {
    this.ppiItemId = event.target.value;
    this.ppiItemName = this.ppiItemDataMap[this.ppiItemId].name;
   // console.log("Payment Master Id :", this.ppiItemId);
  //  console.log("Payment Master Name :", this.ppiItemName);
  }
  //updates the ppiItemAmount property with the new value from the input
  amountchange(event) {
    this.ppiItemAmount = event.target.value;
  }
  //updates the ppiduedate property with the new value from the input
  duedatechange(event) {
    this.ppiduedate = event.target.value;
  }
  //updates the ppiId property with the new value from the input
  Typeonchange(event) {
    this.ppiId = event.target.value;
  }
  //updates the milestoneId property with the new value from the input
  milestonechange(event) {
    this.milestoneId = event.target.value;
    console.log("Milestone ID:", this.milestoneId);
  }
  //Saving process with new values when Add item button is clicked
  saved() {
   // console.log("total amount:", this.totalReceivableAmount);
  //  console.log("total%:", this.totalPayoutPercentage);
   // console.log("pending:", this.pendingPpiAmount);
   // console.log("Amount now typed:", this.ppiItemAmount);
  //  console.log("ppi item name: ", this.ppiItemName);
   // console.log("ppi item Id :", this.ppiItemId);
    //Saving should only occur if the amount typed is less than or equal to the pending amount
    if (this.ppiItemAmount <= this.pendingPpiAmount) {
      const installmentPercentage = parseFloat(
        ((this.ppiItemAmount / this.totalReceivableAmount) * 100).toFixed(2)
      );
    //  console.log("this %:", installmentPercentage);
      //Field Values for the new PPI to be created
      const fields = {
        Payment_Plan_Item_Name__c: this.ppiItemName,
        Proposed_Amount__c: this.ppiItemAmount,
        Post_Sale_Transaction__c: this.recordId,
        Proposed_Due_Date__c: this.ppiduedate,
        Receivable_Item__c: this.ppiId,
        Unit_Sale__c: this.unitsaleId,
        Proposed__c: installmentPercentage, // Assign the calculated percentage
        Proposed_Milestone__c: this.milestoneId,
        Project__c: this.projectId,
        Properties__c: this.propertyId,
        Units__c: this.unitId,
        Milestone__c: this.milestoneId,
        Contact__c: this.contactId,
        Enquiry__c: this.enquiryId,
        Offer__c: this.offerId,
        Tax_Percentage__c: this.taxPercent,
        Name__c: this.ppiItemId, // Set the item ID,
        Status__c: "Pending Verification"
      };
    //  console.log("total%:", this.totalPayoutPercentage);
    //  console.log("total amount:", this.calculatedSumOfAmounts);
    //  console.log("Milestone ID:", this.milestoneId);
    //  console.log("Fields:", JSON.stringify(fields));
      // Creating a new PPI record with fields mapped as above
      const recordInput = { apiName: "Payment_Plan_Item__c", fields };
      createRecord(recordInput)
        .then(() => {
        //  console.log("Tot Payout %  combo save" + this.totalPayoutPercentage);
        //  console.log("Tot amount" + this.calculatedSumOfAmounts);
        //  console.log(this.ppiItemName);
        //  console.log("picklistvals" + JSON.stringify(this.picklistValues));
          this.ppiItemName = "";
          this.ppitempicklistvalues = {};
        //  console.log("picklistvals" + JSON.stringify(this.picklistValues));
        //  console.log("new val", JSON.stringify(this.ppitempicklistvalues));
          this.ppiItemAmount = "";
          this.ppiduedate = "";
          const toastEvent = new ShowToastEvent({
            title: "Success",
            message: "Payment Plan Item created successfully!",
            variant: "success"
          });
          this.dispatchEvent(toastEvent);
          refreshApex(this.ppitempicklistvalues);
          refreshApex(this.records);
          return refreshApex(this.wiredtempitems);
        })
        .catch((error) => {
        //  console.error("Error creating Payment Plan Item:", error);
          const toastEvent = new ShowToastEvent({
            title: "Error",
            message:
              "Proposed amount cannot be greater than pending PPI Amount " +
              error.body.message,
            variant: "error"
          });
          this.dispatchEvent(toastEvent);
        });
    } else {
      const toastEvent = new ShowToastEvent({
        title: "Error updating records",
        message:
          "Proposed Amount " +
          this.ppiItemAmount +
          " cannot be greater than pending amount " +
          this.pendingPpiAmount,
        variant: "error"
      });
      this.dispatchEvent(toastEvent);
    }
  }
  // A method to clear or reset several properties (ppiItemName, picklistValues, ppitempicklistvalues, ppiItemAmount, ppiduedate) to their default or initial values.
  resetInputValues() {
    this.picklistValues = "";
    this.ppitempicklistvalues = {};
    this.ppiItemAmount = "";
    this.ppiduedate = "";
  }  
    

  //Helper methods
  //Designed to handle clicks outside a specific context or component, typically to close popups or handle other UI interactions
  handleWindowOnclick(context) {
    this.resetPopups("c-datatable-lookup", context);
  }
  //Designed to reset or handle elements based on markup and context parameters. 
  resetPopups(markup, context) {
    let elementMarkup = this.privateChildren[markup];
    if (elementMarkup) {
      Object.values(elementMarkup).forEach((element) => {
        element.callbacks.reset(context);
      });
    }
  }
  //Designed to calculate the total payout percentage based on the Proposed__c field from each record in the records array
  calculateTotalPayoutPercentage(records) {
    let totalPayoutPercentage = 0;
    records.forEach((record) => {
      totalPayoutPercentage += parseFloat(record.Proposed__c || 0);
    });
    // Convert the sum to a fixed number with two decimal places
    totalPayoutPercentage = parseFloat(totalPayoutPercentage.toFixed(2));
   // console.log("Tot Payout % " + totalPayoutPercentage);

    return totalPayoutPercentage;
  }
  //Designed to calculate and returns the sum of Proposed_Amount__c values from the records provided
  calculateSumOfAmounts(records) {
    let calculatedSumOfAmounts = 0;
    records.forEach((record) => {
      calculatedSumOfAmounts += record.Proposed_Amount__c || 0;
    });
    // Convert the sum to a fixed number with two decimal places
    calculatedSumOfAmounts = parseFloat(calculatedSumOfAmounts.toFixed(2));
   // console.log("Tot Proposed PPI Amount" + calculatedSumOfAmounts);
    return calculatedSumOfAmounts;
  }
  // Designed to calculate and returns the pending PPI amount based on the provided state values (totalReceivableAmount, calculatedSumOfAmounts, totalAmountInvoicedPpi
  calculatependingPpiAmount() {
    let pendingPpiAmount = 0;
  //  console.log("Tot receivable Amount " + this.totalReceivableAmount);
  //  console.log("Tot Proposed PPI Amount " + this.calculatedSumOfAmounts);
  //  console.log("Tot Invoiced PPI Amount " + this.totalAmountInvoicedPpi);
    pendingPpiAmount =
      this.totalReceivableAmount -
      (this.calculatedSumOfAmounts + this.totalAmountInvoicedPpi);
    pendingPpiAmount = Number(pendingPpiAmount.toFixed(2));
  //  console.log("Pending PPI Amount" + pendingPpiAmount);
    // Set the flag based on the pendingPpiAmount value. set ittrue when pending ppi amount is zero
        this.isPendingAmountZero = pendingPpiAmount === 0;
        console.log("isPendingAmountZero " + this.isPendingAmountZero);

        // Update the PendingAmountZero_Flag__c field in Salesforce
        this.updatePendingAmountZeroFlag(this.recordId, this.isPendingAmountZero);
    return pendingPpiAmount;
  }

  updatePendingAmountZeroFlag(recordId, isPendingAmountZero) {
    updatePendingAmountZeroFlag({ recordId: recordId, isPendingAmountZero: isPendingAmountZero })
        .then(() => {
    //        console.log('PendingAmountZero_Flag__c updated successfully');
        })
        .catch(error => {
    //        console.error('Error updating PendingAmountZero_Flag__c:', error);
        });
}
  //Designed to  create and returns a mapping where each record's Id is mapped to its Proposed_Amount__c field
  createIdToAmountMap(records) {
    const idToAmountMap = {};
    records.forEach((item) => {
      idToAmountMap[item.Id] = item.Proposed_Amount__c;
    });
  //  console.log("Proposed Amount Id map:", JSON.stringify(idToAmountMap));
    return idToAmountMap;
  }
  //Designed to create a mapping (idToPercentMap) where each key is the Id of a record from the records array, and the value is the Proposed__c field of that record
  createIdToPercentMap(records) {
    const idToPercentMap = {};
    records.forEach((item) => {
      idToPercentMap[item.Id] = item.Proposed__c;
    });
  //  console.log("Proposed Percent Id map:", JSON.stringify(idToPercentMap));
    return idToPercentMap;
  }
  // Designed to update the records stored in this.records with new values provided in an updateItem
  updateDataValues(updateItem) {
  //  console.log('Inside update data value');
    let copyData = JSON.parse(JSON.stringify(this.records));
    copyData.forEach((item) => {
      if (item.Id === updateItem.Id) {
        for (let field in updateItem) {
          if (updateItem.hasOwnProperty(field)) {
          item[field] = updateItem[field];
          }
        }
      }
    });
    this.records = [...copyData];
  }
//Designed to update the draftValues array with the values from updateItem
  updateDraftValues(updateItem) {
  //  console.log('Inside update draft value');
    let draftValueChanged = false;
    let copyDraftValues = JSON.parse(JSON.stringify(this.draftValues));
    copyDraftValues.forEach((item) => {
      if (item.Id === updateItem.Id) {
       for (let field in updateItem) {
          if (updateItem.hasOwnProperty(field)) {
          item[field] = updateItem[field];
          }
        }
        draftValueChanged = true;
      }
    });
    if (draftValueChanged) {
      //means an existing item was updated, so it assigns the updated copyDraftValues back to this.draftValues
      this.draftValues = [...copyDraftValues];
    } else {
      this.draftValues = [...copyDraftValues, updateItem];
    }
  }
//Designed to update a specific field (fieldName) with a new value (fieldValue) in the this.records array based on the record's Id.
  setClassesOnData(id, fieldName, fieldValue) {
    this.records = JSON.parse(JSON.stringify(this.records));
    this.records.forEach((detail) => {
      if (detail.Id === id) {
        detail[fieldName] = fieldValue;
      }
    });
  }
  //Designed to handle the saving process of draft values in a Lightning Web Component.
  SavingProcess() {
    this.showSpinner = true;
    saveDraftValues({ data: this.draftValues })
      .then(() => {
        this.dispatchEvent(
          new ShowToastEvent({
            title: "Success",
            message: "Payment Plan Item updated successfully",
            variant: "success"
          })
        );
        /*
        refreshApex(this.ppitempicklistvalues);

        refreshApex(this.wiredtempitems).then(() => {
          this.records.forEach((record) => {
            record.accountNameClass = "slds-cell-edit";
          });
          
          
        });
        */
        refreshApex(this.ppitempicklistvalues);

        refreshApex(this.wiredtempitems);
        this.draftValues = [];
        this.showSpinner = false;
       
      })
      .catch((error) => {
        // Log the full error response to the console
        console.log("Error: ", JSON.stringify(error));

        /// Extract meaningful error message
        let errorMessage = "An error occurred";
        if (error.body && error.body.message) {
            errorMessage = error.body.message;
        } else if (error.message) {
            errorMessage = error.message;
        } else if (typeof error === "string") {
            errorMessage = error;
        } else if (error instanceof Proxy) {
            // Handle Proxy objects
            errorMessage = "Error is a Proxy object. See console for details.";
            console.log("Proxy Error Details:", JSON.stringify(error));
        }

         // Display the error message in a toast notification   
        this.dispatchEvent(
          new ShowToastEvent({
            title: "Error",
            message: errorMessage,
            variant: "error"
          })
        );
        console.log("Error: " + JSON.stringify(error));
        this.showSpinner = false;
      });
      
  }

  //Salesforce function calls
  // This lifecycle hook is called every time the component is rendered or re-rendered due to changes in state, attributes, or data
  renderedCallback() {
    if (!this.isComponentLoaded) {
      window.addEventListener("click", (evt) => {
        this.handleWindowOnclick(evt);
      });
      this.isComponentLoaded = true;
    }
  }
  //called when the component is removed from the DOM.
  disconnectedCallback() {
    window.removeEventListener("click", () => {});
  }

  //Getter Methods
  //A method that computes pending ppi amount each time the component is rendered
  get pendingAmountIsNotZero() {
    /*
    console.log(
      "Pending Amount inside getpendingAmountIsNotZero:",
      this.pendingPpiAmount
    );
    */
    return this.pendingPpiAmount !== 0;
  }
}