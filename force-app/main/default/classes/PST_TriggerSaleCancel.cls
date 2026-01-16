/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 08-22-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class PST_TriggerSaleCancel implements TriggerAction.AfterUpdate {
  public void afterUpdate(
    List<Post_Sale_Transactions__c> newPostSaleTransactions,
    List<Post_Sale_Transactions__c> oldPostSaleTransactions
  ) {
    Map<Id, Post_Sale_Transactions__c> oldPostSaleTransactionsMap = new Map<Id, Post_Sale_Transactions__c>();
    for (Post_Sale_Transactions__c pst : oldPostSaleTransactions) {
      oldPostSaleTransactionsMap.put(pst.Id, pst);
    }
    SObject PST_Variable = new Post_Sale_Transactions__c();
    List<Post_Sale_Transactions__c> pstComplete = new List<Post_Sale_Transactions__c>();
    List<Id> pstCompleteId = new List<Id>();
    Set<Id> pstCompleteUnitSaleIds = new Set<Id>();
    Set<Id> unitFromIds = new Set<Id>();
    for (Post_Sale_Transactions__c pst : newPostSaleTransactions) {
      PST_Variable = oldPostSaleTransactionsMap.get(pst.Id);
      if (
        (pst.Status__c == 'Complete' &&
        PST_Variable.get('Status__c') != 'Complete') &&
        (pst.Type__c == 'Downgrade' ||
        pst.Type__c == 'Cancellation' ||
        pst.Type__c == 'Upgrade' ||
        (pst.Type__c == 'Transfer' &&
        pst.Transfer_Type__c == 'Primary'))
      ) {
        pstComplete.add(pst);
        pstCompleteId.add(pst.Id);
        pstCompleteUnitSaleIds.add(pst.Unit_Sale__c);
        if (pst.Type__c != 'Transfer') {
          unitFromIds.add(pst.From__c);
        }
      }
    }
    if (pstComplete != null && pstComplete.size() > 0) {
      PSTSaleCancelHelper.saleCancel(
        pstComplete,
        pstCompleteId,
        pstCompleteUnitSaleIds,
        unitFromIds
      );
    }
  }
}