/**
 * @module             : Real_Estate_Module
 * @description        : LWC component used to create cheques displayed in receipt record page and attach image against the cheques created
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : Cheque Creation
 * @last modified on   : 01-15-2025
 * @last modified by   : SREERAM.R

**/
import { LightningElement, api, wire, track } from "lwc";

//Salesforce functions
import { createRecord } from "lightning/uiRecordApi";
import { updateRecord } from "lightning/uiRecordApi";
import { getObjectInfo, getPicklistValues } from "lightning/uiObjectInfoApi";
import { refreshApex } from "@salesforce/apex";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { NavigationMixin } from "lightning/navigation";

//Apex class
import getReciptAmount from "@salesforce/apex/GetPpisForReciptDistribution.getReciptAmount";
import getbanks from "@salesforce/apex/GetBankRecords.getbanks";
import getCheques from "@salesforce/apex/GetChequesChequeCreation.getRelatedCheques";

//Salesforce object schema api names
import CHEQUE_OBJECT from "@salesforce/schema/Cheque__c";
import RECEIPT_AMOUNT_FIELD from "@salesforce/schema/Receipt__c.Amount__c";
import RECEIPT_ID_FIELD from "@salesforce/schema/Receipt__c.Id";
import CHEQUE_DISTRIBUTED_AMOUNT_FIELD from "@salesforce/schema/Receipt__c.Cheque_Distributed_Amount__c";
import CHEQUE_CREATED_FIELD from "@salesforce/schema/Receipt__c.Cheque_Created__c";

//Table columns
const colums = [
  {
    label: "ID",
    fieldName: "linkName",
    initialWidth: 80,
    type: "url",
    typeAttributes: {
      label: { fieldName: "Name" },
      target: "_self"
    }
  },
  {
    label: "Cheque Number",
    fieldName: "pfxisvs__Cheque_Number__c",
    type: "text",
    initialWidth: 100
  },
  {
    label: "Cheque Date",
    fieldName: "pfxisvs__Cheque_Date__c",
    type: "date-local",
    initialWidth: 120
  },
  { label: "Amount", fieldName: "pfxisvs__Amount__c", type: "text", initialWidth: 100 },
  { label: "Status", fieldName: "pfxisvs__Status__c", type: "text", initialWidth: 100 },
  {
    label: "Document upload",
    type: "fileUpload",
    fieldName: "Id",
    typeAttributes: {
      acceptedFileFormats: ".jpg,.jpeg,.pdf,.png,.csv,.txt",
      fileUploaded: true
    },
    initialWidth: 300
  }
];

