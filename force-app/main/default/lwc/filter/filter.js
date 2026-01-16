/**
 * @module             : Real_Estate_Module
 * @description        : LWC component used to filter units displayed in unit search component
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Unit Search
 * @last modified on   : 12-08-2024
 * @last modified by   : SREERAM.R
 **/
import { LightningElement, wire, track } from "lwc";

//Salesforce functions
import { getObjectInfo, getPicklistValues } from "lightning/uiObjectInfoApi";
import { refreshApex } from "@salesforce/apex";

//Apex class
import getproperties from "@salesforce/apex/GetPropertyRecords.getproperties";
import getproject from "@salesforce/apex/GetPropertyRecords.getproject";
//Salesforce object schema api names
import UnitObject from "@salesforce/schema/Units__c";

export default class Filter extends LightningElement {
  //Variables
  @track FloorNumber;
  @track UnitName;
  @track NumberOfBedrooms;
  @track miniarea;
  @track maxiarea;
  @track maxiprice;
  @track miniprice;
  @track picklistValues1 = [];
  @track picklistValues2 = [];
  @track picklistValues3 = [];
  @track picklistValues4 = [];
  @track picklistValues5 = [];
  @track property;
  @track project;
  @track type;
  @track view;
  @track pricemax;
  @track pricemin;
  @track areamax;
  @track areamin;
  @track floor;
  @track bedroom;
  @track furnished;
  @track name;

  //Wires
  //get unit object details
  @wire(getObjectInfo, { objectApiName: UnitObject })
  objectInfo;

  //get type field values
  @wire(getPicklistValues, {
    recordTypeId: "$objectInfo.data.defaultRecordTypeId",
    fieldApiName: "pfxisvs__Units__c.pfxisvs__Type__c"
  })
  picklistValuesResult1({ data, error }) {
    if (data) {
      this.picklistValues1 = data.values;
    } else if (error) {
      console.error("Error retrieving picklist values:", error);
    }
  }

  //get view field values
  @wire(getPicklistValues, {
    recordTypeId: "$objectInfo.data.defaultRecordTypeId",
    fieldApiName: "pfxisvs__Units__c.pfxisvs__View__c"
  })
  picklistValuesResult2({ data, error }) {
    if (data) {
      this.picklistValues2 = data.values;
    } else if (error) {
      console.error("Error retrieving picklist values:", error);
    }
  }

  //get status field values
  @wire(getPicklistValues, {
    recordTypeId: "$objectInfo.data.defaultRecordTypeId",
    fieldApiName: "pfxisvs__Units__c.pfxisvs__Furnishing_Status__c"
  })
  picklistValuesResult3({ data, error }) {
    if (data) {
      this.picklistValues3 = data.values;
    } else if (error) {
      console.error("Error retrieving picklist values:", error);
    }
  }

  //get properties
  @wire(getproperties)
  picklistValuesResult4({ data, error }) {
    if (data) {
      this.picklistValues4 = data.map((item) => ({
        label: item.Name,
        value: item.Name
      }));
      console.log(this.picklistValues4);
    } else if (error) {
      console.error("Error retrieving picklist values:", error);
    }
  }

  //get project
  @wire(getproject)
  picklistValuesResult5({ data, error }) {
    if (data) {
      this.picklistValues5 = data.map((item) => ({
        label: item.Name,
        value: item.Name
      }));
      console.log(this.picklistValues5);
    } else if (error) {
      console.error("Error retrieving picklist values:", error);
    }
  }

  //Events
  //property variable onchange event
  Projectonchange(event) {
    this.project = event.target.value;
  }

  Propertyonchange(event) {
    this.property = event.target.value;
  }

  //type variable onchange event
  Typeonchange(event) {
    this.type = event.target.value;
  }

  //view variable onchange event
  Viewonchange(event) {
    this.view = event.target.value;
  }

  //pricemax variable onchange event
  Pricemaxonchange(event) {
    this.pricemax = event.target.value;
  }

  //pricemin variable onchange event
  Priceminonchange(event) {
    this.pricemin = event.target.value;
  }

  //areamax variable onchange event
  Areamaxonchange(event) {
    this.areamax = event.target.value;
  }

  //areamin variable onchange event
  Areaminonchange(event) {
    this.areamin = event.target.value;
  }

  //floor variable onchange event
  Floornoonchange(event) {
    this.floor = event.target.value;
  }

  //bedroom variable onchange event
  Bedroomsonchange(event) {
    this.bedroom = event.target.value;
  }

  //furnished variable onchange event
  Furnishstatusonchange(event) {
    this.furnished = event.target.value;
  }

  //name variable onchange event
  Unitnameonchange(event) {
    this.name = event.target.value;
  }

  //custom event to pass value to parent component
  search() {
    this.dispatchEvent(
      new CustomEvent("search", {
        detail: {
          property: this.property,
          type: this.type,
          view: this.view,
          pricemax: this.pricemax,
          pricemin: this.pricemin,
          areamax: this.areamax,
          areamin: this.areamin,
          floor: this.floor,
          bedroom: this.bedroom,
          furnished: this.furnished,
          name: this.name,
          project: this.project
        }
      })
    );
  }

  //clear filter variable values
  clear() {
    this.name = "";
    this.UnitName = "";
    this.bedroom = "";
    this.NumberOfBedrooms = "";
    this.furnished = "";
    this.floor = "";
    this.FloorNumber = "";
    this.areamin = "";
    this.miniarea = "";
    this.areamax = "";
    this.maxiarea = "";
    this.pricemin = "";
    this.miniprice = "";
    this.pricemax = "";
    this.maxiprice = "";
    this.view = "";
    this.type = "";
    this.property = "";
    this.project = "";
    this.search();
  }

  //Salesforce function calls
  //unit type values refresh
  refreshwire1() {
    return refreshApex(this.picklistValues1);
  }

  //unit view value refresh
  refreshwire2() {
    return refreshApex(this.picklistValues2);
  }

  //furniture status value refresh
  refreshwire3() {
    return refreshApex(this.picklistValues3);
  }

  //properties value refresh
  refreshwire4() {
    return refreshApex(this.picklistValues4);
  }
}