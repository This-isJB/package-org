/**
 * @module             : Real_Estate_Module
 * @description        : get ppis for batch invoice
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Batch Invoice
 * @last modified on   : 06-25-2024
 * @last modified by   : SREERAM.R
 **/
public with sharing class GetPpiForBatchInvoiceGeneration {
  /**
   * @description get units based using dynamic soql
   * @param recordId batch invoice record id
   * @return ppis returns list of ppis
   */
  @AuraEnabled(cacheable=true)
  public static List<Payment_Plan_Item__c> wirePPIS(String recordId) {
    String query = 'SELECT Id,Payment_Plan_Item_Name__c,Property_Name__c,Unit_name__c,milestone_name_fml__c,Actual_Due_Date__c,Project__c FROM Payment_Plan_Item__c WHERE Status__c = \'Not Invoiced\'';
    Batch_Invoices__c batchInvoice = new Batch_Invoices__c();
    List<Batch_Invoices__c> batchInvoices = [
      SELECT
        Id,
        Account__c,
        Contact__c,
        Due_Date__c,
        Milestone__c,
        Project__c,
        Properties__c,
        Payment_Plan_Type__c
      FROM Batch_Invoices__c
      WHERE Id = :recordId
      WITH USER_MODE
    ];
    if (!batchInvoices.isEmpty()) {
      batchInvoice = batchInvoices[0];
      String account = batchInvoice.Account__c;
      String contact = batchInvoice.Contact__c;
      Date dueDate = batchInvoice.Due_Date__c;
      String milestone = batchInvoice.Milestone__c;
      String project = batchInvoice.Project__c;
      String properties = batchInvoice.Properties__c;
      String paymentPlanType = batchInvoice.Payment_Plan_Type__c;
      if (Project != null) {
        query += ' AND Project__c = :project';
      }
      if (Account != null) {
        query += ' AND Customer_Account__c = :account';
      }
      if (Contact != null) {
        query += ' AND Contact__c = :contact';
      }
      if (Milestone != null && paymentPlanType == 'Milestone') {
        query += ' AND Milestone__c = :milestone';
      }
      if (Properties != null) {
        query += ' AND Properties__c = :properties';
      }
      if (DueDate != null && paymentPlanType == 'Due Date') {
        query += ' AND Actual_Due_Date__c <= :dueDate';
      }
    }
    query += ' AND Batch_Invoice_Flag__c = false ORDER BY Actual_Due_Date__c ASC';
    List<Payment_Plan_Item__c> ppis = new List<Payment_Plan_Item__c>();
    ppis = Database.query(query);
    return ppis;
  }
}