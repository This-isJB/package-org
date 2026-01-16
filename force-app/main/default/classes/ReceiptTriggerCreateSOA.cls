/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 08-21-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class ReceiptTriggerCreateSOA implements TriggerAction.AfterUpdate {
  public void afterUpdate(
    List<Receipt__c> newReceipts,
    List<Receipt__c> oldReceipts
  ) {
    Map<Id, Receipt__c> oldReceiptsMap = new Map<Id, Receipt__c>();
    for (Receipt__c receipt : oldReceipts) {
      oldReceiptsMap.put(receipt.Id, receipt);
    }
    SObject OldReceipt = new Receipt__c();
    List<Receipt__c> receiptsConfirmed = new List<Receipt__c>();
    List<Id> payableIds = new List<Id>();
    for (Receipt__c receipt : newReceipts) {
      OldReceipt = oldReceiptsMap.get(receipt.Id);
      if (
        receipt.SOA_flag__c == true &&
        OldReceipt.get('SOA_flag__c') != true
      ) {
        receiptsConfirmed.add(receipt);
      }
    }
    List<Statement_of_account__c> Statementofaccounts = new List<Statement_of_account__c>();
    List<Payables__c> payables = new List<Payables__c>();
    for (Receipt__c receipt : receiptsConfirmed) {
      Statement_of_account__c newSOA = new Statement_of_account__c();
      newSOA.Account__c = receipt.Account__c;
      newSOA.Amount__c = receipt.Amount__c;
      newSOA.Customer_Contact__c = receipt.Contact__c;
      newSOA.Mode__c = 'Credit';
      newSOA.Receipt__c = receipt.Id;
      newSOA.Receivable_Item__c = receipt.Receivable_Item__c;
      newSOA.Transaction_Date__c = system.Today();
      newSOA.Type__c = 'Receipt';
      newSOA.Unit__c = receipt.Units__c;
      newSOA.Unit_sale__c = receipt.Unit_Sale__c;
      Statementofaccounts.add(newSOA);
      if (receipt.Payables__c != null) {
        Payables__c payable = new Payables__c();
        payable.Id = receipt.Payables__c;
        payable.Paid__c = receipt.Distributed_Amount__c;
        payables.add(payable);
      }
    }
    insert Statementofaccounts;
    if (payables != null && payables.size() > 0) {
      update payables;
    }
  }
}