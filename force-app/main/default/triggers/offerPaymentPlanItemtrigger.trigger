/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Offer Payment Plan Item operations using a trigger framework.
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : Offer Payment Plan Item
 * @last modified on   : 10-03-2024
 * @last modified by   : SREERAM.R
**/
trigger offerPaymentPlanItemtrigger on Offer_Payment_Plan_Item__c(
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