/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 08-28-2024
 * @last modified by  : Nisha Tony
 **/
public with sharing class PayableTriggerDefaultValues implements TriggerAction.BeforeInsert {
  public void beforeInsert(List<Payables__c> newPayables) {
    list<Id> unitSaleId = new List<Id>();
    for (Payables__c payable : newPayables) {
      if (payable.Tax_Code__c == null) {
        unitSaleId.add(payable.Sale__c);
      }
    }
    list<Unit_Sale__c> unitSales = [
      SELECT ID, Corporate_customer__c, Primary_Contact__c, Offer__r.Tax_Code__c
      FROM Unit_Sale__c
      WHERE ID IN :unitSaleId
      WITH USER_MODE
    ];

    Map<Id, Unit_Sale__c> mapUnitSale = new Map<Id, Unit_Sale__c>();
    for (Unit_Sale__c unitSale : unitSales) {
      mapUnitSale.put(unitSale.Id, unitSale);
    }
    Unit_Sale__c unitSale = new Unit_Sale__c();
    for (Payables__c payable : newPayables) {
      unitSale = mapUnitSale.get(payable.Sale__c);
      payable.Customer_Account__c = unitSale.Corporate_customer__c;
      payable.Customer_Contact__c = unitSale.Primary_Contact__c;
      payable.Tax_Code__c = unitSale.Offer__r.Tax_Code__c;
    }
  }
}