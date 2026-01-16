/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-20-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class UnitTriggerDefaultValueSetting implements TriggerAction.BeforeInsert {
  public void beforeInsert(List<Units__c> newUnits) {
    system.debug('Inside unitTriggerHelper.defaultvalues');
    for (Units__c unit : newUnits) {
      unit.Current_Selling_Price__c = unit.Unit_Price__c;
    }
  }
}