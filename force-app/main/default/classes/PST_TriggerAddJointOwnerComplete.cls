/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-22-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class PST_TriggerAddJointOwnerComplete implements TriggerAction.AfterUpdate{
  public void afterUpdate(
    List<Post_Sale_Transactions__c> newPostSaleTransactions,
    List<Post_Sale_Transactions__c> oldPostSaleTransactions
  ) {
    Map<Id,Post_Sale_Transactions__c> oldPostSaleTransactionsMap = new Map<Id,Post_Sale_Transactions__c>();
    for(Post_Sale_Transactions__c pst : oldPostSaleTransactions){
        oldPostSaleTransactionsMap.put(pst.Id,pst);
    }
          SObject PST_Variable = new Post_Sale_Transactions__c();
      List<Post_Sale_Transactions__c> jointOwnerPstApproved = new List<Post_Sale_Transactions__c>();
      List<Id> jointOwnerPstApprovedId = new List<Id>();
      Set<Id> unitSaleIds = new Set<Id>();
      for (Post_Sale_Transactions__c pst : newPostSaleTransactions) {
        PST_Variable = oldPostSaleTransactionsMap.get(pst.Id);
        if (
          (pst.Status__c == 'Complete' &&
          PST_Variable.get('Status__c') != 'Complete') &&
          pst.Type__c == 'Addition of Joint Owner'
        ) {
          jointOwnerPstApproved.add(pst);
          jointOwnerPstApprovedId.add(pst.Id);
          unitSaleIds.add(pst.Unit_Sale__c);
        }
      }
      if (jointOwnerPstApproved != null && jointOwnerPstApproved.size() > 0) {
        PSTAdditionOfJointOwnerHelper.additionOfJointOwner(
          jointOwnerPstApproved,
          jointOwnerPstApprovedId,
          unitSaleIds
        );
      }
    }
}