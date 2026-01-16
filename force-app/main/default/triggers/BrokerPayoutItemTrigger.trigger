/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Broker Payout Item operations using a trigger framework.
 * @namespace          : 
 * @author             : Nisha Tony
 * @group              : Broker Payout Item
 * @last modified on   : 10-03-2024
 * @last modified by   : SREERAM.R
**/
trigger BrokerPayoutItemTrigger on Broker_Payout_Item__c(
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