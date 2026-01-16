/**
 * @module             : Real_Estate_Module
 * @description        : LWC component used for pagination
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Search Page
 * @last modified on   : 05-23-2024
 * @last modified by   : SREERAM.R
 **/
import { LightningElement, api } from "lwc";

export default class pagination extends LightningElement {
  //Variables
  totalRecords;
  totalPages;
  recordSize = 10;
  totalnumberofrecords;
  totalvisiblerecords;
  currentPage = 1;
  visibleRecords;

  //Events
  //to display next set of records
  nextHandler() {
    if (this.currentPage < this.totalPages) {
      this.currentPage += 1;
      this.passRecord();
      if (this.currentPage < this.totalPages) {
        this.totalvisiblerecords = this.currentPage * 10;
      } else {
        this.totalvisiblerecords = this.totalnumberofrecords;
      }
    }
  }

  //to display previous set of records
  previousHandler() {
    if (this.currentPage > 1) {
      this.currentPage -= 1;
      this.passRecord();
      this.totalvisiblerecords = this.currentPage * 10;
    }
  }

  //Helper methods
  //pass records to be displayed
  passRecord() {
    const start = (this.currentPage - 1) * this.recordSize;
    const end = this.currentPage * this.recordSize;
    this.visibleRecords = this.totalRecords.slice(start, end);
    this.totalvisiblerecords = this.visibleRecords.length;
    this.dispatchEvent(
      new CustomEvent("sliced", {
        detail: { records: this.visibleRecords }
      })
    );
  }

  //Setters
  //set values to variable by getting data from parent component
  @api set records(data) {
    if (data) {
      this.totalRecords = data;
      this.totalnumberofrecords = data.length;
      this.totalvisiblerecords =
        this.totalnumberofrecords < 10 ? this.totalnumberofrecords : 10;
      this.totalPages = Math.ceil(data.length / this.recordSize);
      this.passRecord();
    }
  }

  //Getters
  //get visible records and pass to the variable
  get records() {
    return this.visibleRecords;
  }
}