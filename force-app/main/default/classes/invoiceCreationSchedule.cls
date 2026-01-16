/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : 
 * @last modified on   : 05-23-2024
 * @last modified by   : SREERAM.R
 * @last modification  : 
**/
global class invoiceCreationSchedule implements Schedulable {
  global void execute(SchedulableContext sc) {
    List<Payment_Plan_Item__c> paymentPlanItems = [
      SELECT
        Id,
        Actual_Due_Date__c,
        Contact__c,
        Customer_Account__c,
        Amount__c,
        Milestone__c,
        Auto_Invoice_Date__c,
        Project__c,
        Properties__c,
        Tax_Amount__c,
        Total_Amount_Excluding_Tax__c,
        Unit_Sale__c,
        Units__c
      FROM Payment_Plan_Item__c
      WHERE
        Units__r.Properties__c != NULL
        AND Units__r.Properties__r.Enabled_For_Auto_Invoicing__c = TRUE
        AND Status__c = 'Not Invoiced'
        AND Auto_Invoice_Date__c = TODAY
      WITH USER_MODE
    ];
    List<Invoice__c> invoicesToCreate = new List<Invoice__c>();
    List<Payment_Plan_Item__c> paymentPlanItemUpdate = new List<Payment_Plan_Item__c>();
    for (Payment_Plan_Item__c paymentPlanItem : paymentPlanItems) {
      Invoice__c newInvoice = new Invoice__c();
      newInvoice.Account__c = paymentPlanItem.Customer_Account__c;
      newInvoice.Actual_Due_Date__c = paymentPlanItem.Actual_Due_Date__c;
      newInvoice.Contact__c = paymentPlanItem.Contact__c;
      newInvoice.Invoice_Amount__c = paymentPlanItem.Amount__c;
      newInvoice.Invoice_Date__c = system.Today();
      newInvoice.Milestone__c = paymentPlanItem.Milestone__c;
      newInvoice.Payment_Plan_Item__c = paymentPlanItem.Id;
      newInvoice.Project__c = paymentPlanItem.Project__c;
      newInvoice.Properties__c = paymentPlanItem.Properties__c;
      newInvoice.Status__c = 'Active';
      newInvoice.Tax_Value__c = paymentPlanItem.Tax_Amount__c;
      newInvoice.Total_Amount_Excluding_Tax__c = paymentPlanItem.Total_Amount_Excluding_Tax__c;
      newInvoice.Unit_Sale__c = paymentPlanItem.Unit_Sale__c;
      newInvoice.Units__c = paymentPlanItem.Units__c;
      invoicesToCreate.add(newInvoice);
    }
    insert invoicesToCreate;
    for (Invoice__c invoice : invoicesToCreate) {
      Payment_Plan_Item__c newPaymentPlanItem = new Payment_Plan_Item__c();
      newPaymentPlanItem.Id = invoice.Payment_Plan_Item__c;
      newPaymentPlanItem.Status__c = 'Invoiced';
      newPaymentPlanItem.Invoice__c = invoice.Id;
      newPaymentPlanItem.Auto_Invoiced_Date__c = system.today();
      newPaymentPlanItem.Invoice_Date__c = system.today();
      paymentPlanItemUpdate.add(newPaymentPlanItem);
    }
    update paymentPlanItemUpdate;
  }
}