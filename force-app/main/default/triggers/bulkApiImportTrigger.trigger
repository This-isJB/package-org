/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Inventory Import operations using a trigger framework.
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : Inventory Import
 * @last modified on   : 10-03-2024
 * @last modified by   : SREERAM.R
**/
trigger bulkApiImportTrigger on Inventory_Import__c(
  before insert,
  before update,
  before delete,
  after insert,
  after update,
  after delete,
  after undelete
) {
  new MetadataTriggerHandler().run();
}