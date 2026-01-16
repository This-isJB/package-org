/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-22-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class PST_TriggerAddParkingUnitsApproved implements TriggerAction.AfterUpdate {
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
    List<Id> parkingPaymentPlanSelected = new List<Id>();
    if (!newPostSaleTransactions.isEmpty()) {
      for (Post_Sale_Transactions__c pst : newPostSaleTransactions) {
        Post_Sale_Transactions__c oldPst = (Post_Sale_Transactions__c) oldPostSaleTransactionsMap.get(pst.Id);
        if (
          pst.Type__c == 'Addition of Parking Units' &&
          pst.Generate_PST_parking_flag__c == true &&
          (oldPst.get('Generate_PST_parking_flag__c') != true)
        ) {
          parkingUnitPstApproved.add(pst);
          parkingUnitsPstApprovedId.add(pst.Id);
          unitSaleIds.add(pst.Unit_Sale__c);
          parkingPaymentPlanSelected.add(pst.Parking_Payment_Plan_Template__c);  
        } 
      }
    }
    if (!parkingUnitPstApproved.isEmpty()) {
      PSTAdditionOfParkingUnitsHelper.additionOfParkingUnits(
        parkingUnitPstApproved,
        parkingUnitsPstApprovedId,
        unitSaleIds,
        parkingPaymentPlanSelected
      );
    }
  }
}