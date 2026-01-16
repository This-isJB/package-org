/**
 * @module             : Real_Estate_Module
 * @description        : LWC component used to display and edit offer payment plan items from offer record page
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Offer Payment Plan Editing
 * @last modified on   : 10-24-2024
 * @last modified by   : SREERAM.R
 **/
import { LightningElement, wire, api, track } from "lwc";

//Salesforce functions
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import { refreshApex } from "@salesforce/apex";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { createRecord } from "lightning/uiRecordApi";
import { deleteRecord } from "lightning/uiRecordApi";
import { updateRecord } from "lightning/uiRecordApi";

//Apex class
import getofferpaymentplanitems from "@salesforce/apex/Offer_payment_plan_Item_edit.getofferpaymentplanitems";
import getTotalOfferAmount from "@salesforce/apex/Offer_payment_plan_Item_edit.getTotalOfferAmount";
import getOfferItems from "@salesforce/apex/Offer_payment_plan_Item_edit.getOfferItems";
import getOfferItemsId from "@salesforce/apex/Offer_payment_plan_Item_edit.getOfferItemsId";
import getPaymentItemMasterTypePaymentPlanItem from "@salesforce/apex/Offer_payment_plan_Item_edit.getPaymentPlanItems";
import getPaymentItemMasterTypeReceivableItem from "@salesforce/apex/Offer_payment_plan_Item_edit.getOfferItem";
import getOfferDetails from "@salesforce/apex/Offer_payment_plan_Item_edit.getOfferDetails";

//Salesforce object schema api names
import AMOUNT_FIELD from "@salesforce/schema/Offer_Payment_Plan_Item__c.Amount__c";
import TENTATIVE_DUE_DATE_FIELD from "@salesforce/schema/Offer_Payment_Plan_Item__c.Tentative_Due_Date__c";
import PERCENTAGE_FIELD from "@salesforce/schema/Offer_Payment_Plan_Item__c.Percentage__c";
import ID_FIELD from "@salesforce/schema/Offer_Payment_Plan_Item__c.Id";
import PAYMENT_ITEM_MASTER_NAME from "@salesforce/schema/Payment_Item_Master__c.Name";

//Table columns
const actions = [{ label: "Delete", name: "delete" }];

const columns = [
  { label: "Offer Item", fieldName: "pfxisvs__offer_item_name__c", type: "text" },
  { label: "Name", fieldName: "pfxisvs__Name__c", type: "text" },
  {
    label: "Percentage",
    fieldName: "pfxisvs__Percentage__c",
    type: "percentage",
    editable: "true"
  },
  {
    label: "Amount Excluding",
    fieldName: "pfxisvs__Amount_Excl_Tax__c",
    type: "currency"
  },
  { label: "Tax Amount", fieldName: "pfxisvs__Tax_Amount__c", type: "currency" },
  { label: "Amount", fieldName: "pfxisvs__Amount__c", type: "currency" },
  {
    label: "Tentative Due Date",
    fieldName: "pfxisvs__Tentative_Due_Date__c",
    editable: "true",
    type: "date-local"
  },
  { type: "action", typeAttributes: { rowActions: actions } }
];

const column = [
  { label: "Name", fieldName: "pfxisvs__Name__c", type: "text" },
  {
    label: "Amount Excluding tax",
    fieldName: "pfxisvs__Amount_Excluding_Tax__c",
    type: "currency"
  },
  { label: "Tax Amount", fieldName: "pfxisvs__Tax_Value__c", type: "currency" },
  { label: "Amount", fieldName: "pfxisvs__Amount__c", type: "currency" },
  {
    label: "Distributed Amount",
    fieldName: "pfxisvs__Distributed_Amount__c",
    type: "currency"
  }
];

const field = [PAYMENT_ITEM_MASTER_NAME];

export default class Offer_payment_items_editing extends LightningElement {
  //Variables
  @api recordId;
  offerPaymentPlanItems = [];
  offeramountarray = [];
  draftValues = [];
  idToAmountMap = {};
  idToAmountexcludingtaxMap = {};
  wiredData;
  offerdata;
  totalOfferAmount;
  wiredResult;
  offerItems = [];
  wiredOfferitems;
  offeritemname;
  receivableitem;
  offeritemamount;
  @track names;
  @track paymentItemName;
  amounts;
  duedate;
  picklistValues = [];
  offeritemid;
  offeritempicklistvalues;
  taxAmountOfferItem;
  totalAmountOfferItem;
  taxAmountOfferPaymentPlanItem;
  totalAmountOfferPaymentPlanItem;
  offerdetail;
  offerTaxCode;
  taxPercentage;
  unitId;
  offerItemDataMap = {};
  col = columns;
  cols = column;
  paymentpalnitemsvalue;
  picklistValues2;
  offeritemsvalue;
  picklistValues3;

