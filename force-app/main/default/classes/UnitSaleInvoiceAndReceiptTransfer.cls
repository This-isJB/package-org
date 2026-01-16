/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-20-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class UnitSaleInvoiceAndReceiptTransfer implements TriggerAction.AfterUpdate {
    public void afterUpdate(List<Unit_Sale__c> newUnitSales, List<Unit_Sale__c> oldUnitSales) {
        Map<Id,Unit_Sale__c> oldUnitSaleMap = new Map<Id,Unit_Sale__c>();
        for(Unit_Sale__c unitSale : oldUnitSales){
            if(!oldUnitSaleMap.containsKey(unitSale.Id)){
                oldUnitSaleMap.put(unitSale.Id,unitSale);
            }
        }
        Set<Unit_Sale__c> UnitSales = new Set<Unit_Sale__c>();
        Set<Id> unitSaleIds = new Set<Id>();
        for (Unit_Sale__c UnitSale : newUnitSales) {
            if (UnitSale.ReceiptAndInvoicePassed_From_Reservation__c == true && oldUnitSaleMap.get(UnitSale.Id).ReceiptAndInvoicePassed_From_Reservation__c != true) {
                UnitSales.add(UnitSale);
                unitSaleIds.add(UnitSale.Id);
            }
        }
        System.debug('Unit Sales: ' + UnitSales);
        System.debug('Unit Sale IDs: ' + unitSaleIds);

        List<Invoice__c> invoices = [SELECT Id, Invoice_Amount__c, Invoice_Date__c, Offer_Payment_Plan_Item__c, Unit_Sale__c, Account__c, Contact__c, Project__c, Units__c
                                     FROM Invoice__c WHERE Unit_Sale__c IN :unitSaleIds];
        System.debug('Invoices: ' + invoices);

        Set<Id> offerPaymentPlanItemIds = new Set<Id>();
        for (Invoice__c invoice : invoices) {
            if (invoice.Offer_Payment_Plan_Item__c != null) {
                offerPaymentPlanItemIds.add(invoice.Offer_Payment_Plan_Item__c);
            }
        }
        System.debug('Offer Payment Plan Item IDs: ' + offerPaymentPlanItemIds);

        List<Payment_Plan_Item__c> paymentPlanItems = [SELECT Id, Amount__c, Offer_Payment_Plan_Item__c 
                                                       FROM Payment_Plan_Item__c WHERE Offer_Payment_Plan_Item__c IN :offerPaymentPlanItemIds];
        System.debug('Payment Plan Items: ' + paymentPlanItems);

        Map<Id, Payment_Plan_Item__c> paymentPlanItemMap = new Map<Id, Payment_Plan_Item__c>();
        for (Payment_Plan_Item__c paymentPlanItem : paymentPlanItems) {
            if (!paymentPlanItemMap.containsKey(paymentPlanItem.Offer_Payment_Plan_Item__c)) {
                paymentPlanItemMap.put(paymentPlanItem.Offer_Payment_Plan_Item__c, paymentPlanItem);
            }
        }
        System.debug('Payment Plan Item Map: ' + JSON.serialize(paymentPlanItemMap));

        List<Invoice__c> invoicesForUpdate = new List<Invoice__c>();
        List<Payment_Plan_Item__c> paymentPlanItemsForUpdate = new List<Payment_Plan_Item__c>();
        List<receipt_distributions__c> receiptDistributions = new List<receipt_distributions__c>();

        for (Invoice__c invoice : invoices) {
            Payment_Plan_Item__c ppi = paymentPlanItemMap.get(invoice.Offer_Payment_Plan_Item__c);
            if (ppi != null) {
                System.debug('Matching Payment Plan Item: ' + ppi);
                invoice.Payment_Plan_Item__c = ppi.Id;
                invoicesForUpdate.add(invoice);

                Payment_Plan_Item__c ppiUpdate = new Payment_Plan_Item__c();
                ppiUpdate.Id = ppi.Id;
                ppiUpdate.Received_Amount__c = invoice.Invoice_Amount__c;
                //ppiUpdate.Received_amount_reciept__c = invoice.Invoice_Amount__c;
                paymentPlanItemsForUpdate.add(ppiUpdate);

                receipt_distributions__c receiptDistribution = new receipt_distributions__c();
                receiptDistribution.Account__c = invoice.Account__c;
                receiptDistribution.Amount__c = invoice.Invoice_Amount__c;
                receiptDistribution.Contact__c = invoice.Contact__c;
                receiptDistribution.Created_Date__c = Date.today();
                receiptDistribution.Payment_Plan_Item__c = ppi.Id;
                receiptDistribution.Project__c = invoice.Project__c;
                receiptDistribution.Status__c = 'Active';
                receiptDistribution.Unit_Sale__c = invoice.Unit_Sale__c;
                receiptDistribution.Units__c = invoice.Units__c;
                receiptDistributions.add(receiptDistribution);
            }
        }

        System.debug('Invoices for Update: ' + invoicesForUpdate);
        System.debug('Payment Plan Items for Update: ' + paymentPlanItemsForUpdate);
        System.debug('Receipt Distributions: ' + receiptDistributions);

        if (!invoicesForUpdate.isEmpty()) {
            try {
                update invoicesForUpdate;
            } catch (DmlException e) {
                System.debug('Invoice Update Error: ' + e.getMessage());
           }
        }

        if (!paymentPlanItemsForUpdate.isEmpty()) {
            try {
                update paymentPlanItemsForUpdate;
            } catch (DmlException e) {
                System.debug('Payment Plan Item Update Error: ' + e.getMessage());
            }
        }

        if (!receiptDistributions.isEmpty()) {
            try {
              insert receiptDistributions;
            } catch (DmlException e) {
                System.debug('Receipt Distribution Insert Error: ' + e.getMessage());
            }
        }
    }
}