/**
 * @module             : Real_Estate_Module
 * @description        : A helper class to update installlment %, Amount, Milestone,Actual due date with the values of Proposed %, Proposed Amount,Proposed Milestone
 *                        and proposed milestone respectively.
 * @namespace          : 
 * @author             : Nisha Tony
 * @group              : 
 * @last modified on   : 05-18-2024
 * @last modified by   : Nisha Tony
 * @last modification  : 
**/
public with sharing class pstVariationAgreementHelper {
  // Constructor
  public pstVariationAgreementHelper() {
    system.debug(
      'Inside pstVariationAgreementHelper.pstVariationAgreementHelper'
    );
  }
  /**
   * @description Updates installment %, Amount, Milestone, Actual due date with proposed values
   * @param receivableItemsId Set of receivable item IDs to process
   */
  public static void variationOfAgreementCompelte(Set<Id> receivableItemsId) {
    system.debug(
      'Inside Inside pstVariationAgreementHelper.variationOfAgreementCompelte'
    );
    //Query the Payment_Plan_Item__c records
    List<Payment_Plan_Item__c> paymentPlanItems = [
      SELECT
        Id,
        Proposed_Due_Date__c,
        Proposed_Amount__c,
        Proposed__c,
        Proposed_Milestone__c,
        Receivable_Item__c,
        Status__c,
        Installment_Percentage__c,
        Tax_Percentage__c
      FROM Payment_Plan_Item__c
      WHERE
        Receivable_Item__c IN :receivableItemsId
      AND  Status__c IN ('Not Invoiced', 'Pending Verification')
    ];
    //Prepare a list to hold the updated records
    List<Payment_Plan_Item__c> paymentPlanItemsUpdated = new List<Payment_Plan_Item__c>();
    //Loop through the records and update the newly generated ppi under PST Variation Agreement status with 'Pending Verification' as 'Not Invoiced' after approval
    for (Payment_Plan_Item__c ppi : paymentPlanItems) {
      if (ppi.Status__c == 'Pending Verification') {
        ppi.Status__c = 'Not Invoiced';
      }
      if (ppi.Proposed_Due_Date__c != null) {
        ppi.Actual_Due_Date__c = ppi.Proposed_Due_Date__c; // Update Actual due date with Proposed Due date
      }
      if (ppi.Proposed_Amount__c != null && ppi.Tax_Percentage__c != null) {
        ppi.Amount__c = ppi.Proposed_Amount__c + (ppi.Tax_Percentage__c * ppi.Proposed_Amount__c) / 100;
        ppi.Amount_before_discount__c = ppi.Proposed_Amount__c + (ppi.Tax_Percentage__c * ppi.Proposed_Amount__c) / 100;
      }
      if (ppi.Proposed__c != null) {
        ppi.Installment_Percentage__c = ppi.Proposed__c; // Update Installment Percent with Proposed Percent
      }
      if (ppi.Tax_Percentage__c != null && ppi.Proposed_Amount__c != null) {
        ppi.Tax_Amount__c = (ppi.Tax_Percentage__c * ppi.Proposed_Amount__c) / 100;
      }
      if (ppi.Proposed_Amount__c != null) {
        ppi.Total_Amount_Excluding_Tax__c = ppi.Proposed_Amount__c;
      }
      if (ppi.Proposed_Milestone__c != null) {
        ppi.Milestone__c = ppi.Proposed_Milestone__c; // Update Milestone with Proposed Milestone
      }
        // Reset proposed fields
        ppi.Proposed__c = 0;
        ppi.Proposed_Amount__c = 0;
        ppi.Proposed_Milestone__c = null;
        ppi.Proposed_Due_Date__c = null;
      paymentPlanItemsUpdated.add(ppi);
    }
    // Update the records in Salesforce
    if (!paymentPlanItemsUpdated.isEmpty()) {
      try {
        update paymentPlanItemsUpdated;
      } catch (Exception e) {
        System.debug('Error updating records: ' + e.getMessage());
        throw e; // Rethrow the exception to handle it in the calling code
      }
    }
  }
}