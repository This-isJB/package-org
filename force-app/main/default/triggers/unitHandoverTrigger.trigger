/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Unit Handover operations using a trigger
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : Unit Handover
 * @last modified on   : 10-03-2024
 * @last modified by   : SREERAM.R
**/
trigger unitHandoverTrigger on Unit_Handover__c(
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