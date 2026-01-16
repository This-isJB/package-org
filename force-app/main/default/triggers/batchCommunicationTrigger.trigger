/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Batch Communication operations using a trigger framework.
 * @namespace          : 
 * @author             : Nisha Tony
 * @group              : Batch Communication Trigger
 * @last modified on   : 10-03-2024
 * @last modified by   : SREERAM.R
**/
trigger batchCommunicationTrigger on Batch_Communication__c(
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