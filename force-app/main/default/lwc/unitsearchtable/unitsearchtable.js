/**
 * @module             : Real_Estate_Module
 * @description        : LWC component used to search for available units and select them and shortlist , create sales proposal and offers
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Search Page
 * @last modified on   : 12-20-2024
 * @last modified by   : SREERAM.R
 **/
import { LightningElement, wire, track } from "lwc";

//Salesforce functions
import { updateRecord } from "lightning/uiRecordApi";
import { CurrentPageReference } from "lightning/navigation";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { NavigationMixin } from "lightning/navigation";

//Apex classes
import getunits from "@salesforce/apex/UnitsearchDynamicSoql.getunits";
import getSelectedUnits from "@salesforce/apex/GetSelectedUnitsUnitSearch.getSelectedUnits";
import createProposalWithSelectedUnits from "@salesforce/apex/CreateSalesProposal.createProposalWithSelectedUnits";
import createOfferWithSelectedUnits from "@salesforce/apex/CreateOffer.createOfferWithSelectedUnits";
import createPAU from "@salesforce/apex/batchApexPAU.createPAU";
import getUnitsPau from "@salesforce/apex/PauUnitSearchDataRetrieve.getUnits";
import getParkingUnits from "@salesforce/apex/GetParkingUnitsUnitSearch.parkingUnitsWire";

