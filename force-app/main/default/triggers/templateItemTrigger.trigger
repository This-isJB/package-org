/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Template Item operations using a trigger
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : Template Item
 * @last modified on   : 10-03-2024
 * @last modified by   : SREERAM.R
**/
trigger templateItemTrigger on Template_Item__c(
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