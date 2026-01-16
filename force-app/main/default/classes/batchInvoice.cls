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
global class batchInvoice implements Database.Batchable<sObject> {
  global Set<Id> recordIds;
  global batchInvoice(Set<Id> ids) {
    recordIds = ids;
  }

  global Database.QueryLocator start(Database.BatchableContext BC) {
    return Database.getQueryLocator(
      [
        SELECT
          Id,
          Actual_Due_Date__c,
          Contact__c,
          Customer_Account__c,
          Amount__c,
          Milestone__c,
          Project__c,
          Properties__c,
          Tax_Amount__c,
          Total_Amount_Excluding_Tax__c,
          Unit_Sale__c,
          Units__c,
          Batch_Invoices__c
        FROM Payment_Plan_Item__c
        WHERE Batch_Invoices__c IN :recordIds
      ]
    );
  }

  global void execute(
    Database.BatchableContext BC,
    List<Payment_Plan_Item__c> paymentPlanItem
  ) {
    List<Invoice__c> invoicesToCreate = new List<Invoice__c>();
    List<Payment_Plan_Item__c> paymentPlanItemUpdate = new List<Payment_Plan_Item__c>();
    for (Payment_Plan_Item__c ppItem : paymentPlanItem) {
      Invoice__c newInvoice = new Invoice__c();
      newInvoice.Account__c = ppItem.Customer_Account__c;
      newInvoice.Actual_Due_Date__c = ppItem.Actual_Due_Date__c;
      newInvoice.Contact__c = ppItem.Contact__c;
      newInvoice.Invoice_Amount__c = ppItem.Amount__c;
      newInvoice.Invoice_Date__c = system.Today();
      newInvoice.Milestone__c = ppItem.Milestone__c;
      newInvoice.Payment_Plan_Item__c = ppItem.Id;
      newInvoice.Project__c = ppItem.Project__c;
      newInvoice.Properties__c = ppItem.Properties__c;
      newInvoice.Status__c = 'Active';
      newInvoice.Tax_Value__c = ppItem.Tax_Amount__c;
      newInvoice.Total_Amount_Excluding_Tax__c = ppItem.Total_Amount_Excluding_Tax__c;
      newInvoice.Unit_Sale__c = ppItem.Unit_Sale__c;
      newInvoice.Units__c = ppItem.Units__c;
      newInvoice.Batch_Invoice__c = ppItem.Batch_Invoices__c;
      invoicesToCreate.add(newInvoice);
      Payment_Plan_Item__c newPaymentPlanItem = new Payment_Plan_Item__c();
      newPaymentPlanItem.Id = ppItem.Id;
      newPaymentPlanItem.Status__c = 'Invoiced';
      newPaymentPlanItem.Batch_Invoiced_Date__c = system.Today();
      newPaymentPlanItem.Invoice_Date__c = system.Today();
      paymentPlanItemUpdate.add(newPaymentPlanItem);
    }

    insert invoicesToCreate;
    update paymentPlanItemUpdate;
  }

  global void finish(Database.BatchableContext BC) {
    List<Batch_Invoices__c> batchInvoices = new List<Batch_Invoices__c>();
    for (Id batchInvoiceId : recordIds) {
      Batch_Invoices__c batchInvoice = new Batch_Invoices__c();
      batchInvoice.Id = batchInvoiceId;
      batchInvoice.batchProcessCompleteFlag__c = true;
      batchInvoices.add(batchInvoice);
    }
    update batchInvoices;
  }
}