//Salesforce object schema api names
import ID_FIELD from "@salesforce/schema/Units__c.Id";
import ENQUIRY_FIELD from "@salesforce/schema/Units__c.Enquiry__c";
import OPPORTUNITY_FIELD from "@salesforce/schema/Units__c.Opportunity__c";
import PROPERTY_ATTRIBUTE_UPDATE_OBJECT from "@salesforce/schema/Property_Attribute_Update__c";
import ENQUIRY_OBJECT from "@salesforce/schema/Enquiry__c";
import STAGE_NAME from "@salesforce/schema/Enquiry__c.Stage__c";
import UNIT_NAME_FIELD from "@salesforce/schema/Units__c.Name";
import PARENT_FIELD from "@salesforce/schema/Units__c.Default_Payment_Plan__c";
import ENQUIRY_ID_FIELD from "@salesforce/schema/Enquiry__c.Id";
// import ID_FIELD from "@salesforce/schema/pfxisvs__Units__c.Id";
// import ENQUIRY_FIELD from "@salesforce/schema/pfxisvs__Units__c.Enquiry__c";
// import OPPORTUNITY_FIELD from "@salesforce/schema/pfxisvs__Units__c.Opportunity__c";
// import PROPERTY_ATTRIBUTE_UPDATE_OBJECT from "@salesforce/schema/pfxisvs__Property_Attribute_Update__c";
// import ENQUIRY_OBJECT from "@salesforce/schema/pfxisvs__Enquiry__c";
// import STAGE_NAME from "@salesforce/schema/pfxisvs__Enquiry__c.Stage__c";
// import UNIT_NAME_FIELD from "@salesforce/schema/pfxisvs__Units__c.Name";
// import PARENT_FIELD from "@salesforce/schema/pfxisvs__Units__c.Default_Payment_Plan__c";
// import ENQUIRY_ID_FIELD from "@salesforce/schema/pfxisvs__Enquiry__c.Id";
//Table columns
// const colum = [
//   {
//     label: "Property Picture",
//     type: "customPictureType",
//     initialWidth: 110,
//     typeAttributes: { pictureUrl: { fieldName: "propertyImage__c" } },
//     cellAttributes: { alignment: "center" }
//   },
//   { label: "Unit", fieldName: "Name", initialWidth: 150 },
//   { label: "Unit Type", fieldName: "Type__c", initialWidth: 110 },
//   { label: "Unit View", fieldName: "View__c", initialWidth: 120 },
//   { label: "Status", fieldName: "Status__c", initialWidth: 130 },
//   { label: "Bedrooms", fieldName: "Bedrooms__c", initialWidth: 130 },
//   {
//     label: "Unit Price",
//     fieldName: "Unit_Price__c",
//     type: "Currency",
//     initialWidth: 110
//   },
//   { label: "Property", fieldName: "PropertyName__c", initialWidth: 150 },
//   { label: "Total Area", fieldName: "Total_Area__c", initialWidth: 150 },
//   {
//     label: "Tax Value",
//     fieldName: "Tax_Value__c",
//     type: "Currency",
//     initialWidth: 110
//   },
//   {
//     label: "Total Price",
//     fieldName: "Unit_Price_Including_Tax__c",
//     type: "Currency",
//     initialWidth: 150
//   },
//   {
//     label: "Parking Units",
//     type: "button",
//     initialWidth: 80,
//     typeAttributes: {
//       label: "P",
//       name: "view_details",
//       title: "Click to Add Parking Units",
//       disabled: false,
//       value: "view_details",
//       variant: "brand"
//     }
//   }
// ];
// const colums = [
//   { label: "Unit", fieldName: "Name" },
//   { label: "Unit Price", fieldName: "Unit_Price__c", type: "Currency" },
//   {
//     label: "Payment Plan Template",
//     fieldName: "Default_Payment_Plan__c",
//     type: "Lookup"
//   }
// ];
// const columns = [
//   { label: "Unit", fieldName: "Name" },
//   { label: "Unit Price", fieldName: "Unit_Price__c" },
//   { label: "Parking Type", fieldName: "Parking_Type__c" }
// ];
const colum = [
  // {
  //   label: "Property Picture",
  //   type: "customPictureType",
  //   initialWidth: 110,
  //   typeAttributes: { pictureUrl: { fieldName: "pfxisvs__propertyImage__c" } },
  //   cellAttributes: { alignment: "center" }
  // },
  { label: "Unit", fieldName: "Name", initialWidth: 150 },
  { label: "Unit Type", fieldName: "pfxisvs__Type__c", initialWidth: 110 },
  { label: "Unit View", fieldName: "pfxisvs__View__c", initialWidth: 120 },
  { label: "Status", fieldName: "pfxisvs__Status__c", initialWidth: 130 },
  { label: "Bedrooms", fieldName: "pfxisvs__Bedrooms__c", initialWidth: 130 },
  {
    label: "Unit Price",
    fieldName: "pfxisvs__Unit_Price__c",
    type: "Currency",
    initialWidth: 110
  },
  { label: "Project", fieldName: "pfxisvs__Project_Name__c", initialWidth: 150 },
  { label: "Property", fieldName: "pfxisvs__PropertyName__c", initialWidth: 150 },
  { label: "Total Area", fieldName: "pfxisvs__Total_Area__c", initialWidth: 150 },
  {
    label: "Tax Value",
    fieldName: "pfxisvs__Tax_Value__c",
    type: "Currency",
    initialWidth: 110
  },
  {
    label: "Total Price",
    fieldName: "pfxisvs__Unit_Price_Including_Tax__c",
    type: "Currency",
    initialWidth: 150
  }
  // ,
  // {
  //   label: "Parking Units",
  //   type: "button",
  //   initialWidth: 80,
  //   typeAttributes: {
  //     label: "P",
  //     name: "view_details",
  //     title: "Click to Add Parking Units",
  //     disabled: false,
  //     value: "view_details",
  //     variant: "brand"
  //   }
  // }
];

const colums = [
  { label: "Unit", fieldName: "Name" },
  { label: "Unit Price", fieldName: "pfxisvs__Unit_Price__c", type: "Currency" },
  {
    label: "Payment Plan Template",
    fieldName: "pfxisvs__Default_Payment_Plan__c",
    type: "Lookup"
  }
];

const columns = [
  { label: "Unit", fieldName: "Name" },
  { label: "Unit Price", fieldName: "pfxisvs__Unit_Price__c" },
  { label: "Parking Type", fieldName: "pfxisvs__Parking_Type__c" }
];

