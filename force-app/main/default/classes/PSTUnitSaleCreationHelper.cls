/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : 
 * @last modified on   : 10-07-2024
 * @last modified by   : SREERAM.R
 * @last modification  : 
**/
public with sharing class PSTUnitSaleCreationHelper {

  public static void UnitSaleCreationSecondaryTransfer(
    List<Post_Sale_Transactions__c> pstSecondaryTransferComplete,
    List<Id> pstSecondaryTransferCompleteId,
    Set<Id> pstSecondaryTransferCompleteUnitSaleIds
  ) {
    system.debug(
      'Inside PSTUnitSaleCreationHelper.UnitSaleCreationSecondaryTransfer'
    );
    List<Unit_Sale__c> UnitSales = [
      SELECT
        Id,
        Payment_Plan_Template__c,
        Sale_Through__c,
        Discount__c,
        Original_Price__c,
        Project__c,
        Property__c,
        Tax_Percent__c,
        Type__c,
        Unit__c
      FROM Unit_Sale__c
      WHERE Id IN :pstSecondaryTransferCompleteUnitSaleIds
    ];
    map<Id, Unit_Sale__c> unitSaleIdMap = new Map<Id, Unit_Sale__c>();
    for (Unit_Sale__c unitSale : UnitSales) {
      unitSaleIdMap.put(unitSale.Id, unitSale);
    }
    List<Unit_Sale__c> newUnitSales = new List<Unit_Sale__c>();
    for (Post_Sale_Transactions__c pst : pstSecondaryTransferComplete) {
      Unit_Sale__c unitSale = new Unit_Sale__c();
      unitSale.Corporate_customer__c = pst.Transfer_To_Account__c;
      unitSale.Discount__c = unitSaleIdMap.get(pst.Unit_Sale__c).Discount__c;
      unitSale.Post_Sale_Transaction__c = pst.Id;
      unitSale.Primary_Contact__c = pst.Transfer_To_Contact__c;
      unitSale.Project__c = unitSaleIdMap.get(pst.Unit_Sale__c).Project__c;
      unitSale.Property__c = unitSaleIdMap.get(pst.Unit_Sale__c).Property__c;
      unitSale.Received__c = 0;
      unitSale.Sale_Through__c = unitSaleIdMap.get(pst.Unit_Sale__c)
        .Sale_Through__c;
      unitSale.Status__c = 'Sold';
      unitSale.Total_deal_value__c = pst.Admin_Fee__c;
      unitSale.Type__c = 'Transfer';
      unitSale.Unit__c = unitSaleIdMap.get(pst.Unit_Sale__c).Unit__c;
      if (pst.Customer_Account__c != null) {
        unitSale.Customer_Type__c = 'Corporate';
      } else {
        unitSale.Customer_Type__c = 'Individual';
      }
      newUnitSales.add(unitSale);
    }
    List<Unit_Sale__c> oldUnitSales = new List<Unit_Sale__c>();
    for (Id unitSaleId : pstSecondaryTransferCompleteUnitSaleIds) {
      Unit_Sale__c unitSale = new Unit_Sale__c();
      unitSale.Id = unitSaleId;
      unitSale.Status__c = 'Inactive';
      oldUnitSales.add(unitSale);
    }
    SavePoint sp = Database.setSavePoint();
    try {
      insert newUnitSales;
      update oldUnitSales;
      createPaymentItems(newUnitSales);
    } catch (Exception e) {
      Database.rollback(sp);
      system.debug('Exception : ' + e.getMessage());
    }
  }

  private static void createPaymentItems(List<Unit_Sale__c> newUnitSales) {
    List<Receivable_Item__c> ReceivableItems = new List<Receivable_Item__c>();
    for (Unit_Sale__c unitSale : newUnitSales) {
      Receivable_Item__c receivableItem = new Receivable_Item__c();
      receivableItem.Account__c = unitSale.Corporate_customer__c;
      receivableItem.Amount__c = unitSale.Total_deal_value__c;
      receivableItem.Contact__c = unitSale.Primary_Contact__c;
      receivableItem.Item__c = 'a0O8d000006JZUvEAO';
      receivableItem.Name__c = 'Transfer Admin Fee';
      receivableItem.Received_Amount__c = 0;
      receivableItem.Status__c = 'Active';
      receivableItem.Unit_Sale__c = unitSale.Id;
      receivableItem.Units__c = unitSale.Unit__c;
      ReceivableItems.add(receivableItem);
    }
    insert ReceivableItems;
    List<Payment_Plan_Item__c> PaymentPlanItems = new List<Payment_Plan_Item__c>();
    for (Receivable_Item__c receivableItem : ReceivableItems) {
      Payment_Plan_Item__c PaymentPlanItem = new Payment_Plan_Item__c();
      PaymentPlanItem.Actual_Due_Date__c = System.Today();
      PaymentPlanItem.Amount__c = receivableItem.Amount__c;
      PaymentPlanItem.Amount_before_discount__c = receivableItem.Amount__c;
      PaymentPlanItem.Contact__c = receivableItem.Contact__c;
      PaymentPlanItem.Customer_Account__c = receivableItem.Account__c;
      PaymentPlanItem.Installment_Percentage__c = 100;
      PaymentPlanItem.Name__c = 'a0O8d000006JZUcEAO';
      PaymentPlanItem.Payment_Plan_Item_Name__c = 'Transfer Admin Fee';
      // PaymentPlanItem.Post_Sale_Transaction__c =
      PaymentPlanItem.Receivable_Item__c = receivableItem.Id;
      PaymentPlanItem.Status__c = 'Not Invoiced';
      PaymentPlanItem.Unit_Sale__c = receivableItem.Unit_Sale__c;
      PaymentPlanItems.add(PaymentPlanItem);
    }
    insert PaymentPlanItems;
  }
}