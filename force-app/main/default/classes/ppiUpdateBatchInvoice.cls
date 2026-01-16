/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : 
 * @last modified on   : 06-14-2024
 * @last modified by   : SREERAM.R
 * @last modification  : 
**/
global class ppiUpdateBatchInvoice implements Database.Batchable<sObject> {
  global Set<Id> recordIds;
  global ppiUpdateBatchInvoice(Set<Id> ids) {
    recordIds = ids;
  }

  global Database.QueryLocator start(Database.BatchableContext BC) {
    return Database.getQueryLocator(
      [
        SELECT Id, Payment_Plan_Item__c
        FROM Invoice__c
        WHERE Batch_Invoice__c IN :recordIds
      ]
    );
  }

  global void execute(Database.BatchableContext BC, List<Invoice__c> invoices) {
    List<Payment_Plan_Item__c> paymentPlanItemsForUpdate = new List<Payment_Plan_Item__c>();
    for (Invoice__c newInvoice : invoices) {
      Payment_Plan_Item__c paymentPlanItem = new Payment_Plan_Item__c();
      paymentPlanItem.Id = newInvoice.Payment_Plan_Item__c;
      paymentPlanItem.Invoice__c = newInvoice.Id;
      paymentPlanItemsForUpdate.add(paymentPlanItem);
    }
    update paymentPlanItemsForUpdate;
  }

  global void finish(Database.BatchableContext BC) {
  }
}