export default class unitsearchtable extends NavigationMixin(LightningElement) {
  connectedCallback () {
    this.FilterValues = {
      unitType: null,
      bedrooms: null,
      minPrice: null,
      maxPrice: null,
      property: null,
      view: null,
      maxArea: null,
      minArea: null,
      floorNumber: null,
      furnishStatus: null,
      unitStatus: null,
      unitName: null
    };
  }
  //Variables
  @track FilterValues = {};
  accounts = [];
  createOfferSalesProposalData = {};
  @track selectedRecordIds = [];
  @track selectedParkingRecordCheck = [];
  @track selectedParkingRecordIds = [];
  wiredRecords;
  fields = [UNIT_NAME_FIELD, PARENT_FIELD];
  @track data;
  @track error;
  @track items = [];
  @track recordCount = 20;
  @track loadMoreStatus = "";
  @track totalRecountCount = 0;
  @track targetDatatable;
  @track allUnits = [];
  selectdunitsforpaymentplanset = [];
  prefId;
  cols = colums;
  col = colum;
  column = columns;
  visibleProducts = [];
  selectedRecordMap = {};
  selectedParkingRecordMap = {};
  unitParkingRecordMap = {};
  selectedUnits;
  objectApiName;
  varPAUId;
  activityType;
  enquiryId;
  opportunityId;
  isPropertyAttributeUpdate = false;
  isEnquiry = false;
  records;
  @track isModalOpen = false;
  @track parkingModalClass = "slds-hide";
  selectedUnitId;
  wiredParkingUnits;
  wiredParkingUnitsRecords;
  parkingUnitsSelected = [];

  //Wires
  //get page reference values passed from detail page button from which this lwc page is opened
  @wire(CurrentPageReference)
  currentPageReferenceHandler (pageRef) {
    if (pageRef) {
      const { state } = pageRef;
      const { c__varPAUId, c__activityType, c__objectApiName, c__enqRecordId, c__opportunityRecordId } =
        state;
      if (c__objectApiName === ENQUIRY_OBJECT.objectApiName) {
        this.isEnquiry = c__objectApiName === ENQUIRY_OBJECT.objectApiName;
        this.enquiryId = c__enqRecordId;
        this.objectApiName = "Enquiry__c";
        this.loadunits();
      } else if (
        //c__objectApiName === PROPERTY_ATTRIBUTE_UPDATE_OBJECT.objectApiName
        c__objectApiName === 'Property_Attribute_Update__c'
      ) {
        this.isPropertyAttributeUpdate =
        //  c__objectApiName === PROPERTY_ATTRIBUTE_UPDATE_OBJECT.objectApiName;
        c__objectApiName === 'Property_Attribute_Update__c';
        this.varPAUId = c__varPAUId;
        this.activityType = c__activityType;
        this.objectApiName = "Property_Attribute_Update__c";
        this.createPauUnits();
      } else if (c__objectApiName === 'Opportunity') {
        this.isEnquiry = c__objectApiName
        this.opportunityId = c__opportunityRecordId;
        this.objectApiName = "Opportunity";
        this.loadunits();
      }
    }
  }

  //select units according to filter values
  @wire(getSelectedUnits, {
    unitIds: "$selectedRecordIds"
  })
  getSelectedUnitsWire (value) {
    this.wiredRecords = value;
    const { data, error } = value;
    if (data) {
      this.records = data;
      this.error = undefined;
    } else if (error) {
      this.error = error;
      this.records = undefined;
    }
  }

  //get parking units related to the property of the unit selected
  @wire(getParkingUnits, { recordId: "$selectedUnitId" })
  wiredParkingUnt (result) {
    const excludedKey = this.selectedUnitId;
    for (const key in this.unitParkingRecordMap) {
      if (key !== excludedKey) {
        const parkingUnits = this.unitParkingRecordMap[key];
        for (const id of parkingUnits) {
          if (!this.parkingUnitsSelected.includes(id)) {
            this.parkingUnitsSelected.push(id);
          }
        }
      }
    }
    this.wiredParkingUnits = result;
    if (result.data) {
      this.wiredParkingUnitsRecords = result.data.filter((record) => {
        return !this.parkingUnitsSelected.includes(record.Id);
      });
    }
    this.parkingUnitsSelected = [];
  }

  //Events
  //event helps in loading ore units for lazy loading
  handleLoadMore () {
    this.recordCount += 20; // Increase the record count
    this.loadMoreStatus = "Loading"; // Show loading spinner

    // Check if there are more items to load
    if (this.recordCount <= this.totalRecountCount) {
      this.data = this.items.slice(0, this.recordCount);
    } else if (this.recordCount > this.totalRecountCount && this.totalRecountCount > 20) {
      this.data = this.items.slice(0, this.totalRecountCount);
    } else {
      // No more data to load
      this.loadMoreStatus = "";
      //this.data = this.items.slice(0, this.totalRecountCount);
    }
  }

