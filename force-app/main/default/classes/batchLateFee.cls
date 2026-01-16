/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : 
 * @last modified on   : 10-06-2024
 * @last modified by   : SREERAM.R
 * @last modification  : 
**/
global class batchLateFee implements Database.Batchable<sObject> {
  global Set<Id> complexLPFPPIIds = new Set<Id>();

  global Set<Id> recordIds;
  global batchLateFee(Set<Id> ids) {
    recordIds = ids;
  }

  global Database.QueryLocator start(Database.BatchableContext BC) {
    return Database.getQueryLocator(
      [
        SELECT
          Id,
          Actual_Due_Date__c,
          Contact__c,
          Customer_Account__c,
          Amount__c,
          Milestone__c,
          Project__c,
          Project__r.Penalty_Charge__c,
          Project__r.Interest_Rate__c,
          Properties__c,
          Properties__r.Penalty_Charges__c,
          Properties__r.Interest_Rate__c,
          Tax_Amount__c,
          Total_Amount_Excluding_Tax__c,
          Unit_Sale__c,
          Units__c,
          Late_Payment_Fee_Batch_Generation__c,
          Payment_Completed_Date__c,
          Offer__c,
          Tax_Percentage__c,
          Enquiry__c,
          Payment_Plan_Item_Name__c,
          Unit_Sale__r.Offer__r.Tax_Code__c,
          Status__c,
          Late_Payment_Fee_Batch_Generation__r.INST_Not_Paid_Or_Partially_Paid__c,
          Late_Payment_Fee_Batch_Generation__r.Installment_Paid_After_Due_Date__c,
          Late_Payment_Applied_Till__c,
          Count_Receipt_Distributions__c
        FROM Payment_Plan_Item__c
        WHERE Late_Payment_Fee_Batch_Generation__c IN :recordIds
      ]
    );
  }

  global void execute(
    Database.BatchableContext BC,
    List<Payment_Plan_Item__c> paymentPlanItem
  ) {
    List<Payment_Plan_Item__c> newPaymentPlanItems = new List<Payment_Plan_Item__c>();
    map<Id, Receivable_Item__c> receivableItemMap = new Map<Id, Receivable_Item__c>();
    List<Payment_Plan_Item__c> directLatePayment = new List<Payment_Plan_Item__c>();
    List<Payment_Plan_Item__c> updateOldPPI = new List<Payment_Plan_Item__c>();
    List<Payment_Plan_Item__c> complexLatePayment = new List<Payment_Plan_Item__c>();
    for (Payment_Plan_Item__c ppItem : paymentPlanItem) {
      if (
        ppItem.Status__c == 'Not Invoiced' ||
        ppItem.Status__c == 'Invoiced'
      ) {
        directLatePayment.add(ppItem);
        Payment_Plan_Item__c ppi = new Payment_Plan_Item__c();
        ppi.Id = ppItem.Id;
        ppi.Late_Payment_Generation_Flag__c = false;
        ppi.Late_Payment_Fee_Batch_Generation__c = null;
        ppi.Late_Payment_Applied_Till__c = system.today();
        updateOldPPI.add(ppi);
      }
      if (
        ppItem.Status__c == 'Received' &&
        ppItem.Count_Receipt_Distributions__c == 1
      ) {
        directLatePayment.add(ppItem);
        Payment_Plan_Item__c ppiupdate = new Payment_Plan_Item__c();
        ppiupdate.Id = ppItem.Id;
        ppiupdate.Late_Payment_Fee_Batch_Generation__c = null;
        ppiupdate.Late_Payment_Applied_Till__c = ppItem.Payment_Completed_Date__c;
        updateOldPPI.add(ppiupdate);
      }
      if (
        (ppItem.Status__c == 'Received' &&
        ppItem.Count_Receipt_Distributions__c > 1) ||
        (ppItem.Status__c == 'Partially Received')
      ) {
        complexLatePayment.add(ppItem);
      }
    }
    for (Payment_Plan_Item__c ppItem : directLatePayment) {
      Decimal penaltyChargesProject = ppItem.Project__r.Penalty_Charge__c;
      Decimal penaltyChargesProperty = ppItem.Properties__r.Penalty_Charges__c;
      Decimal interestRateProject = ppItem.Project__r.Interest_Rate__c;
      Decimal interestRateProperty = ppItem.Properties__r.Interest_Rate__c;
      Decimal ppiAmount = ppItem.Amount__c;
      Date latepaymentFrom;
      if (ppItem.Late_Payment_Applied_Till__c != null) {
        latepaymentFrom = ppItem.Late_Payment_Applied_Till__c;
      }
      if (ppItem.Late_Payment_Applied_Till__c == null) {
        latepaymentFrom = ppItem.Actual_Due_Date__c;
      }
      Date latepaymentTill;
      if (
        ppItem.Late_Payment_Fee_Batch_Generation__r.INST_Not_Paid_Or_Partially_Paid__c ==
        true
      ) {
        latepaymentTill = system.today();
      }
      if (
        ppItem.Late_Payment_Fee_Batch_Generation__r.Installment_Paid_After_Due_Date__c ==
        true
      ) {
        latepaymentTill = ppItem.Payment_Completed_Date__c;
      }
      Integer NumberOfDueDays = latepaymentFrom.daysBetween(latepaymentTill);
      if (NumberOfDueDays != 0) {
        Decimal fineAmount =
          ((ppiAmount * NumberOfDueDays * interestRateProperty) / (365 * 100)) +
          penaltyChargesProperty;
        Decimal taxAmount = fineAmount * (ppItem.Tax_Percentage__c / 100);
        Decimal totalFineAmount = fineAmount + taxAmount;
        if (!receivableItemMap.containsKey(ppItem.Unit_Sale__c)) {
          receivableItemMap.put(ppItem.Unit_Sale__c, new Receivable_Item__c());
          Receivable_Item__c ri = receivableItemMap.get(ppItem.Unit_Sale__c);
          if (totalFineAmount != null) {
            ri.Amount__c = totalFineAmount;
          }
          if (fineAmount != null) {
            ri.Amount_Excluding_tax__c = fineAmount;
          }
          if (taxAmount != null) {
            ri.Tax_Amount__c = taxAmount;
          }
          if (ppItem.Unit_Sale__c != null) {
            ri.Unit_Sale__c = ppItem.Unit_Sale__c;
          }
          if (ppItem.Contact__c != null) {
            ri.Contact__c = ppItem.Contact__c;
          }
          if (ppItem.Enquiry__c != null) {
            ri.Enquiry__c = ppItem.Enquiry__c;
          }
          ri.Name__c = 'Late Payment Fee';
          if (ppItem.Project__c != null) {
            ri.Project__c = ppItem.Project__c;
          }
          if (ppItem.Properties__c != null) {
            ri.Properties__c = ppItem.Properties__c;
          }
          ri.Status__c = 'Active';
          if (taxAmount != null) {
            ri.Tax_Amount__c = taxAmount;
          }
          if (ppItem.Unit_Sale__r.Offer__r.Tax_Code__c != null) {
            ri.Tax_Code__c = ppItem.Unit_Sale__r.Offer__r.Tax_Code__c;
          }
          if (ppItem.Units__c != null) {
            ri.Units__c = ppItem.Units__c;
          }
          if (ppItem.Customer_Account__c != null) {
            ri.Account__c = ppItem.Customer_Account__c;
          }
          ri.Item__c = 'a0YQH000000MYku2AG';
        } else {
          Receivable_Item__c ri = receivableItemMap.get(ppItem.Unit_Sale__c);
          if (totalFineAmount != null) {
            ri.Amount__c += totalFineAmount;
          }
          if (fineAmount != null) {
            ri.Amount_Excluding_tax__c += fineAmount;
          }
          if (taxAmount != null) {
            ri.Tax_Amount__c += taxAmount;
          }
        }
        Payment_Plan_Item__c newPaymentPlanItem = new Payment_Plan_Item__c();
        newPaymentPlanItem.Actual_Due_Date__c = system.today();
        if (fineAmount != null) {
          newPaymentPlanItem.Total_Amount_Excluding_Tax__c = fineAmount;
        }
        if (ppItem.Enquiry__c != null) {
          newPaymentPlanItem.Enquiry__c = ppItem.Enquiry__c;
        }
        if (ppItem.Offer__c != null) {
          newPaymentPlanItem.Offer__c = ppItem.Offer__c;
        }
        if (ppItem.Unit_Sale__c != null) {
          newPaymentPlanItem.Unit_Sale__c = ppItem.Unit_Sale__c;
        }
        if (ppItem.Contact__c != null) {
          newPaymentPlanItem.Contact__c = ppItem.Contact__c;
        }
        if (ppItem.Project__c != null) {
          newPaymentPlanItem.Project__c = ppItem.Project__c;
        }
        if (ppItem.Properties__c != null) {
          newPaymentPlanItem.Properties__c = ppItem.Properties__c;
        }
        if (ppItem.Tax_Percentage__c != null) {
          newPaymentPlanItem.Tax_Percentage__c = ppItem.Tax_Percentage__c;
        }
        if (ppItem.Units__c != null) {
          newPaymentPlanItem.Units__c = ppItem.Units__c;
        }
        if (ppItem.Payment_Plan_Item_Name__c != null) {
          newPaymentPlanItem.Payment_Plan_Item_Name__c =
            'Late Payment Fine For - ' + ppItem.Payment_Plan_Item_Name__c;
        }
        if (ppItem.Customer_Account__c != null) {
          newPaymentPlanItem.Customer_Account__c = ppItem.Customer_Account__c;
        }
        if (ppItem.Contact__c != null) {
          newPaymentPlanItem.Contact__c = ppItem.Contact__c;
        }
        if (taxAmount != null) {
          newPaymentPlanItem.Tax_Amount__c = taxAmount;
        }
        if (totalFineAmount != null) {
          newPaymentPlanItem.Amount__c = totalFineAmount;
        }
        if (totalFineAmount != null) {
          newPaymentPlanItem.Amount_before_discount__c = totalFineAmount;
        }
        newPaymentPlanItem.Installment_Percentage__c = 100;
        newPaymentPlanItem.Name__c = 'a0YQH000000MYko2AG';
        newPaymentPlanItem.Late_Payment_Fee_Batch_Generation__c = ppItem.Late_Payment_Fee_Batch_Generation__c;
        newPaymentPlanItem.Late_Payment_For__c = ppItem.Id;
        newPaymentPlanItems.add(newPaymentPlanItem);
      }
    }
    List<Receivable_Item__c> receivableItems = new List<Receivable_Item__c>();
    receivableItems.addAll(receivableItemMap.values());
    if (receivableItems != null && receivableItems.size() > 0) {
      insert receivableItems;
    }
    if (newPaymentPlanItems != null && newPaymentPlanItems.size() > 0) {
      insert newPaymentPlanItems;
    }
    map<id, id> unitSaleAndRecivableItemidsMap = new Map<id, id>();
    for (Receivable_Item__c receivableItem : receivableItems) {
      if (
        !unitSaleAndRecivableItemidsMap.containsKey(receivableItem.Unit_Sale__c)
      ) {
        unitSaleAndRecivableItemidsMap.put(
          receivableItem.Unit_Sale__c,
          receivableItem.Id
        );
      }
    }
    List<Payment_Plan_Item__c> paymentPlanItemsupdate = new List<Payment_Plan_Item__c>();
    for (Payment_Plan_Item__c ppItem : newPaymentPlanItems) {
      Payment_Plan_Item__c newPaymentPlanItem = new Payment_Plan_Item__c();
      newPaymentPlanItem.Id = ppItem.Id;
      newPaymentPlanItem.Receivable_Item__c = unitSaleAndRecivableItemidsMap.get(
        ppItem.Unit_Sale__c
      );
      paymentPlanItemsupdate.add(newPaymentPlanItem);
    }
    if (updateOldPPI != null && updateOldPPI.size() > 0) {
      update updateOldPPI;
    }
    if (paymentPlanItemsupdate != null && paymentPlanItemsupdate.size() > 0) {
      update paymentPlanItemsupdate;
    }
  }

  global void finish(Database.BatchableContext BC) {
  }
}