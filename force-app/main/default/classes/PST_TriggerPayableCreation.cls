/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-22-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class PST_TriggerPayableCreation implements TriggerAction.AfterUpdate{
  public void afterUpdate(
    List<Post_Sale_Transactions__c> newPostSaleTransactions,
    List<Post_Sale_Transactions__c> oldPostSaleTransactions
  ) {
    Map<Id,Post_Sale_Transactions__c> oldPostSaleTransactionsMap = new Map<Id,Post_Sale_Transactions__c>();
    for(Post_Sale_Transactions__c pst : oldPostSaleTransactions){
        oldPostSaleTransactionsMap.put(pst.Id,pst);
    }
      SObject PST_Variable = new Post_Sale_Transactions__c();
      Set<Id> unitSaleIdsConfirmed = new Set<Id>();
      for (Post_Sale_Transactions__c pst : newPostSaleTransactions) {
        PST_Variable = oldPostSaleTransactionsMap.get(pst.Id);
        if (
          (pst.Status__c == 'Confirmed' &&
          PST_Variable.get('Status__c') != 'Confirmed') &&
          (pst.Type__c == 'Upgrade' ||
          pst.Type__c == 'Downgrade' ||
          pst.Type__c == 'Cancellation' ||
          (pst.Type__c == 'Transfer' &&
          pst.Transfer_Type__c == 'Primary'))
        ) {
          unitSaleIdsConfirmed.add(pst.Unit_Sale__c);
        }
      }
      if (unitSaleIdsConfirmed != null && unitSaleIdsConfirmed.size() > 0) {
        postSaleTransactionPayableCreationHelper.getReceivedAmount(
          unitSaleIdsConfirmed
        );
      }
    }
}