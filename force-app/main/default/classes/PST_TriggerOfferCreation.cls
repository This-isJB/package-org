/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 08-22-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class PST_TriggerOfferCreation implements TriggerAction.AfterUpdate {
  public void afterUpdate(
    List<Post_Sale_Transactions__c> newPostSaleTransactions,
    List<Post_Sale_Transactions__c> oldPostSaleTransactions
  ) {
    Map<Id, Post_Sale_Transactions__c> oldPostSaleTransactionsMap = new Map<Id, Post_Sale_Transactions__c>();
    for (Post_Sale_Transactions__c pst : oldPostSaleTransactions) {
      oldPostSaleTransactionsMap.put(pst.Id, pst);
    }
    SObject PST_Variable = new Post_Sale_Transactions__c();
    List<Post_Sale_Transactions__c> pstToAdded = new List<Post_Sale_Transactions__c>();
    List<Id> pstToAddedId = new List<Id>();
    Set<Id> pstToAddedUnitSaleIds = new Set<Id>();
    Set<Id> unitToIds = new Set<Id>();
    for (Post_Sale_Transactions__c pst : newPostSaleTransactions) {
      PST_Variable = oldPostSaleTransactionsMap.get(pst.Id);
      if (
        ((pst.To__c != null && PST_Variable.get('To__c') == null) &&
        (pst.Type__c == 'Downgrade' ||
        pst.Type__c == 'Upgrade')) ||
        (pst.Type__c == 'Transfer' &&
        pst.Generate_Offer_For_PST__c == 'Yes' &&
        pst.Transfer_Type__c == 'Primary' &&
        PST_Variable.get('Generate_Offer_For_PST__c') != 'Yes')
      ) {
        pstToAdded.add(pst);
        pstToAddedId.add(pst.Id);
        pstToAddedUnitSaleIds.add(pst.Unit_Sale__c);
        unitToIds.add(pst.To__c);
      }
    }
    if (pstToAdded != null && pstToAdded.size() > 0) {
      PSTOfferCreationHelper.offerCreation(
        pstToAdded,
        pstToAddedId,
        pstToAddedUnitSaleIds,
        unitToIds
      );
    }
  }
}