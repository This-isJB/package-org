/**
 * @module             : Real_Estate_Module
 * @description        :
 * @namespace          :
 * @author             : Nisha Tony & SREERAM.R  
 * @group              :
 * @last modified on   : 27-06-2024
 * @last modified by   : Nisha Tony
 * @last modification  :
 **/
import { LightningElement, wire, track, api } from "lwc";

//Salesforce functions
import { getObjectInfo } from "lightning/uiObjectInfoApi";

//Apex class
import getprojects from "@salesforce/apex/BatchCommunication.getprojects";
import getunits from "@salesforce/apex/BatchCommunication.getunits";
import getcontacts from "@salesforce/apex/BatchCommunication.getcontacts";
import getaccounts from "@salesforce/apex/BatchCommunication.getaccounts";
import getmilestones from "@salesforce/apex/BatchCommunication.getmilestones";

//Salesforce object schema api names
import PAYMENT_PLAN_ITEM from "@salesforce/schema/Payment_Plan_Item__c";

export default class PpiFilter extends LightningElement {
  //Variables
  @track dueFrom;
  @track dueTo;
  @track milestone;
  @track account;
  @track contact;
  @track unit;
  @track project;
  @track picklistValues1 = [];
  @track picklistValues2 = [];
  @track picklistValues3 = [];
  @track picklistValues4 = [];
  @track picklistValues5 = [];
  
  @api isbatchforppi;

  // Add this method to log isbatchforPPI
connectedCallback() {
  console.log('isbatchforPPI in filter component:', this.isbatchforppi);
}

  //Wires
  @wire(getObjectInfo, { objectApiName: PAYMENT_PLAN_ITEM })
  objectInfo;

  @wire(getprojects)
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

  @wire(getunits)
  picklistValuesResult1({ data, error }) {
    if (data) {
      this.picklistValues1 = data.map((item) => ({
        label: item.Name,
        value: item.Name
      }));
      console.log(this.picklistValues1);
    } else if (error) {
      console.error("Error retrieving picklist values:", error);
    }
  }

  @wire(getcontacts)
  picklistValuesResult2({ data, error }) {
    if (data) {
      this.picklistValues2 = data.map((item) => ({
        label: item.Name,
        value: item.Name
      }));
      console.log(this.picklistValues2);
    } else if (error) {
      console.error("Error retrieving picklist values:", error);
    }
  }

  @wire(getaccounts)
  picklistValuesResult3({ data, error }) {
    if (data) {
      this.picklistValues3 = data.map((item) => ({
        label: item.Name,
        value: item.Name
      }));
      console.log(this.picklistValues3);
    } else if (error) {
      console.error("Error retrieving picklist values:", error);
    }
  }

  @wire(getmilestones)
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
  projectOnchange(event) {
    this.project = event.target.value;
    console.log('Inside ppi filter'+this.project);
  }

  unitOnchange(event) {
    this.unit = event.target.value;
  }

  contactOnchange(event) {
    this.contact = event.target.value;
  }

  accountOnchange(event) {
    this.account = event.target.value;
  }

  milestoneOnchange(event) {
    this.milestone = event.target.value;
  }

  Dateonchange(event) {
    this.dueFrom = event.target.value;
  }

  DuetoDateonchange(event) {
    this.dueTo = event.target.value;
  }

  search() {
    this.dispatchEvent(
      new CustomEvent("search", {
        detail: {
          project: this.project,
          unit: this.unit,
          contact: this.contact,
          account: this.account,
          milestone: this.milestone,
          dueFrom: this.dueFrom,
          dueTo: this.dueTo
        }
      })
    );
  }

  clear() {
    this.project = "";
    this.unit = "";
    this.contact = "";
    this.account = "";
    this.milestone = "";
    this.dueFrom = "";
    this.dueTo = "";
    this.search();
  }
}