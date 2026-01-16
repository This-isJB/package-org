/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-21-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class PostSaleTransactionTriggerValidation  implements TriggerAction.BeforeInsert{
  public void beforeInsert(List<Post_Sale_Transactions__c> newPostSaleTransactions) {
      Set<Id> unitSaleIds = new Set<Id>();
      for (Post_Sale_Transactions__c item : newPostSaleTransactions) {
        unitSaleIds.add(item.Unit_Sale__c);
      }
      System.debug(unitSaleIds);
      List<Post_Sale_Transactions__c> psts = [
        SELECT Id, Unit_Sale__c, Status__c
        FROM Post_Sale_Transactions__c
        WHERE Unit_Sale__c IN :unitSaleIds AND Status__c != 'Complete'
      ];
      System.debug(psts);
      Map<Id, List<Post_Sale_Transactions__c>> unitSaleIdToActivePSTs = new Map<Id, List<Post_Sale_Transactions__c>>();
      for (Post_Sale_Transactions__c pst : psts) {
        if (!unitSaleIdToActivePSTs.containsKey(pst.Unit_Sale__c)) {
          unitSaleIdToActivePSTs.put(
            pst.Unit_Sale__c,
            new List<Post_Sale_Transactions__c>()
          );
        }
        unitSaleIdToActivePSTs.get(pst.Unit_Sale__c).add(pst);
      }
      System.debug(unitSaleIdToActivePSTs);
      List<Post_Sale_Transactions__c> pstToBeInserted = new List<Post_Sale_Transactions__c>();
      for (Post_Sale_Transactions__c item : newPostSaleTransactions) {
        System.debug(item);
        System.debug(unitSaleIdToActivePSTs.containsKey(item.Unit_Sale__c));
        if (unitSaleIdToActivePSTs.containsKey(item.Unit_Sale__c)) {
          item.addError(
            'There can only be one active Post sale transaction per Unit sale'
          );
        } else {
          pstToBeInserted.add(item);
        }
      }
      if (pstToBeInserted != null && pstToBeInserted.size() > 0) {
        pstDefaultValueHelper.defaultValuesForPst(pstToBeInserted);
      }
  }
}