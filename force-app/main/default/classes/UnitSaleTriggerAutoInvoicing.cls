/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-20-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class UnitSaleTriggerAutoInvoicing implements TriggerAction.AfterUpdate {
  public void afterUpdate(
    List<Unit_Sale__c> newUnitSales,
    List<Unit_Sale__c> oldUnitSales
  ) {
    Map<Id, Unit_Sale__c> oldUnitSalesMap = new Map<Id, Unit_Sale__c>();
    for (Unit_Sale__c unitSale : oldUnitSales) {
      oldUnitSalesMap.put(unitSale.Id, unitSale);
    }
    SObject oldUnitSaleVar = new Unit_Sale__c();
    List<Id> unitsForAutoInvoicing = new List<Id>();
    for (Unit_Sale__c unitSale : newUnitSales) {
      oldUnitSaleVar = oldUnitSalesMap.get(unitSale.Id);
      if (
        unitSale.Payment_Plan_Items_Created__c == true &&
        oldUnitSaleVar.get('Payment_Plan_Items_Created__c') != true
      ) {
        unitsForAutoInvoicing.add(unitSale.Id);
      }
    }
    List<Payment_Plan_Item__c> paymentPlanItemsForInvoicing = new List<Payment_Plan_Item__c>();
    if (unitsForAutoInvoicing.size() > 0 && unitsForAutoInvoicing != null) {
      getPayemntPlanItems(unitsForAutoInvoicing);
    }
  }

  private void getPayemntPlanItems(List<Id> unitsForAutoInvoicing) {
    system.debug('Inside unitSaleTriggerHelper.getPayemntPlanItems');
    List<Payment_Plan_Item__c> paymentPlanItems = [
      SELECT
        Id,
        Actual_Due_Date__c,
        Contact__c,
        Customer_Account__c,
        Amount__c,
        Milestone__c,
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
        AND Unit_Sale__c IN :unitsForAutoInvoicing
        AND Actual_Due_Date__c <= TODAY
    ];
    if (paymentPlanItems.size() > 0 && paymentPlanItems != null) {
      generateInvoice(paymentPlanItems);
    }
  }

  private void generateInvoice(List<Payment_Plan_Item__c> paymentPlanItems) {
    system.debug('Inside unitSaleTriggerHelper.getPayemntPlanItems');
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
    List<Statement_of_account__c> Statementofaccounts = new List<Statement_of_account__c>();
    for (Invoice__c invoice : invoicesToCreate) {
      Payment_Plan_Item__c newPaymentPlanItem = new Payment_Plan_Item__c();
      newPaymentPlanItem.Id = invoice.Payment_Plan_Item__c;
      newPaymentPlanItem.Status__c = 'Invoiced';
      newPaymentPlanItem.Invoice__c = invoice.Id;
      newPaymentPlanItem.Invoice_Date__c = system.Today();
      newPaymentPlanItem.Auto_Invoiced_Date__c = system.Today();
      paymentPlanItemUpdate.add(newPaymentPlanItem);
      Statement_of_account__c newSOA = new Statement_of_account__c();
      if (invoice.Account__c != null) {
        newSOA.Account__c = invoice.Account__c;
      }
      newSOA.Amount__c = invoice.Invoice_Amount__c;
      newSOA.Customer_Contact__c = invoice.Contact__c;
      newSOA.Mode__c = 'Debit';
      newSOA.Invoice__c = invoice.Id;
      newSOA.Transaction_Date__c = system.Today();
      newSOA.Type__c = 'Invoice';
      newSOA.Unit__c = invoice.Units__c;
      newSOA.Unit_sale__c = invoice.Unit_Sale__c;
      Statementofaccounts.add(newSOA);
    }
    update paymentPlanItemUpdate;
    insert Statementofaccounts;
  }
}