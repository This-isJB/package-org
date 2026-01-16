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
global class batchLateFeeComplex implements Database.Batchable<sObject> {
  global Set<Id> complexLPFPPIIds;

  global batchLateFeeComplex(Set<Id> ids) {
    complexLPFPPIIds = ids;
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
        WHERE Id IN :complexLPFPPIIds
      ]
    );
  }

  global void execute(
    Database.BatchableContext BC,
    List<Payment_Plan_Item__c> paymentPlanItem
  ) {
    List<receipt_distributions__c> receiptDistributions = [
      SELECT
        Id,
        Amount__c,
        Payment_Plan_Item__c,
        Status__c,
        CreatedDate,
        Payment_Plan_Item__r.Late_Payment_Applied_Till__c,
        Pending_Amount_Before_Distribution__c,
        Pending_Amount_After_Distribution__c,
        Created_Date__c
      FROM receipt_distributions__c
      WHERE Payment_Plan_Item__c IN :complexLPFPPIIds
      ORDER BY CreatedDate ASC
    ];
    Map<Id, List<receipt_distributions__c>> ppiReciptDistributionMap = new Map<Id, List<receipt_distributions__c>>();
    List<Late_Payment_Line_item__c> lplis = new List<Late_Payment_Line_item__c>();
    for (receipt_distributions__c rd : receiptDistributions) {
      if (!ppiReciptDistributionMap.containsKey(rd.Payment_Plan_Item__c)) {
        ppiReciptDistributionMap.put(
          rd.Payment_Plan_Item__c,
          new List<receipt_distributions__c>()
        );
      }
      ppiReciptDistributionMap.get(rd.Payment_Plan_Item__c).add(rd);
    }
    List<Payment_Plan_Item__c> newPaymentPlanItems = new List<Payment_Plan_Item__c>();
    map<Id, Receivable_Item__c> receivableItemMap = new Map<Id, Receivable_Item__c>();
    List<Payment_Plan_Item__c> updateOldPPI = new List<Payment_Plan_Item__c>();
    for (Payment_Plan_Item__c ppItem : paymentPlanItem) {
      if (ppItem.Status__c == 'Partially Received') {
        Payment_Plan_Item__c ppi = new Payment_Plan_Item__c();
        ppi.Id = ppItem.Id;
        ppi.Late_Payment_Generation_Flag__c = false;
        ppi.Late_Payment_Fee_Batch_Generation__c = null;
        ppi.Late_Payment_Applied_Till__c = system.today();
        updateOldPPI.add(ppi);
      }
      if (ppItem.Status__c == 'Received') {
        Payment_Plan_Item__c ppiupdate = new Payment_Plan_Item__c();
        ppiupdate.Id = ppItem.Id;
        ppiupdate.Late_Payment_Fee_Batch_Generation__c = null;
        ppiupdate.Late_Payment_Applied_Till__c = ppItem.Payment_Completed_Date__c;
        updateOldPPI.add(ppiupdate);
      }
    }
    for (Payment_Plan_Item__c ppItem : paymentPlanItem) {
      Decimal penaltyChargesProject = ppItem.Project__r.Penalty_Charge__c;
      Decimal penaltyChargesProperty = ppItem.Properties__r.Penalty_Charges__c;
      Decimal interestRateProject = ppItem.Project__r.Interest_Rate__c;
      Decimal interestRateProperty = ppItem.Properties__r.Interest_Rate__c;
      Decimal ppiAmount = ppItem.Amount__c;
      Date latepaymentFrom;
      Date latepaymentTill;
      Integer NumberOfDueDays;
      Decimal fineAmount = 0;
      Decimal taxAmount;
      Decimal totalFineAmount;
      Decimal remainingAmount = 0;
      Decimal startingPendingAmount;
      Decimal endingPendingAmount;
      Date latePaymentAppliedTill;
      List<receipt_distributions__c> receiptDistributionList = new List<receipt_distributions__c>();
      receiptDistributionList = ppiReciptDistributionMap.get(ppItem.Id);
      for (receipt_distributions__c rd : receiptDistributionList) {
        if (ppItem.Actual_Due_Date__c < rd.Created_Date__c) {
          if (rd.Payment_Plan_Item__r.Late_Payment_Applied_Till__c != null) {
            if (
              rd.Payment_Plan_Item__r.Late_Payment_Applied_Till__c <
              rd.Created_Date__c
            ) {
              if (ppItem.Late_Payment_Applied_Till__c != null) {
                latepaymentFrom = ppItem.Late_Payment_Applied_Till__c;
              }
              if (ppItem.Late_Payment_Applied_Till__c == null) {
                latepaymentFrom = ppItem.Actual_Due_Date__c;
              }
              if (latePaymentAppliedTill != null) {
                latepaymentFrom = latePaymentAppliedTill;
              }
              latepaymentTill = rd.Created_Date__c;
              NumberOfDueDays = latepaymentFrom.daysBetween(latepaymentTill);
              startingPendingAmount = rd.Pending_Amount_Before_Distribution__c;
              fineAmount += ((startingPendingAmount *
              NumberOfDueDays *
              interestRateProperty) / (365 * 100));
              Late_Payment_Line_item__c lpli = new Late_Payment_Line_item__c();
              lpli.Late_Payment_Fine_Amount_Excluding_Tax__c = ((startingPendingAmount *
              NumberOfDueDays *
              interestRateProperty) / (365 * 100));
              lpli.Late_Payment_Fine_From__c = latepaymentFrom;
              lpli.Late_Payment_Fine_To__c = latepaymentTill;
              lpli.Payment_Plan_Item__c = ppItem.Id;
              lplis.add(lpli);
              latePaymentAppliedTill = rd.Created_Date__c;
              endingPendingAmount = rd.Pending_Amount_After_Distribution__c;
            }
          }
          if (rd.Payment_Plan_Item__r.Late_Payment_Applied_Till__c == null) {
            if (ppItem.Late_Payment_Applied_Till__c != null) {
              latepaymentFrom = ppItem.Late_Payment_Applied_Till__c;
            }
            if (ppItem.Late_Payment_Applied_Till__c == null) {
              latepaymentFrom = ppItem.Actual_Due_Date__c;
            }
            if (latePaymentAppliedTill != null) {
              latepaymentFrom = latePaymentAppliedTill;
            }
            latepaymentTill = rd.Created_Date__c;
            NumberOfDueDays = latepaymentFrom.daysBetween(latepaymentTill);
            startingPendingAmount = rd.Pending_Amount_Before_Distribution__c;
            fineAmount += ((startingPendingAmount *
            NumberOfDueDays *
            interestRateProperty) / (365 * 100));
            Late_Payment_Line_item__c lpli = new Late_Payment_Line_item__c();
            lpli.Late_Payment_Fine_Amount_Excluding_Tax__c = ((startingPendingAmount *
            NumberOfDueDays *
            interestRateProperty) / (365 * 100));
            lpli.Late_Payment_Fine_From__c = latepaymentFrom;
            lpli.Late_Payment_Fine_To__c = latepaymentTill;
            lpli.Payment_Plan_Item__c = ppItem.Id;
            lplis.add(lpli);
            latePaymentAppliedTill = rd.Created_Date__c;
            endingPendingAmount = rd.Pending_Amount_After_Distribution__c;
          }
        }
      }
      if (
        ppItem.Status__c != 'Received' &&
        latePaymentAppliedTill != system.today()
      ) {
        NumberOfDueDays = latePaymentAppliedTill.daysBetween(system.today());
        fineAmount +=
          ((endingPendingAmount * NumberOfDueDays * interestRateProperty) /
          (365 * 100)) + penaltyChargesProperty;
      } else {
        if (fineAmount != 0) {
          fineAmount += penaltyChargesProperty;
        }
      }
      if (fineAmount != 0) {
        taxAmount = fineAmount * (ppItem.Tax_Percentage__c / 100);
        totalFineAmount = fineAmount + taxAmount;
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
        if (fineAmount != null) {
          newPaymentPlanItem.Total_Amount_Excluding_Tax__c = fineAmount;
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
        newPaymentPlanItem.Actual_Due_Date__c = system.today();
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
    if (lplis != null && lplis.size() > 0) {
      insert lplis;
    }
    // List<Late_Payment_Line_item__c> lplisUpdate = new List<Late_Payment_Line_item__c>();
    // for (Payment_Plan_Item__c ppItem : newPaymentPlanItems) {
    //     for(Late_Payment_Line_item__c lpl : lplis){
    //         if(lpl.Payment_Plan_Item__c == ppItem.Late_Payment_For__c){
    //             Late_Payment_Line_item__c lpli = new Late_Payment_Line_item__c();
    //             lpli.Id = lpl.Id;
    //             lpli.Payment_Plan_Item__c = ppItem.Id;
    //             lplisUpdate.add(lpli);
    //         }
    //     }
    // }
    // Update lplisUpdate;
  }

  global void finish(Database.BatchableContext BC) {
  }
}