  //event to open modal pop up to select parking units
  handleRowAction (event) {
    const actionName = event.detail.action.name;
    if (actionName === "view_details") {
      this.selectedUnitId = event.detail.row.Id;
      if (this.selectedUnitId) {
        if (this.unitParkingRecordMap[this.selectedUnitId]) {
          const selectedParkingRecordIds =
            this.unitParkingRecordMap[this.selectedUnitId];
          this.selectedParkingRecordCheck = selectedParkingRecordIds;
        }
      }
      this.showParkingModal();
    }
  }

  //method to handle selected units
  handleRowSelection (event) {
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

  //method to handle parking units selected
  handleRowSelectionParkingUnits (event) {
    const selectedRows = event.detail.selectedRows;
    JSON.stringify();
    switch (event.detail.config.action) {
      case "selectAllRows":
        this.selectedParkingRecordMap = {};
        selectedRows.forEach((row) => {
          this.selectedParkingRecordMap[row.Id] = true;
        });
        break;

      case "rowSelect":
        selectedRows.forEach((row) => {
          this.selectedParkingRecordMap[row.Id] = true;
        });
        break;

      case "rowDeselect":
        // alert('rowDeselect');
        for (const id in this.selectedParkingRecordMap) {
          if (!selectedRows.find((selectedRow) => selectedRow.Id === id)) {
            delete this.selectedParkingRecordMap[id];
          }
        }
        // alert(JSON.stringify(this.selectedRecordMap));
        break;

      case "deselectAllRows":
        // alert('deselectAllRows');
        for (const id in this.selectedParkingRecordMap) {
          if (!selectedRows.find((selectedRow) => selectedRow.Id === id)) {
            delete this.selectedParkingRecordMap[id];
          }
        }
        break;

      default:
        break;
    }
    this.selectedParkingRecordIds = Object.keys(this.selectedParkingRecordMap);
    if (event.detail.config.action) {
      this.unitParkingRecordMap[this.selectedUnitId] = Object.keys(
        this.selectedParkingRecordMap
      );
    }
  }

  //event from filter component to pass filter values to variables
  searchfilter (event) {
    this.FilterValues = {

      property: event.detail.property || null,
      unitType: event.detail.type || null,
      view: event.detail.view || null,
      maxPrice: event.detail.pricemax || 987456123,
      minPrice: event.detail.pricemin || 0,
      maxArea: event.detail.areamax || 987456123,
      minArea: event.detail.areamin || 0,
      floorNumber: event.detail.floor || null,
      bedrooms: event.detail.bedroom || null,
      furnishStatus: event.detail.furnished || null,
      unitName: event.detail.name || null,
      project: event.detail.project || null
    };

    console.log("objectApiName : " + this.objectApiName);
    if (this.objectApiName === "Enquiry__c") {
      this.loadunits();
    } else if (this.objectApiName === "Property_Attribute_Update__c") {
      this.createPauUnits();
    } else if (this.objectApiName === 'Opportunity') {
      this.loadunits();
    }
    console.log(event.detail);
    console.log("FilterValues", JSON.stringify(this.FilterValues));
  }

  //close set payment plan pop up
  closeModal () {
    this.isModalOpen = false;
  }

  //submit set payment plan pop up
  submitDetails () {
    this.isModalOpen = false;
  }

  //event used to shortlist units and redirect to enquiry
  handleClick () {
    if (this.selectedRecordIds.length === 0) {
      this.showToast(
        "Warning",
        "Please select at least 1 unit to proceed",
        "warning"
      );
      return;
    }
    const recordInputs = this.selectedRecordIds.map((itemId) => {
      const fields = {};
      fields[ID_FIELD.fieldApiName] = itemId;
      fields[ENQUIRY_FIELD.fieldApiName] = this.enquiryId;
      fields[OPPORTUNITY_FIELD.fieldApiName] = this.opportunityId;
      return { fields };
    });
    // alert(JSON.stringify(recordInputs));
    const unitPromises = recordInputs.map((recordInput) =>
      updateRecord(recordInput, { ifUnmodifiedSince: this.lastModifiedDate })
    );
    Promise.all(unitPromises)
      .then(() => {
        this.showToast(
          "Success",
          "Selected Units are shortlisted successfully",
          "success"
        );
        if (this.enquiryId) {
          this[NavigationMixin.Navigate]({
            type: "standard__recordPage",
            attributes: {
              recordId: this.enquiryId,
              actionName: "view"
            }
          });
        }
        if (this.opportunityId) {
          this[NavigationMixin.Navigate]({
            type: "standard__recordPage",
            attributes: {
              recordId: this.opportunityId,
              actionName: "view"
            }
          });
        }
      })
      .catch(() => {
        this.showToast("Error", "Error shortlisting unit", "error");
      });
    this.updateEnquiryShortlisted();
  }

  //Event to create sales proposal with selected unit and redirect to sales proposal if only one is created and redirect to enquiry if multiple are created
  handleClickProposal () {
    if (this.selectedRecordIds.length <= 0) {
      this.showToast(
        "Warning",
        "Please select at least 1 unit to proceed",
        "warning"
      );
      return;
    }
    const createOfferSalesProposalData = {
      enqRecordId: this.enquiryId,
      enquiry: "Sales Proposal",
      opportunity : this.opportunityId,
      selectedIds: this.selectedRecordIds
    };
    createProposalWithSelectedUnits({
      createOfferSalesProposalData: createOfferSalesProposalData
    })
      .then((result) => {
        console.log("Sales Proposal Created:", result);
        const salesProposalId = result;
        this.showToast(
          "Success",
          "Sales Proposal created successfully",
          "success"
        );
        this[NavigationMixin.Navigate]({
          type: "standard__recordPage",
          attributes: {
            recordId: salesProposalId,
            actionName: "view"
          }
        });
      })
      .catch((error) => {
        console.error("Error creating Sales Proposal:", error);
        this.showToast("Error", "Error creating Sales Proposal", "error");
      });
  }

  //event to create offer for selected units and redirect to new offer if one one is created and to enquiry if multiple are created
  handlePurchase () {
    if (this.selectedRecordIds.length <= 0) {
      this.showToast(
        "Warning",
        "Please select at least 1 unit to proceed",
        "warning"
      );
      return;
    }
    const createOfferSalesProposalData = {
      enqRecordId: this.enquiryId,
      enquiry: encodeURIComponent(this.enquiryValue),
      opportunity : this.opportunityId,
      selectedIds: this.selectedRecordIds,
      selectedUnitsParkingUnitsMap: this.unitParkingRecordMap
    };
    createOfferWithSelectedUnits({
      createOfferSalesProposalData: createOfferSalesProposalData
    })
      .then((result) => {
        console.log("Offer Created:", result);
        this.showToast("Success", "Reservation created successfully", "success");
        if (this.selectedRecordIds.length > 1) {
          this[NavigationMixin.Navigate]({
            type: "standard__recordPage",
            attributes: {
              recordId: this.enquiryId,
              actionName: "view"
            }
          });
        } else {
          const offerId = result[0];
          this[NavigationMixin.Navigate]({
            type: "standard__recordPage",
            attributes: {
              recordId: offerId,
              actionName: "view"
            }
          });
        }
      })
      .catch((error) => {
        console.error("Error creating Offer:", error);
        this.showToast("Error", "Error creating Offer", "error");
      });
  }

  //set payment plan option pop up open
  handleSetPurchasePlanOption () {
    if (this.selectedRecordIds.length <= 0) {
      this.showToast(
        "Warning",
        "Please select at least 1 unit to proceed",
        "warning"
      );
      return;
    }
    this.isModalOpen = true;
  }

  //Navigating to newly created PAU record , Calling the batchApexPau apex class and sending parameters amd closing search tab
  handleInvokeBatchJob () {
    this[NavigationMixin.Navigate]({
      type: "standard__recordPage",
      attributes: {
        recordId: this.varPAUId,
        objectApiName: "Property_Attribute_Update__c",
        actionName: "view"
      }
    });
    this.callApexMethod(
      this.selectedRecordIds,
      this.varPAUId,
      this.activityType
    );
  }

  //closes parking modal pop up and clears values in variables
  closeParkingModal () {
    this.parkingModalClass = "slds-hide";
    this.wiredParkingUnitsRecords = {};
    this.selectedParkingRecordIds = {};
    this.selectedParkingRecordMap = {};
    this.selectedUnitId = "";
    this.selectedParkingRecordCheck = {};
  }

  //Helper methods
  //used to call getLoadEnquiryMethod and call loadUnitsData method
  loadunits () {
    let loadMethod = this.getLoadEnquiryMethod();
    this.loadUnitsData(loadMethod);
  }

  //used to call getLoadMethod and call loadUnitsData method
  createPauUnits () {
    let loadMethod = this.getLoadMethod();
    this.loadUnitsData(loadMethod);
  }

  //used to set filter values to local variable
  getLoadEnquiryMethod () {
    let loadMethod;
    console.log("FilterValues", JSON.stringify(this.FilterValues));
    loadMethod = getunits({
      filterValues: this.FilterValues
    });
    return loadMethod;
  }

  //getting units for pst passed on activity type
  getLoadMethod () {
    const activityType = this.activityType;
    let unitStatus;

    if (activityType === "Update") {
      unitStatus = "All";
    } else if (activityType === "Block") {
      //unitStatus = "AvailableBlocked";
      unitStatus = "Available";
    } else if (activityType === "Unblock") {
      unitStatus = "Blocked";
    } else if (activityType === "Release") {
      unitStatus = "Available";
    }

    return getUnitsPau({
      filterValues: this.FilterValues,
      unitStatus: unitStatus
    });
  }

  //format units and pass
  loadUnitsData (loadMethod) {
    if (loadMethod) {
      loadMethod
        .then((result) => {
          if (result) {
            // Process and update the data
            this.allUnits = result; // Update allUnits with the filtered data
            console.log("all units inside load method:", this.allUnits);
            this.processData(result);
          }
        })
        .catch((error) => {
          console.error("Error retrieving Units:", error);
        });
    }
  }

  //used to make the id column in table as a link
  processData (data) {
    const result = JSON.parse(JSON.stringify(data));
    result.forEach((record) => {
      record.linkAccount = "/" + record.Id;
    });
    this.totalRecountCount = result.length;
    this.items = result;
    this.loadInitialData();
  }

  //use for lazy loadingd
  loadInitialData () {
    this.data = this.items.slice(0, this.recordCount);
    if (this.totalRecountCount > this.recordCount) {
      // More data is available, enable "Load More" action
      this.loadMoreStatus = "Load More";
    }
  }

  //enquiry record stage updated to shortlisted units
  updateEnquiryShortlisted () {
    const recordInput = {
      fields: {
        [ENQUIRY_ID_FIELD.fieldApiName]: this.enquiryId,
        [STAGE_NAME.fieldApiName]: "Shortlist Units"
      }
    };
    updateRecord(recordInput)
      .then(() => { })
      .catch(() => { });
  }

  //method to create property attribute update record
  callApexMethod (selectedRecordIds, varPAUId, activityType) {
    createPAU({ selectedRecordIds, varPAUId, activityType })
      .then((result) => {
        console.log("result:" + result);
      })
      .catch(() => {
        // Handle any errors
      });
  }

  //to open parking modal
  showParkingModal () {
    this.parkingModalClass = "slds-show";
  }

  //Salesforce function calls
  showToast (title, message, variant) {
    const toastEvent = new ShowToastEvent({
      title: title,
      message: message,
      variant: variant
    });
    this.dispatchEvent(toastEvent);
  }

  //Used to close search page and go back to enquiry record
  closetab () {
    if (this.enquiryId) {
      this[NavigationMixin.Navigate]({
        type: "standard__recordPage",
        attributes: {
          recordId: this.enquiryId,
          actionName: "view"
        }
      });
    }
    if (this.opportunityId) {
      this[NavigationMixin.Navigate]({
        type: "standard__recordPage",
        attributes: {
          recordId: this.opportunityId,
          actionName: "view"
        }
      });
    }
    if(this.varPAUId){
      this[NavigationMixin.Navigate]({
        type: "standard__recordPage",
        attributes: {
          recordId: this.varPAUId,
          actionName: "view"
        }
      });
    }
  }
}