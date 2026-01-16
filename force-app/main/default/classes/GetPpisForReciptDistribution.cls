/**
 * @module             : Real_Estate_Module
 * @description        : get ppi and receipt details for receipt distribution lwc page
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Receipt Distribution
 * @last modified on   : 05-23-2024
 * @last modified by   : SREERAM.R
 **/
public with sharing class GetPpisForReciptDistribution {
  /**
   * @description Get receipt details and payment plan items to be distributed
   * @param recordId receipt id
   * @return returns payment plan items to be distributed
   */
  @AuraEnabled(cacheable=true)
  public static list<Payment_Plan_Item__c> methodName(String recordId) {
    List<Payment_Plan_Item__c> result = new List<Payment_Plan_Item__c>();
    try {
      Receipt__c unitsaleid = [
        SELECT Unit_Sale__c
        FROM Receipt__c
        WHERE Id = :recordId
        WITH USER_MODE
      ];

      Receipt__c contactid = [
        SELECT Contact__c, Distribute_for_contact__c
        FROM Receipt__c
        WHERE Id = :recordId
        WITH USER_MODE
      ];

      Id unitsaleidcollected = unitsaleid.Unit_Sale__c;
      Id contactidcollected = contactid.Contact__c;

      List<Payment_Plan_Item__c> paymentPlanItems = [
        SELECT
          Id,
          Actual_Due_Date__c,
          Amount__c,
          Amount_Received__c,
          Enquiry__c,
          Received_Amount__c,
          Pending_Amount__c,
          Status__c,
          Name,
          Name__c,
          Unit_name__c,
          Item_name__c,
          Payment_Plan_Item_Name__c,
          Cheque__c,
          Received_amount_reciept__c
        FROM Payment_Plan_Item__c
        WHERE
          Unit_Sale__c = :unitsaleidcollected
          AND Payment_Completed__c = 'No'
          AND (Status__c = 'Invoiced'
          OR Status__c = 'Partially Received'
          OR Status__c = 'Not Invoiced')
        WITH USER_MODE
      ];

      List<Payment_Plan_Item__c> paymentPlanItemsContact = [
        SELECT
          Id,
          Actual_Due_Date__c,
          Amount__c,
          Amount_Received__c,
          Enquiry__c,
          Received_Amount__c,
          Pending_Amount__c,
          Status__c,
          Name,
          Name__c,
          Unit_name__c,
          Item_name__c,
          Payment_Plan_Item_Name__c,
          Cheque__c,
          Contact__c,
          Received_amount_reciept__c
        FROM Payment_Plan_Item__c
        WHERE
          Contact__c = :contactidcollected
          AND Payment_Completed__c = 'No'
          AND (Status__c = 'Invoiced'
          OR Status__c = 'Partially Received')
        WITH USER_MODE
      ];

      string distributeForContact = contactid.Distribute_for_contact__c;
      if (distributeForContact == 'yes') {
        result = paymentPlanItemsContact;
      } else {
        result = paymentPlanItems;
      }
    } catch (Exception e) {
      System.debug(LoggingLevel.ERROR, 'Exception: ' + e.getMessage());
    }
    return result;
  }

  /**
   * @description Get receipt
   * @param recordId receipt id
   * @return returns receipt
   */
  @AuraEnabled(cacheable=true)
  public static Receipt__c getReciptAmount(String recordId) {
    Receipt__c receipt = new Receipt__c();
    try {
      receipt = [
        SELECT
          Amount__c,
          Distributed_Amount__c,
          Cheque_Distributed_Amount__c,
          Account__c,
          Contact__c,
          Unit_Sale__c,
          Mode__c,
          Cheque__c
        FROM Receipt__c
        WHERE Id = :recordId
        WITH USER_MODE
      ];
    } catch (Exception e) {
      System.debug(LoggingLevel.ERROR, 'Exception: ' + e.getMessage());
    }
    return receipt;
  }
}