/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-21-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class PST_TriggerVariationAgreementCreation implements TriggerAction.AfterInsert{
  public void afterInsert(
    List<Post_Sale_Transactions__c> newPostSaleTransactions
  ) {
    List<Post_Sale_Transactions__c> varAgrPsts = new List<Post_Sale_Transactions__c>();
    for (Post_Sale_Transactions__c pst : newPostSaleTransactions) {
      if (pst.Type__c == 'Variation Agreement') {
        varAgrPsts.add(pst);
      }
    }
    if (varAgrPsts.size() > 0 && varAgrPsts != null) {
      ppiProposedValuesUpdate(varAgrPsts);
    }
  }

  private void ppiProposedValuesUpdate(
    List<Post_Sale_Transactions__c> varAgrPsts
  ) {
    system.debug(
      'Inside postSaleTransactionTriggerHelper.ppiProposedValuesUpdate'
    );
    set<Id> receivableItemIds = new Set<Id>();
    for (Post_Sale_Transactions__c pst : varAgrPsts) {
      receivableItemIds.add(pst.Receivable_Item__c);
    }
    List<Payment_Plan_Item__c> paymentPlanItems = new List<Payment_Plan_Item__c>();
    if (receivableItemIds.size() > 0 && receivableItemIds != null) {
      paymentPlanItems = [
        SELECT
          Id,
          Installment_Percentage__c,
          Amount__c,
          Milestone__c,
          Actual_Due_Date__c,
          Total_Amount_Excluding_Tax__c
        FROM Payment_Plan_Item__c
        WHERE
          Receivable_Item__c IN :receivableItemIds
          AND Status__c = 'Not Invoiced'
      ];
    }
    List<Payment_Plan_Item__c> updatedPaymentPlanItems = new List<Payment_Plan_Item__c>();
    for (Payment_Plan_Item__c ppi : paymentPlanItems) {
      Payment_Plan_Item__c paymentPlanItem = new Payment_Plan_Item__c();
      paymentPlanItem.Id = ppi.Id;
      paymentPlanItem.Proposed__c = ppi.Installment_Percentage__c;
      paymentPlanItem.Proposed_Amount__c = ppi.Total_Amount_Excluding_Tax__c;
      paymentPlanItem.Proposed_Milestone__c = ppi.Milestone__c;
      paymentPlanItem.Proposed_Due_Date__c = ppi.Actual_Due_Date__c;
      updatedPaymentPlanItems.add(paymentPlanItem);
    }
    update updatedPaymentPlanItems;
  }
}