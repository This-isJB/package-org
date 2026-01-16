/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Inspection Detail operations using a trigger framework.
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : Inspection Detail
 * @last modified on   : 10-03-2024
 * @last modified by   : SREERAM.R
**/
trigger inspectionDetailTrigger on Inspection_Detail__c(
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