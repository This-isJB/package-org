/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Batch Invoice operations using a trigger framework.
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : Batch Invoice
 * @last modified on   : 10-06-2024
 * @last modified by   : SREERAM.R 
**/
trigger batchInvoiceTrigger on Batch_Invoices__c(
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