  //Wires
  //get selected payment item master record
  @wire(getRecord, { recordId: "$this.names", field })
  paymentItemMasterData;

  //wire to get offer details
  // @wire(getOfferDetails, { recordId: "$recordId" })
  // offerdetails(result) {
  //   this.offerdata = result;
  //   if (result.data) {
  //     this.offerTaxCode = result.data.Tax_Code__c;
  //     this.taxPercentage = parseFloat(
  //       result.data.Tax_Code__r.Tax_Percentage__c
  //     );
  //     this.unitId = result.data.Unit__c;
  //   } else if (result.error) {
  //     console.error("Error fetching data:", result.error);
  //   }
  // }
  @wire(getOfferDetails, { recordId: "$recordId" })
offerdetails(result) {
  this.offerdata = result;
  if (result.data) {
    this.offerTaxCode = result.data.pfxisvs__Tax_Code__c; // Add the namespace prefix
    this.taxPercentage = parseFloat(
      result.data.pfxisvs__Tax_Code__r.pfxisvs__Tax_Percentage__c // Add the namespace prefix to the related object's field
    );
    this.unitId = result.data.pfxisvs__Unit__c; // Add the namespace prefix
  } else if (result.error) {
    console.error("Error fetching data:", result.error);
  }
}

  //wire to get offer payment plan items to be displayed
  @wire(getofferpaymentplanitems, { recordId: "$recordId" })
  wiredDataMethod(result) {
    this.wiredResult = result;
    if (result.data) {
      this.wiredData = result;
      this.offerPaymentPlanItems = result.data;
      this.idToAmountMap = this.createIdToAmountMap(result.data);
      this.idToAmountexcludingtaxMap = this.createIdToAmountexcludingtaxMap(
        result.data
      );
    } else if (result.error) {
      console.error("Error fetching data:", result.error);
    }
  }

  //wire to get offer amount
  @wire(getTotalOfferAmount, { recordId: "$recordId" })
  wiredTotalOfferAmount({ data, error }) {
    if (data) {
      this.totalOfferAmount = data;
    } else if (error) {
      console.error("Error fetching data:", error);
    }
  }

  //get offer items
  @wire(getOfferItems, { recordId: "$recordId" })
  wiredOfferitem(result) {
    this.wiredOfferitems = result;
    if (result.data) {
      this.offerItems = result.data;
    } else if (result.error) {
      console.error("Error fetching data:", result.error);
    }
  }

  //get selected offer item detail
  @wire(getOfferItemsId, { recordId: "$recordId" })
  picklistValuesResult(result) {
    this.offeritempicklistvalues = result;
    if (result.data) {
      this.picklistValues = result.data.map((item) => ({
        label: item.Name__c,
        value: item.Id
      }));
      this.offerItemDataMap = {};
      result.data.forEach((item) => {
        this.offerItemDataMap[item.Id] = {
          amount: item.Amount_Excluding_Tax__c
        };
      });
      this.distributedAmountMap = {};
      result.data.forEach((item) => {
        this.distributedAmountMap[item.Id] = 0;
      });
    } else if (result.error) {
      console.error("Error retrieving picklist values:", result.error);
    }
  }

  //get payment item masters type payment plan item
  @wire(getPaymentItemMasterTypePaymentPlanItem)
  picklistValuesResult2(result) {
    this.paymentpalnitemsvalue = result;
    if (result.data) {
      this.picklistValues2 = result.data.map((item) => ({
        label: item.Name,
        value: item.Id
      }));
      this.offerItemDataMap = {};
      result.data.forEach((item) => {
        this.offerItemDataMap[item.Id] = {
          amount: item.Amount_Excluding_Tax__c
        };
      });
      this.distributedAmountMap = {};
      result.data.forEach((item) => {
        this.distributedAmountMap[item.Id] = 0;
      });
    } else if (result.error) {
      console.error("Error retrieving picklist values:", result.error);
    }
  }

