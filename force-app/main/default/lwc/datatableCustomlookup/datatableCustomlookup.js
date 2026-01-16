/**
 * @module             : Real_Estate_Module
 * @description        : An extension of lightning datatable with new custom datatypes defined lookup
 * @namespace          :
 * @author             : Nisha Tony
 * @group              : Custom Lookup Component for Datatable
 * @last modified on   : 05-30-2024
 * @last modified by   : Nisha Tony
 **/
import LightningDatatable from "lightning/datatable";
//import HTML file to LWC
import DatatableLookupTemplate from "./templateLookup.html";

export default class DatatableCustomlookup extends LightningDatatable {
  static customTypes = {
    lookup: {
      template: DatatableLookupTemplate,
      standardCellLayout: true,
      typeAttributes: [
        "label",
        "value",
        "placeholder",
        "fieldName",
        "object",
        "context",
        "variant",
        "name",
        "fields",
        "target"
      ]
    }
  };
}