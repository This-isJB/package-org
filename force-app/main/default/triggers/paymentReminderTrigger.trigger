/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Payment Reminder operations using a trigger framework.
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : Payment Reminder
 * @last modified on   : 10-03-2024
 * @last modified by   : SREERAM.R
**/
trigger paymentReminderTrigger on Payment_Reminder__c(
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