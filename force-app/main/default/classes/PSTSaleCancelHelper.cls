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
public with sharing class PSTSaleCancelHelper {
  public PSTSaleCancelHelper() {
    system.debug('Inside PSTSaleCancelHelper constructor');
  }

  public static void saleCancel(
    List<Post_Sale_Transactions__c> pstComplete,
    List<Id> pstCompleteId,
    Set<Id> pstCompleteUnitSaleIds,
    Set<Id> unitFromIds
  ) {
    system.debug('Inside PSTSaleCancelHelper.saleCancel');
    List<Unit_Sale__c> unitSalesForUpdate = new List<Unit_Sale__c>();
    for (id unitSaleId : pstCompleteUnitSaleIds) {
      Unit_Sale__c unitSale = new Unit_Sale__c();
      unitSale.Id = unitSaleId;
      unitSale.Status__c = 'Cancelled';
      unitSalesForUpdate.add(unitSale);
    }
    List<Payment_Plan_Item__c> paymentPlanItems = [
      SELECT Id, Unit_Sale__c
      FROM Payment_Plan_Item__c
      WHERE Unit_Sale__c IN :pstCompleteUnitSaleIds
    ];
    List<Payment_Plan_Item__c> paymentPlanItemsForUpdate = new List<Payment_Plan_Item__c>();
    for (Payment_Plan_Item__c paymentPlanItem : paymentPlanItems) {
      Payment_Plan_Item__c newPaymentPlanItem = new Payment_Plan_Item__c();
      newPaymentPlanItem.Id = paymentPlanItem.Id;
      newPaymentPlanItem.Status__c = 'Cancelled';
      newPaymentPlanItem.Sale_Cancel__c = true;
      paymentPlanItemsForUpdate.add(newPaymentPlanItem);
    }
    List<Units__c> unitsFromUpdate = new List<Units__c>();
    for (id unitFromId : unitFromIds) {
      Units__c unit = new Units__c();
      unit.Id = unitFromId;
      unit.Status__c = 'Available';
      unitsFromUpdate.add(unit);
    }
    SavePoint sp = Database.setSavePoint();
    try {
      update unitSalesForUpdate;
      update paymentPlanItemsForUpdate;
      update unitsFromUpdate;
    } catch (Exception e) {
      system.debug('Exception : ' + e.getMessage());
      Database.rollback(sp);
      throw e;
    }
    List<Post_Sale_Transactions__c> relatedRecordsForUpdate = new List<Post_Sale_Transactions__c>();
    for (Post_Sale_Transactions__c pst : pstComplete) {
      if (pst.Type__c == 'Downgrade' || pst.Type__c == 'Upgrade') {
        relatedRecordsForUpdate.add(pst);
      }
    }
    if (relatedRecordsForUpdate != null && relatedRecordsForUpdate.size() > 0) {
      PSTSalesCancelRelatedRecordUpdate.SalesCancelRelatedRecordUpdate(
        relatedRecordsForUpdate
      );
    }
  }
}