export default class ChequeCreationInsideReceiptPage extends NavigationMixin(
  LightningElement
) {
  //Variables
  col = colums;
  @track picklistValues1 = [];
  @track picklistValues2 = [];
  @api recordId;
  columns = 2;
  @track reciptamountfield = RECEIPT_AMOUNT_FIELD;
  @track chequedistributedamount = CHEQUE_DISTRIBUTED_AMOUNT_FIELD;
  @track reciptvalue;
  @track reciptamount;
  @track receiptDistributedamount;
  @track contactId;
  @track accountId;
  @track unitsaleId;
  @track relatedCheque = true;
  @track chqnum;
  @track chqdat;
  @track bnk;
  @track amt;
  @track chequeNumber;
  @track chequeDate;
  @track bank;
  @track amount;
  @track status;
  file;
  fields = [RECEIPT_AMOUNT_FIELD, CHEQUE_DISTRIBUTED_AMOUNT_FIELD];
  @track chequeId;
  @track chequesDatas;
  @track chequesData;
  @track cheques;
  @track banks;
  @track statusData;

  //Wires
  @wire(getReciptAmount, { recordId: "$recordId" })
  wiredDataMethods(result) {
    this.reciptvalue = result;
    if (result.data) {
      this.reciptamount = result.data.pfxisvs__Amount__c;
      this.receiptDistributedamount = result.data.pfxisvs__Cheque_Distributed_Amount__c;
      this.contactId = result.data.pfxisvs__Contact__c;
      this.accountId = result.data.pfxisvs__Account__c;
      this.unitsaleId = result.data.pfxisvs__Unit_Sale__c;
      if (result.data.Cheque__c != null) {
        this.relatedCheque = false;
      }
    } else if (result.error) {
      this.dispatchEvent(
        new ShowToastEvent({
          title: "Error fetching data",
          message: result.error,
          variant: "error"
        })
      );
    }
  }

  @wire(getObjectInfo, { objectApiName: CHEQUE_OBJECT })
  objectInfo;

  @wire(getPicklistValues, {
    recordTypeId: "$objectInfo.data.defaultRecordTypeId",
    fieldApiName: "pfxisvs__Cheque__c.pfxisvs__Status__c"
  })
  picklistValuesResult1({ data, error }) {
    if (data) {
      this.picklistValues1 = [
        // { label: 'No Item Selected', value: 'No Item Selected' },
        ...data.values.slice(0, 2)
      ];
    } else if (error) {
      console.error("Error retrieving picklist values:", error);
    }
  }

  @wire(getbanks)
  picklistValuesResult4(result) {
    this.banks = result;
    if (result.data) {
      this.picklistValues2 = [
        // { label: 'No Item Selected', value: 'No Item Selected' },
        ...result.data.map((item) => ({
          label: item.Name,
          value: item.Id
        }))
      ];
      console.log(this.picklistValues2);
    } else if (result.error) {
      console.error("Error retrieving picklist values:", result.error);
    }
  }

  @wire(getCheques, { recordId: "$recordId" })
  getRelatedCheques(result) {
    this.chequesDatas = result;
    if (result.data) {
      this.chequesData = result.data;
      this.cheques = this.chequesData.map((record) => ({
        ...record,
        linkName: "/" + record.Id
      }));
      if (result.error) {
        this.dispatchEvent(
          new ShowToastEvent({
            title: "Error fetching data",
            message: result.error,
            variant: "error"
          })
        );
      }
    }
  }

  //Events
  //onchange event method to pass cheque number to variable
  setchequeNumber(event) {
    this.chequeNumber = event.target.value;
  }

  formatDateToYYYYMMDD(date) {
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, "0"); // Months are zero-based
    const day = String(date.getDate()).padStart(2, "0");
    return `${year}-${month}-${day}`;
  }

  //onchange event method to pass cheque date to variable
  setchequeDate(event) {
    this.chequeDate = event.target.value;
  }

  //onchange event method to pass selected bank id to variable
  setbank(event) {
    this.selectedBankId = event.detail.value;
  }

  //onchange event method to pass amount to variable
  setamount(event) {
    this.amount = event.target.value;
  }

  //onchange event method to pass status to variable
  setstatus(event) {
    this.status = event.target.value;
  }

  //starts method to create cheque and update receipt
  save() {
    const today = new Date();
    const formattedToday = this.formatDateToYYYYMMDD(today);
    const updatedchequedistributedamount =
      parseFloat(this.amount) + parseFloat(this.receiptDistributedamount);
    const recordInput = {
      fields: {
        [RECEIPT_ID_FIELD.fieldApiName]: this.recordId,
        [CHEQUE_DISTRIBUTED_AMOUNT_FIELD.fieldApiName]:
          updatedchequedistributedamount
      }
    };
    // console.log("Cheque status: ", this.status);
    // console.log("Cheque Date: ", this.chequeDate);
    // console.log("No Formatted Today's Date: ",  today);
    // console.log("Formatted Today's Date: ", formattedToday);

    // Validation for cheque dates to be entered as per cheque status, PDC or CDC
    let isValidDate = false;
    if (this.status === "CDC" && this.chequeDate === formattedToday) {
      isValidDate = true;
    } else if (this.status === "PDC" && this.chequeDate > formattedToday) {
      isValidDate = true;
    }

    
     if (isValidDate) {
      if (this.relatedCheque === true) {
        this.updateReceipt();
      }
      updateRecord(recordInput)
        .then(() => {
          this.dispatchEvent(
            new ShowToastEvent({
              title: "Record Update",
              message: "Receipt Updated",
              variant: "success"
            })
          );
          refreshApex(this.reciptvalue);
          this.createCheque();
          refreshApex(this.reciptvalue);
          refreshApex(this.chequesDatas);
        })
        .catch((error) => {
          this.dispatchEvent(
            new ShowToastEvent({
              title: "Error",
              message: "error occurred" + error.body.message,
              variant: "error"
            })
          );
        });
    } else {
      this.dispatchEvent(
        new ShowToastEvent({
          title: "Invalid Date",
          message: "Please enter a valid date. PDC cheques should have a post date from today and CDC cheques must have today's date.",
          variant: "error"
        })
      );
    }
  }

  //Helper methods
  //method to create cheque
  createCheque() {
    const fields = {
      pfxisvs__Cheque_Number__c: this.chequeNumber,
      pfxisvs__Cheque_Date__c: this.chequeDate,
      pfxisvs__bank_lookup__c: this.selectedBankId,
      pfxisvs__Amount__c: this.amount,
      pfxisvs__Status__c: this.status,
      pfxisvs__Receipt__c: this.recordId,
      pfxisvs__Account__c: this.accountId,
      pfxisvs__Contact__c: this.contactId,
      pfxisvs__Unit_Sale__c: this.unitsaleId
    };
    const recordData = { apiName: "pfxisvs__Cheque__c", fields };
    createRecord(recordData)
      .then((response) => {
        this.chequeNumber = "";
        this.chequeDate = "";
        this.selectedBankId = "";
        this.amount = "";
        this.status = "";
        this.chequeId = response.id;
        this.chqnum = "";
        this.chqdat = "";
        this.amt = "";
        this.selectedBankId = "";
        this.statusData = "";
        refreshApex(this.chequesDatas);
      })
      .catch((error) =>
        this.dispatchEvent(
          new ShowToastEvent({
            title: "Error",
            message: "error occurred" + error.body.message,
            variant: "error"
          })
        )
      );
  }

  //update receipt distributed amount when cheque is created
