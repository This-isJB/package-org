/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-21-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class ReceiptTriggerDefaultValue implements TriggerAction.AfterInsert{
  public void afterInsert(List<Receipt__c> newReceipts) {
    List<Id> unitSaleIds = new List<Id>();
    for (Receipt__c receipt : newReceipts) {
      unitSaleIds.add(receipt.Unit_Sale__c);
    }
    List<Unit_Sale__c> unitSales = [
      SELECT
        Id,
        Primary_Contact__r.MobilePhone,
        Primary_Contact__r.Nationality__c,
        Property__r.Name,
        Unit__r.Name
      FROM Unit_Sale__c
      WHERE Id IN :unitSaleIds
    ];
    map<Id, Unit_Sale__c> mapUnitSale = new Map<Id, Unit_Sale__c>();
    for (Unit_Sale__c unitSale : unitSales) {
      if (!mapUnitSale.containsKey(unitSale.Id)) {
        mapUnitSale.put(unitSale.Id, unitSale);
      }
    }
    List<Receipt__c> receiptsUpdate = new List<Receipt__c>();
    for (Receipt__c receipt : newReceipts) {
      Receipt__c receiptUpdate = new Receipt__c();
      Unit_Sale__c unitSale = new Unit_Sale__c();
      unitSale = mapUnitSale.get(receipt.Unit_Sale__c);
        if(unitSale != null){
               receiptUpdate.Id = receipt.Id;
      receiptUpdate.Mobile_Number__c = unitSale.Primary_Contact__r.MobilePhone;
      receiptUpdate.Nationality__c = unitSale.Primary_Contact__r.Nationality__c;
      receiptUpdate.Property__c = unitSale.Property__r.Name;
      receiptUpdate.Unit_Number__c = unitSale.Unit__r.Name;
      receiptsUpdate.add(receiptUpdate);   
        }
    }
    update receiptsUpdate;
  }
}