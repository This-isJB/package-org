/**
 * @module             : Real_Estate_Module
 * @description        : get the payment plan items for late payment generation by dynamic soql
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Late Payment Fee Generation
 * @last modified on   : 06-25-2024
 * @last modified by   : SREERAM.R
 **/
public with sharing class GetPPIForLatePaymentGeneration {
  /**
   * @description get the payment plan items for late payment generation by dynamic soql
   * @param recordId Late_Payment_Fee_Batch_Generation__c record id
   * @return  ppis returns an list od payment plan items
   */
  @AuraEnabled(cacheable=true)
  public static List<Payment_Plan_Item__c> wirePPIS(String recordId) {
    String query = 'SELECT Id,Payment_Plan_Item_Name__c,Property_Name__c,Unit_name__c,milestone_name_fml__c,Actual_Due_Date__c,Project__c,Unit_Sale__c,Unit_Sale_Formula__c,Payment_Completed_Date__c,Late_Payment_Generation_Flag__c,Status__c FROM Payment_Plan_Item__c WHERE Late_Payment_Generation_Flag__c = false';
    Late_Payment_Fee_Batch_Generation__c latePaymentFeeBatchGeneration = new Late_Payment_Fee_Batch_Generation__c();
    List<Late_Payment_Fee_Batch_Generation__c> latePaymentFeeGenerationBatches = [
      SELECT
        Id,
        Project__c,
        Properties__c,
        INST_Not_Paid_Or_Partially_Paid__c,
        Installment_Paid_After_Due_Date__c
      FROM Late_Payment_Fee_Batch_Generation__c
      WHERE Id = :recordId
      WITH USER_MODE
    ];
    if (!latePaymentFeeGenerationBatches.isEmpty()) {
      latePaymentFeeBatchGeneration = latePaymentFeeGenerationBatches[0];

      String project = latePaymentFeeBatchGeneration.Project__c;
      String properties = latePaymentFeeBatchGeneration.Properties__c;
      if (project != null) {
        query += ' AND Project__c = :project';
      }
      if (properties != null) {
        query += ' AND Properties__c = :properties';
      }
      if (
        latePaymentFeeBatchGeneration.Installment_Paid_After_Due_Date__c == true
      ) {
        query += ' AND Status__c = \'Received\'';
        query += ' AND Overdue__c = true';
      }
      if (
        latePaymentFeeBatchGeneration.INST_Not_Paid_Or_Partially_Paid__c == true
      ) {
        query += ' AND (Status__c = \'Not Invoiced\'';
        query += ' OR Status__c = \'Partially Received\'';
        query += ' OR Status__c = \'Invoiced\' )';
        query += ' AND Overdue_Payment_Plan_Item_Flag__c = true';
      }
      query += ' ORDER BY Actual_Due_Date__c ASC';
    }
    List<Payment_Plan_Item__c> ppis = new List<Payment_Plan_Item__c>();
    ppis = Database.query(query);
    return ppis;
  }
}