/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Inspection operations using a trigger framework.
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : Inspection
 * @last modified on   : 10-03-2024
 * @last modified by   : SREERAM.R
**/
trigger inspectionTrigger on Inspection__c(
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