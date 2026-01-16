/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Enquiry operations using a trigger framework.
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : Enquiry
 * @last modified on   : 10-03-2024
 * @last modified by   : SREERAM.R
**/
trigger enquiryTrigger on Enquiry__c(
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