updateReceipt() {
    // console.log('updateReceipt() called');

    // Check if amount is null and initialize it to 0 if so
    if (this.amount === null) {
        // console.log('this.amount is null, setting it to 0');
        this.amount = 0;
    } else {
        // console.log('this.amount:', this.amount);
    }

    // Calculate the updated cheque distributed amount
    const updatedchequedistributedamount =
        parseFloat(this.amount) + parseFloat(this.reciptamount);

    // console.log('updatedchequedistributedamount:', updatedchequedistributedamount);

    // Prepare the record input for the update
    const recordInput = {
        fields: {
            [RECEIPT_ID_FIELD.fieldApiName]: this.recordId,
            [RECEIPT_AMOUNT_FIELD.fieldApiName]: updatedchequedistributedamount,
            [CHEQUE_CREATED_FIELD.fieldApiName]: true
        }
    };

    console.log('recordInput:', JSON.stringify(recordInput)); // Log the record input object

    // Call updateRecord with the prepared input
    updateRecord(recordInput)
        .then(() => {
            console.log('Record updated successfully'); // Log successful update
            refreshApex(this.reciptvalue);
            console.log('refreshApex called'); // Log refreshApex call
        })
        .catch((error) => {
            console.error('Error in updateRecord:', error); // Log the error object
            this.dispatchEvent(
                new ShowToastEvent({
                    title: "Error",
                    message: "Error occurred: " + (error.body && error.body.message ? error.body.message : 'Unknown error'),
                    variant: "error"
                })
            );
        });
}


  //getter methods
  //getter to set accepted format for document upload
  get acceptedFormats() {
    return [".pdf", ".png"];
  }
}