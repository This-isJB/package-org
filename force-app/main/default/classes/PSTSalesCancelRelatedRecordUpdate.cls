/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : 
 * @last modified on   : 05-18-2024
 * @last modified by   : SREERAM.R
 * @last modification  : 
**/
public with sharing class PSTSalesCancelRelatedRecordUpdate {
  public PSTSalesCancelRelatedRecordUpdate() {
    system.debug('Inside PSTSalesCancelRelatedRecordUpdate constructor');
  }

  public static void SalesCancelRelatedRecordUpdate(
    List<Post_Sale_Transactions__c> relatedRecordsForUpdate
  ) {
    system.debug(
      'Inside PSTSalesCancelRelatedRecordUpdate.SalesCancelRelatedRecordUpdate'
    );
    list<Id> newUnitSaleIds = new List<Id>();
    list<Units__c> Units = new List<Units__c>();
    for (Post_Sale_Transactions__c pst : relatedRecordsForUpdate) {
      newUnitSaleIds.add(pst.Id);
      if (pst.To__c != null) {
        Units__c unit = new Units__c();
        unit.Id = pst.To__c;
        unit.Status__c = 'Sold';
        Units.add(unit);
      }
    }
    list<Unit_Sale__c> newUnitSales = [
      SELECT Id, Post_Sale_Transaction__c
      FROM Unit_Sale__c
      WHERE Post_Sale_Transaction__c IN :newUnitSaleIds
    ];
    list<Unit_Sale__c> newUnitSalesForUpdate = new List<Unit_Sale__c>();
    for (Unit_Sale__c unitSale : newUnitSales) {
      Unit_Sale__c newUnitSale = new Unit_Sale__c();
      newUnitSale.Id = unitSale.Id;
      newUnitSale.Status__c = 'Sold';
      newUnitSalesForUpdate.add(newUnitSale);
    }
    SavePoint sp = Database.setSavePoint();
    try {
      update newUnitSalesForUpdate;
      update Units;
    } catch (Exception e) {
      system.debug('Exception : ' + e.getMessage());
      Database.rollback(sp);
      throw e;
    }
  }
}