  //get payment item masters type receivable item
  @wire(getPaymentItemMasterTypeReceivableItem)
  picklistValuesResult3(result) {
    this.offeritemsvalue = result;
    if (result.data) {
      this.picklistValues3 = result.data.map((item) => ({
        label: item.Name,
        value: item.Id
      }));
      this.offerItemDataMap = {};
      result.data.forEach((item) => {
        this.offerItemDataMap[item.Id] = {
          amount: item.Amount_Excluding_Tax__c
        };
      });
      this.distributedAmountMap = {};
      result.data.forEach((item) => {
        this.distributedAmountMap[item.Id] = 0;
      });
    } else if (result.error) {
      console.error("Error retrieving picklist values:", result.error);
    }
  }

  //Events
  //selected receivable item id
  name(event) {
    this.offeritemname = event.target.options.find(
      (opt) => opt.value === event.detail.value
    ).label;
    this.receivableitem = event.detail.value;
  }

  //offer item amount excluding tax
  amount(event) {
    this.offeritemamount = event.target.value;
    this.taxAmountOfferItem = (this.taxPercentage / 100) * event.target.value;
    this.totalAmountOfferItem =
      parseFloat(this.offeritemamount) + parseFloat(this.taxAmountOfferItem);
  }

  //create offer item
  save() {
    const fields = {
      Name__c: this.offeritemname,
      Amount_Excluding_Tax__c: this.offeritemamount,
      Offer__c: this.recordId,
      Tax_Code__c: this.offerTaxCode,
      Receivable_Item__c: this.receivableitem,
      Tax_Value__c: this.taxAmountOfferItem,
      Amount__c: this.totalAmountOfferItem
    };
    const recordData = { apiName: "pfxisvs_Offer_Item__c", fields };
    createRecord(recordData)
      .then(() => {
        refreshApex(this.offeritemsvalue);
        refreshApex(this.wiredOfferitems);
        refreshApex(this.wiredOfferitems);
        refreshApex(this.wiredOfferitems);
        refreshApex(this.offeritempicklistvalues);
        this.offeritemamount = "";
        refreshApex(this.offeritemsvalue);
        refreshApex(this.wiredOfferitems);
        refreshApex(this.wiredOfferitems);
        refreshApex(this.wiredOfferitems);
        refreshApex(this.offeritempicklistvalues);
        this.offeritemamount = "";
      })
      .catch((error) => {
        const toastEvent = new ShowToastEvent({
          title: "Error",
          message:
            "Sum of Offer Payment Plan items cannot be greater than Offer item amount" +
            error,
          variant: "error"
        });
        this.dispatchEvent(toastEvent);
      });
  }

  //payment item master id
  namechange(event) {
    this.names = event.target.value;
  }

  //offer payment plan item amount excluding tax
  amountchange(event) {
    this.amounts = event.target.value;
    this.taxAmountOfferPaymentPlanItem =
      (this.taxPercentage / 100) * event.target.value;
    this.totalAmountOfferPaymentPlanItem =
      parseFloat(event.target.value) +
      parseFloat((this.taxPercentage / 100) * event.target.value);
  }

  //offer payment plan item due date
  duedatechange(event) {
    this.duedate = event.target.value;
  }

  //offer item id
  Typeonchange(event) {
    this.offeritemid = event.target.value;
  }

