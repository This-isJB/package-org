/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Post Sale Transaction operations using a trigger framework.
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : Post Sale Transaction
 * @last modified on   : 10-03-2024
 * @last modified by   : SREERAM.R
**/
trigger postSaleTransactionTrigger on Post_Sale_Transactions__c(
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