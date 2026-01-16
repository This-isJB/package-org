/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-22-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class PST_TriggerAddParkingUnitsCompleted implements TriggerAction.AfterUpdate {
  public void afterUpdate(
    List<Post_Sale_Transactions__c> newPostSaleTransactions,
    List<Post_Sale_Transactions__c> oldPostSaleTransactions
  ) {
    Map<Id, Post_Sale_Transactions__c> oldPostSaleTransactionsMap = new Map<Id, Post_Sale_Transactions__c>();
    for (Post_Sale_Transactions__c pst : oldPostSaleTransactions) {
      oldPostSaleTransactionsMap.put(pst.Id, pst);
    }
    List<Post_Sale_Transactions__c> parkingUnitPstApproved = new List<Post_Sale_Transactions__c>();
    List<Id> parkingUnitsPstApprovedId = new List<Id>();
    Set<Id> unitSaleIds = new Set<Id>();
    if (!newPostSaleTransactions.isEmpty()) {
      for (Post_Sale_Transactions__c pst : newPostSaleTransactions) {
        Post_Sale_Transactions__c oldPst = (Post_Sale_Transactions__c) oldPostSaleTransactionsMap.get(pst.Id);
        if (
          pst.Status__c == 'Complete' &&
          pst.Type__c == 'Addition of Parking Units'
        ) {
          parkingUnitPstApproved.add(pst);
          parkingUnitsPstApprovedId.add(pst.Id);
          unitSaleIds.add(pst.Unit_Sale__c); 
        }  
      }    
    }  
    if (!parkingUnitPstApproved.isEmpty()) {
      PSTAdditionOfParkingUnitsHelper.additionOfParkingUnits(
          parkingUnitPstApproved,
          parkingUnitsPstApprovedId,
          unitSaleIds,
          new List<Id>() // Empty list as Parking_Payment_Plan_Template__c is not relevant here
      );
    }
  }
}