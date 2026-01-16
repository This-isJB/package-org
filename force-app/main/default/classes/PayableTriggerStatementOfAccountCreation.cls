/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 08-22-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class PayableTriggerStatementOfAccountCreation implements TriggerAction.AfterUpdate {
  public void afterUpdate(
    List<Payables__c> newPayables,
    List<Payables__c> oldPayables
  ) {
    Map<Id, Payables__c> oldPayablesMap = new Map<Id, Payables__c>(oldPayables);
    for (Payables__c payable : oldPayables) {
      oldPayablesMap.put(payable.Id, payable);
    }
    list<Payables__c> receivedPayables = new List<Payables__c>();
    for (Payables__c Payable : newPayables) {
      SObject oldPayable = new Payables__c();
        oldPayable = oldPayablesMap.get(Payable.Id);
      if (
        Payable.Payment_Completed__c == true &&
        Payable.Payment_Completed__c != oldPayable.get('Payment_Completed__c')
      ) {
        receivedPayables.add(Payable);
      }
      list<Statement_of_account__c> statementOfAccounts = new List<Statement_of_account__c>();
      list<Payables__c> PayablesForUpdate = new List<Payables__c>();
      for (Payables__c receivedPayable : receivedPayables) {
        Payables__c PayableForUpdate = new Payables__c();
        PayableForUpdate.Id = receivedPayable.Id;
        PayableForUpdate.Status__c = 'Received';
        PayablesForUpdate.add(PayableForUpdate);
        Statement_of_account__c statementOfAccount = new Statement_of_account__c();
        statementOfAccount.Account__c = receivedPayable.Customer_Account__c;
        statementOfAccount.Customer_Contact__c = receivedPayable.Customer_Contact__c;
        statementOfAccount.Amount__c = receivedPayable.Amount__c;
        statementOfAccount.Mode__c = 'Debit';
        statementOfAccount.Type__c = 'Payable';
        statementOfAccount.Payables__c = receivedPayable.ID;
        statementOfAccount.Unit_sale__c = receivedPayable.Sale__c;
        statementOfAccounts.add(statementOfAccount);
      }
      update PayablesForUpdate;
      insert statementOfAccounts;
    }
  }
}