/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 08-30-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class BatchInvoiceTriggerStartInvoicing implements TriggerAction.AfterUpdate {
  /**
   * @description
   * @param newBatchInvoices 
   * @param oldBatchInvoices 
   */
  public void afterUpdate(
    List<Batch_Invoices__c> newBatchInvoices,
    List<Batch_Invoices__c> oldBatchInvoices
  ) {
    Map<ID, Batch_Invoices__c> oldBatchInvoicesMap = new Map<ID, Batch_Invoices__c>();
    for (Batch_Invoices__c batchInvoice : oldBatchInvoices) {
      oldBatchInvoicesMap.put(batchInvoice.Id, batchInvoice);
    }
    SObject oldBatchInvoiceVar = new Batch_Invoices__c();
    Set<Id> batchInvoices = new Set<Id>();
    Set<Id> batchInvoicesUpdate = new Set<Id>();
    for (Batch_Invoices__c batchInvoice : newBatchInvoices) {
      oldBatchInvoiceVar = oldBatchInvoicesMap.get(batchInvoice.Id);
      if (
        batchInvoice.Generate_Invoices_Flag__c == true &&
        oldBatchInvoiceVar.get('Generate_Invoices_Flag__c') != true
      ) {
        batchInvoices.add(batchInvoice.Id);
      }
      if (
        batchInvoice.batchProcessCompleteFlag__c == true &&
        oldBatchInvoiceVar.get('batchProcessCompleteFlag__c') != true
      ) {
        batchInvoicesUpdate.add(batchInvoice.Id);
      }
    }
    if (batchInvoices != null && batchInvoices.size() > 0) {
      Database.executeBatch(new batchInvoice(batchInvoices));
    }
    if (batchInvoicesUpdate != null && batchInvoicesUpdate.size() > 0) {
      Database.executeBatch(new ppiUpdateBatchInvoice(batchInvoicesUpdate));
    }
  }
}