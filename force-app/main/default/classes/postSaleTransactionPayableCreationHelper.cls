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
public with sharing class postSaleTransactionPayableCreationHelper {
  public postSaleTransactionPayableCreationHelper() {
    system.debug('Inside postSaleTransactionPayableCreationHelper constructor');
  }

  public static void getReceivedAmount(Set<Id> unitSaleIdsConfirmed) {
    system.debug(
      'Inside postSaleTransactionPayableCreationHelper.getReceivedAmount'
    );
    try {
      List<AggregateResult> ppis = [
        SELECT Unit_Sale__c, SUM(Received_Amount__c) totalReceivedAmount
        FROM Payment_Plan_Item__c
        WHERE
          Unit_Sale__c IN :unitSaleIdsConfirmed
          AND Status__c != 'Not Invoiced'
          AND Status__c != 'Invoiced'
          AND Main_item__c = TRUE
        GROUP BY Unit_Sale__c
      ];
      List<Payables__c> payables = new List<Payables__c>();
      map<Id, Decimal> unitSaleReceivedAmountMap = new Map<Id, Decimal>();
      for (AggregateResult ppi : ppis) {
        Payables__c payable = new Payables__c();
        payable.Amount__c = (Decimal) ppi.get('totalReceivedAmount');
        payable.Available_for_payable_adjustement__c = 'Yes';
        payable.Payable_Created_Reason__c = 'Refund';
        payable.Sale__c = (Id) ppi.get('Unit_Sale__c');
        payable.Status__c = 'Active';
        payable.Sub_Type__c = 'Sale Cancel';
        payable.Type__c = 'Credit Memo';
        payable.pst__c = true;
        if (payable.Amount__c != 0) {
          payables.add(payable);
        }
        unitSaleReceivedAmountMap.put(
          (Id) ppi.get('Unit_Sale__c'),
          (Decimal) ppi.get('totalReceivedAmount')
        );
      }
      getInvoicedAmount(
        unitSaleIdsConfirmed,
        unitSaleReceivedAmountMap,
        payables
      );
    } catch (Exception e) {
      system.debug('Exception : ' + e.getMessage());
    }
  }

  private static void getInvoicedAmount(
    Set<Id> unitSaleIdsConfirmed,
    map<Id, Decimal> unitSaleReceivedAmountMap,
    List<Payables__c> payables
  ) {
    List<AggregateResult> invoices = [
      SELECT Unit_Sale__c, SUM(Invoice_Amount__c) totalInvoicedAmount
      FROM Invoice__c
      WHERE
        Unit_Sale__c IN :unitSaleIdsConfirmed
        AND Status__c != 'Inactive'
        AND Status__c != 'Disabled'
        AND Payment_Plan_Item__r.Main_item__c = TRUE
      GROUP BY Unit_Sale__c
    ];
    List<Payables__c> extraInvoicedAmountpayables = new List<Payables__c>();
    for (AggregateResult invoice : invoices) {
      Payables__c payable = new Payables__c();
      if (
        unitSaleReceivedAmountMap.get((Id) invoice.get('Unit_Sale__c')) != null
      ) {
        payable.Amount__c = ((Decimal) invoice.get('totalInvoicedAmount') -
        unitSaleReceivedAmountMap.get((Id) invoice.get('Unit_Sale__c')));
      } else {
        payable.Amount__c = ((Decimal) invoice.get('totalInvoicedAmount'));
      }
      payable.Waiver_Mode__c = 'Full';
      payable.Payable_Created_Reason__c = 'balance invoiced amount';
      payable.Sale__c = (Id) invoice.get('Unit_Sale__c');
      payable.Status__c = 'Active';
      payable.Sub_Type__c = 'Sale Cancel';
      payable.Type__c = 'Credit Memo';
      payable.pst__c = true;
      if (payable.Amount__c != 0) {
        extraInvoicedAmountpayables.add(payable);
      }
    }
    SavePoint sp = Database.setSavePoint();
    try {
      insert payables;
      insert extraInvoicedAmountpayables;
    } catch (Exception e) {
      Database.rollback(sp);
      system.debug('Exception : ' + e.getMessage());
    }
  }
}