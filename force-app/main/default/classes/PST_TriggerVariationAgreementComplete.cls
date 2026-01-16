/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 08-22-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class PST_TriggerVariationAgreementComplete implements TriggerAction.AfterUpdate {
  public void afterUpdate(
    List<Post_Sale_Transactions__c> newPostSaleTransactions,
    List<Post_Sale_Transactions__c> oldPostSaleTransactions
  ) {
    Map<Id, Post_Sale_Transactions__c> oldPostSaleTransactionsMap = new Map<Id, Post_Sale_Transactions__c>();
    for (Post_Sale_Transactions__c pst : oldPostSaleTransactions) {
      oldPostSaleTransactionsMap.put(pst.Id, pst);
    }
    SObject PST_Variable = new Post_Sale_Transactions__c();
    List<Post_Sale_Transactions__c> variationAgreementComplete = new List<Post_Sale_Transactions__c>();
    Set<Id> receivableItemsId = new Set<Id>();
    for (Post_Sale_Transactions__c pst : newPostSaleTransactions) {
      PST_Variable = oldPostSaleTransactionsMap.get(pst.Id);
      if (
        pst.Variation_Agreement_Complete_Flag__c == true &&
        PST_Variable.get('Variation_Agreement_Complete_Flag__c') != true
      ) {
        variationAgreementComplete.add(pst);
        receivableItemsId.add(pst.Receivable_Item__c);
        system.debug('variationAgreementCompletePPIS');
      }
    }
    if (
      variationAgreementComplete != null &&
      variationAgreementComplete.size() > 0
    ) {
      system.debug('variationAgreementComplete');
      pstVariationAgreementHelper.variationOfAgreementCompelte(
        receivableItemsId
      );
    }
  }
}