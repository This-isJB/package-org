/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-20-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class UnitSaleTriggerCreationUnitUpdate implements TriggerAction.AfterInsert{
  public void afterInsert(List<Unit_Sale__c> newUnitSales) {
    List<Units__c> units = new List<Units__c>();
    for (Unit_Sale__c unitSale : newUnitSales) {
      Units__c unit = new Units__c();
      unit.Id = unitSale.Unit__c;
      unit.Unit_Sale__c = unitSale.Id;
      unit.Customer_Individual__c = unitSale.Primary_Contact__c;
      unit.Customer_Corporate__c = unitSale.Corporate_customer__c;
      units.add(unit);
    }
    update units;
  }
}