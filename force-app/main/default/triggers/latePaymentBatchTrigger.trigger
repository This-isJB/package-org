/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Late Payment Fee Batch Generation operations using a trigger framework.
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : Late Payment Fee Batch Generation
 * @last modified on   : 10-03-2024
 * @last modified by   : SREERAM.R
**/
trigger latePaymentBatchTrigger on Late_Payment_Fee_Batch_Generation__c(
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