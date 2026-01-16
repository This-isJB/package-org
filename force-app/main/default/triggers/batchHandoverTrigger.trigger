/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Batch Unit Handover operations using a trigger framework.
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : Batch Unit Handover
 * @last modified on   : 10-03-2024
 * @last modified by   : SREERAM.R
**/
trigger batchHandoverTrigger on Batch_Unit_Handover__c(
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