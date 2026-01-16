/**
 * @module            : Real_Estate_ModuleF
 * @description       : Trigger for Opportunity
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : Opportunity
 * @last modified on  : 10-03-2024
 * @last modified by  : SREERAM.R
 **/
trigger OpportunityTrigger on Opportunity(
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