  formatDateToYYYYMMDD(date) {
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, "0"); // Months are zero-based
    const day = String(date.getDate()).padStart(2, "0");
    return `${year}-${month}-${day}`;
  }

  //create offer payment plan item
  saved() {
    let percentage = 0;
    const selectedOfferItemData = this.offerItemDataMap[this.offeritemid];
    const selectedOfferItemAmount = parseFloat(selectedOfferItemData.amount);
    if (
      this.amounts !== undefined &&
      selectedOfferItemAmount !== undefined &&
      selectedOfferItemAmount !== 0
    ) {
      percentage = (this.amounts / selectedOfferItemAmount) * 100;
    }
    const fields = {
      Name__c: this.paymentItemName,
      Amount_Excl_Tax__c: this.amounts,
      Offer__c: this.recordId,
      Tentative_Due_Date__c: this.duedate,
      Offer_Item__c: this.offeritemid,
      Tax_Percentage__c: this.taxPercentage,
      Tax_Amount__c: this.taxAmountOfferPaymentPlanItem,
      Amount__c: this.totalAmountOfferPaymentPlanItem,
      Payment_Item_Master__c: this.names,
      Percentage__c: percentage,
      Unit__c: this.unitId
    };
    let totalDistributedAmountForOfferItem =
      this.distributedAmountMap[this.offeritemid];
    totalDistributedAmountForOfferItem = parseFloat(this.amounts);
    if (totalDistributedAmountForOfferItem > selectedOfferItemAmount) {
      const toastEvent = new ShowToastEvent({
        title: "Error",
        message: "Total distributed amount exceeds the Offer Item amount.",
        variant: "error"
      });
      this.dispatchEvent(toastEvent);
      refreshApex(this.offeritemsvalue);
      return;
    }
    this.distributedAmountMap[this.offeritemid] =
      totalDistributedAmountForOfferItem;
    if (totalDistributedAmountForOfferItem > selectedOfferItemAmount) {
      const toastEvent = new ShowToastEvent({
        title: "Error",
        message: "Total distributed amount exceeds the Offer Item amount.",
        variant: "error"
      });
      this.dispatchEvent(toastEvent);
      return;
    }
    const recordData = { apiName: "pfxisvs_Offer_Payment_Plan_Item__c", fields };
    const today = new Date();
    const formattedToday = this.formatDateToYYYYMMDD(today);
    if (this.duedate >= formattedToday) {
      createRecord(recordData)
        .then(() => {
          refreshApex(this.wiredResult);
          this.amounts = "";
          this.duedate = "";
          refreshApex(this.wiredOfferitems);
          refreshApex(this.wiredResult);
          refreshApex(this.wiredOfferitems);
          refreshApex(this.offeritempicklistvalues);
          refreshApex(this.paymentpalnitemsvalue);
        })
        .catch(() => {
          const toastEvent = new ShowToastEvent({
            title: "Error",
            message: "Offer payment plan item creation failed.",
            variant: "error"
          });
          this.dispatchEvent(toastEvent);
        });
    } else {
      this.dispatchEvent(
        new ShowToastEvent({
          title: "Invalid Date",
          message: "Please enter a valid date.",
          variant: "error"
        })
      );
    }
  }

  //offer payment plan data table update
  saveupdate(event) {
    const idToAmountMapdraft = {};
    const offerPaymentPlanItems = this.offerPaymentPlanItems;
    console.log(JSON.stringify(offerPaymentPlanItems));
    let offerPaymentPlanMap = new Map();
    offerPaymentPlanItems.forEach((item) => {
      let key = item.Offer_Item__c;
      let existingSet = offerPaymentPlanMap.get(key);

      if (!existingSet) {
        existingSet = new Set();
        offerPaymentPlanMap.set(key, existingSet);
      }

      existingSet.add(item);
    });
    event.detail.draftValues.forEach((item) => {
      idToAmountMapdraft[item.Id] = parseFloat(item.Amount__c);
    });
    const mergedIdToAmountMap = {
      ...this.idToAmountMap,
      ...idToAmountMapdraft
    };
    const sumOfAmounts = Math.floor(
      Object.values(mergedIdToAmountMap).reduce(
        (total, amount) => total + amount,
        0
      )
    );
    const totalOfferAmountInt = parseInt(
      this.totalOfferAmount[0].Total_Offer_Amount__c,
      10
    );

    if (totalOfferAmountInt === sumOfAmounts) {
      this.SavingProcess(mergedIdToAmountMap, sumOfAmounts);
    } else if (isNaN(sumOfAmounts)) {
      this.SavingProcess(mergedIdToAmountMap, sumOfAmounts);
    } else {
      const toastEvent = new ShowToastEvent({
        title: "Error updating records",
        message: "Total Offer Amount does not match the sum of amounts.",
        variant: "error"
      });
      this.dispatchEvent(toastEvent);
    }
  }

  //method to handle delete of row element
  handleRowAction(event) {
    const actionName = event.detail.action.name;
    const row = event.detail.row;
    if (actionName === "delete") {
      this.deleteRecord(row.Id);
    }
  }

  //Helper methods
  //create an map of offer payment plan item and amount
  createIdToAmountMap(offerPaymentPlanItems) {
    const idToAmountMap = {};
    offerPaymentPlanItems.forEach((item) => {
      idToAmountMap[item.Id] = item.Amount__c;
    });
    console.log(JSON.stringify(idToAmountMap));
    return idToAmountMap;
  }

  //after update to offer payment plan item update related offer item
  SavingProcess(idToAmountMapdraft, sumOfAmounts) {
    console.log(
      "Inside SavingProcess - Merged Id To Amount Map:",
      JSON.stringify(idToAmountMapdraft)
    );
    console.log("Inside SavingProcess - Sum of Amounts:", sumOfAmounts);

    console.log(JSON.stringify(idToAmountMapdraft));

    const recordInputs = event.detail.draftValues.map((draft) => {
      // Corrected variable name
      const fields = {};
      fields[ID_FIELD.fieldApiName] = draft.Id;
      fields[AMOUNT_FIELD.fieldApiName] = draft.Amount__c;
      fields[TENTATIVE_DUE_DATE_FIELD.fieldApiName] =
        draft.Tentative_Due_Date__c;
      fields[PERCENTAGE_FIELD.fieldApiName] = draft.Percentage__c;

      return { fields };
    });

    Promise.all(recordInputs.map((recordInput) => updateRecord(recordInput)))
      .then(() => {
        this.draftValues = [];
        refreshApex(this.wiredResult);
        refreshApex(this.wiredOfferitems);
        refreshApex(this.offeritemsvalue);
        refreshApex(this.offeritemsvalue);
        refreshApex(this.wiredOfferitems);
        refreshApex(this.wiredOfferitems);
        refreshApex(this.wiredOfferitems);
        refreshApex(this.offeritempicklistvalues);
        this.offeritemamount = "";
      })
      .catch((error) => {
        console.error(error);
        const toastEvent = new ShowToastEvent({
          title: "Error updating records",
          message:
            "Sum of percentage for offer payment plan items under a offer item cannot be greater than 100.",
          variant: "error"
        });
        this.dispatchEvent(toastEvent);
      });
  }

  //offer payment plan item id and amount excluding tax map
  createIdToAmountexcludingtaxMap(offerPaymentPlanItems) {
    const idToAmountMap = {};
    offerPaymentPlanItems.forEach((item) => {
      idToAmountMap[item.Offer_Item__c] = item.Amount_Excl_Tax__c;
    });
    return idToAmountMap;
  }

  //Salesforce function calls
  //refresh method
  refresh() {
    this.refreshcall();
    refreshApex(this.offeritemsvalue);
    refreshApex(this.wiredOfferitems);
    refreshApex(this.wiredOfferitems);
    refreshApex(this.wiredOfferitems);
    refreshApex(this.offeritempicklistvalues);
    this.offeritemamount = "";
  }

  //refresh sub method
  refreshcall() {
    refreshApex(this.wiredOfferitems);
    refreshApex(this.offeritemsvalue);
    refreshApex(this.wiredOfferitems);
    refreshApex(this.wiredOfferitems);
    refreshApex(this.wiredOfferitems);
    refreshApex(this.offeritempicklistvalues);
    this.offeritemamount = "";
  }

  //delete record
  deleteRecord(recordId) {
    deleteRecord(recordId)
      .then(() => {
        this.dispatchEvent(
          new ShowToastEvent({
            title: "Success",
            message: "Record deleted successfully",
            variant: "success"
          })
        );
        refreshApex(this.wiredResult);
        refreshApex(this.wiredOfferitems);
        refreshApex(this.offeritempicklistvalues);
        refreshApex(this.offeritemsvalue);
        refreshApex(this.wiredOfferitems);
        refreshApex(this.wiredOfferitems);
        refreshApex(this.wiredOfferitems);
        refreshApex(this.offeritempicklistvalues);
        this.offeritemamount = "";
      })
      .catch((error) => {
        console.error("Error deleting record:", error);
        this.dispatchEvent(
          new ShowToastEvent({
            title: "Error",
            message: "Error deleting record",
            variant: "error"
          })
        );
      });
  }

  //Getters
  //get payment item master name field value
  get Name() {
    const paymentItemMasterNam = getFieldValue(
      this.paymentItemMaster.data,
      "PAYMENT_ITEM_MASTER_NAME"
    );
    this.paymentItemName = paymentItemMasterNam;
    return paymentItemMasterNam;
  }
}