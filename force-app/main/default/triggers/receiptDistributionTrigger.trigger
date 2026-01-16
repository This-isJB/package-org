/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Receipt Distribution operations using a trigger framework.
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : Receipt Distribution
 * @last modified on   : 10-03-2024
 * @last modified by   : SREERAM.R
**/
trigger receiptDistributionTrigger on receipt_distributions__c(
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