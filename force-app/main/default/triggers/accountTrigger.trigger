/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Account operations using a trigger framework.
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : Account Trigger
 * @last modified on   : 10-03-2024
 * @last modified by   : SREERAM.R
**/
trigger accountTrigger on Account(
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