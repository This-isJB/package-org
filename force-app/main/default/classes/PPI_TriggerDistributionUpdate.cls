/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 08-29-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class PPI_TriggerDistributionUpdate implements TriggerAction.Afterupdate {
  public class chargesInput {
    Id unitSaleId;
    decimal receivied;
    decimal additionalCharges;
  }

  public class recivableItemInput {
    Id receivableItemId;
    decimal receivedAmount;
  }

  public void afterUpdate(
    List<Payment_Plan_Item__c> newPaymentPlanItems,
    List<Payment_Plan_Item__c> oldPaymentPlanItems
  ) {
    Map<ID, Payment_Plan_Item__c> oldPaymentPlanItemsMap = new Map<ID, Payment_Plan_Item__c>();
    for (Payment_Plan_Item__c ppi : oldPaymentPlanItems) {
      oldPaymentPlanItemsMap.put(ppi.Id, ppi);
    }
    SObject paymentPlanItemOldVar = new Payment_Plan_Item__c();
    List<Payment_Plan_Item__c> distributedPaymentPlanItems = new List<Payment_Plan_Item__c>();
    List<Payment_Plan_Item__c> ppisForUpdate = new List<Payment_Plan_Item__c>();
    set<Id> unitSaleIds = new Set<Id>();
    set<Id> receivableItemIds = new Set<Id>();
    for (Payment_Plan_Item__c paymentPlanItem : newPaymentPlanItems) {
      paymentPlanItemOldVar = oldPaymentPlanItemsMap.get(paymentPlanItem.Id);
      system.debug(
        'paymentPlanItem.Received_Amount__c : ' +
        paymentPlanItem.Received_Amount__c
      );
      system.debug(
        'paymentPlanItemOldVar : ' +
        paymentPlanItemOldVar.get('Received_Amount__c')
      );
      if (
        // paymentPlanItem.Received_Amount__c > 0 &&
        paymentPlanItem.Sale_Cancel__c == false &&
        paymentPlanItem.Received_Amount__c !=
        paymentPlanItemOldVar.get('Received_Amount__c')
      ) {
        distributedPaymentPlanItems.add(paymentPlanItem);
        unitSaleIds.add(paymentPlanItem.Unit_Sale__c);
        receivableItemIds.add(paymentPlanItem.Receivable_Item__c);
      }
    }
    system.debug(
      'distributedPaymentPlanItems : ' + distributedPaymentPlanItems
    );
    system.debug('ppisForUpdate : ' + ppisForUpdate);
    system.debug('unitSaleIds : ' + unitSaleIds);
    system.debug('receivableItemIds : ' + receivableItemIds);
    map<Id, Unit_Sale__c> unitSaleMap = new Map<Id, Unit_Sale__c>();
    map<Id, Receivable_Item__c> receivableItemmap = new Map<Id, Receivable_Item__c>();
    if (unitSaleIds != null && unitSaleIds.size() > 0) {
      List<Unit_Sale__c> unitSales = [
        SELECT Id, Received__c, Additional_collection__c
        FROM Unit_Sale__c
        WHERE Id IN :unitSaleIds
      ];
      system.debug('unitSales : ' + unitSales);
      List<Receivable_Item__c> receivableItems = [
        SELECT Id, Received_Amount__c
        FROM Receivable_Item__c
        WHERE Id IN :receivableItemIds
      ];
      system.debug('receivableItems : ' + unitSales);
      for (Unit_Sale__c unitSale : unitSales) {
        if (!unitSaleMap.containsKey(unitSale.Id)) {
          unitSaleMap.put(unitSale.Id, unitSale);
        }
      }
      system.debug('unitSaleMap : ' + unitSaleMap);
      for (Receivable_Item__c receivableItem : receivableItems) {
        if (!receivableItemmap.containsKey(receivableItem.Id)) {
          receivableItemmap.put(receivableItem.Id, receivableItem);
        }
      }
    }
    system.debug('receivableItemmap' + receivableItemmap);
    List<Unit_Sale__c> unitSalesForUpdate = new List<Unit_Sale__c>();
    List<Receivable_Item__c> receivableItemsForUpdate = new List<Receivable_Item__c>();
    map<Id, List<Payment_Plan_Item__c>> unitSaleIdPPImap = new Map<Id, List<Payment_Plan_Item__c>>();
    map<Id, List<Payment_Plan_Item__c>> receivableItemIdPPImap = new Map<Id, List<Payment_Plan_Item__c>>();
    if (
      distributedPaymentPlanItems != null &&
      distributedPaymentPlanItems.size() > 0
    ) {
      for (Payment_Plan_Item__c paymentPlanItem : distributedPaymentPlanItems) {
        if (!unitSaleIdPPImap.containsKey(paymentPlanItem.Unit_Sale__c)) {
          unitSaleIdPPImap.put(
            paymentPlanItem.Unit_Sale__c,
            new List<Payment_Plan_Item__c>()
          );
        }
        unitSaleIdPPImap.get(paymentPlanItem.Unit_Sale__c).add(paymentPlanItem);
        system.debug('unitSaleIdPPImap : ' + unitSaleIdPPImap);
        if (
          !receivableItemIdPPImap.containsKey(
            paymentPlanItem.Receivable_Item__c
          )
        ) {
          receivableItemIdPPImap.put(
            paymentPlanItem.Receivable_Item__c,
            new List<Payment_Plan_Item__c>()
          );
        }
        receivableItemIdPPImap.get(paymentPlanItem.Receivable_Item__c)
          .add(paymentPlanItem);
      }
      system.debug('receivableItemIdPPImap : ' + receivableItemIdPPImap);
    }
    List<chargesInput> charges = new List<chargesInput>();
    List<recivableItemInput> receivableItems = new List<recivableItemInput>();
    if (
      unitSaleIdPPImap.KeySet() != null &&
      unitSaleIdPPImap.KeySet().size() > 0
    ) {
      for (Id unitSaleId : unitSaleIdPPImap.KeySet()) {
        chargesInput charge = new chargesInput();
        decimal totalReceivedAmount = 0;
        decimal totalAdditionalCollection = 0;
        List<Payment_Plan_Item__c> ppis = new List<Payment_Plan_Item__c>();
        ppis = unitSaleIdPPImap.get(unitSaleId);
        for (Payment_Plan_Item__c ppi : ppis) {
          paymentPlanItemOldVar = oldPaymentPlanItemsMap.get(ppi.Id);
          Decimal receivedAmountOld = (Decimal) paymentPlanItemOldVar.get(
            'Received_Amount__c'
          );
          Decimal receivedAmountNew = ppi.Received_Amount__c;
          system.debug('receivedAmountNew : ' + receivedAmountNew);
          Decimal difference = receivedAmountNew - receivedAmountOld;
          system.debug('difference : ' + difference);
          system.debug('ppi.Main_item__c :' + ppi.Main_item__c);
          if (ppi.Main_item__c == true) {
            totalReceivedAmount += difference;
            system.debug('ppi.Main_item__c :' + ppi.Main_item__c);
          }
          if (ppi.Main_item__c != true) {
            totalAdditionalCollection += difference;
            system.debug('ppi.Main_item__c :' + ppi.Main_item__c);
          }
        }
        charge.unitSaleId = unitSaleId;
        charge.receivied = totalReceivedAmount;
        charge.additionalCharges = totalAdditionalCollection;
        charges.add(charge);
      }
    }
    system.debug('charges : ' + charges);
    if (
      receivableItemIdPPImap.KeySet() != null &&
      receivableItemIdPPImap.KeySet().size() > 0
    ) {
      for (Id updateReceivableItemId : receivableItemIdPPImap.KeySet()) {
        recivableItemInput receivableItem = new recivableItemInput();
        decimal receiviedAmountTotal = 0;
        List<Payment_Plan_Item__c> ppis = new List<Payment_Plan_Item__c>();
        ppis = receivableItemIdPPImap.get(updateReceivableItemId);
        for (Payment_Plan_Item__c ppi : ppis) {
          paymentPlanItemOldVar = oldPaymentPlanItemsMap.get(ppi.Id);
          Decimal receivedAmountOld = (Decimal) paymentPlanItemOldVar.get(
            'Received_Amount__c'
          );
          Decimal receivedAmountNew = ppi.Received_Amount__c;
          Decimal difference = receivedAmountNew - receivedAmountOld;
          receiviedAmountTotal += difference;
        }
        receivableItem.receivableItemId = updateReceivableItemId;
        receivableItem.receivedAmount = receiviedAmountTotal;
        receivableItems.add(receivableItem);
      }
    }
    for (chargesInput charge : charges) {
      Unit_Sale__c unitSaleUpdate = new Unit_Sale__c();
      unitSaleUpdate.Id = charge.unitSaleId;
      system.debug('unitSaleUpdate.Id : ' + unitSaleUpdate.Id);
      unitSaleUpdate.Received__c =
        unitSaleMap.get(charge.unitSaleId).Received__c + charge.receivied;
      system.debug(
        'unitSaleUpdate.Received__c : ' + unitSaleUpdate.Received__c
      );
      unitSaleUpdate.Additional_collection__c =
        unitSaleMap.get(charge.unitSaleId).Additional_collection__c +
        charge.additionalCharges;
      system.debug(
        'unitSaleUpdate.Additional_collection__c : ' +
        unitSaleUpdate.Additional_collection__c
      );
      unitSalesForUpdate.add(unitSaleUpdate);
    }
    for (recivableItemInput receivableItem : receivableItems) {
      Receivable_Item__c receivableItemUpdate = new Receivable_Item__c();
      receivableItemUpdate.Id = receivableItem.receivableItemId;
      receivableItemUpdate.Received_Amount__c =
        receivableItemmap.get(receivableItem.receivableItemId)
          .Received_Amount__c + receivableItem.receivedAmount;
      receivableItemsForUpdate.add(receivableItemUpdate);
    }
    SavePoint sp = Database.setSavePoint();
    ppisForUpdate = ppiStatusChange(distributedPaymentPlanItems);
    try {
      update unitSalesForUpdate;
      update receivableItemsForUpdate;
      update ppisForUpdate;
    } catch (Exception e) {
      Database.rollback(sp);
      throw e;
    }
  }

  private static List<Payment_Plan_Item__c> ppiStatusChange(
    List<Payment_Plan_Item__c> distributedPaymentPlanItems
  ) {
    system.debug('Inside paymentPlanItemTriggerHelper.ppiStatusChange');
    List<Payment_Plan_Item__c> ppisForUpdate = new List<Payment_Plan_Item__c>();
    List<Payment_Plan_Item__c> receivedppis = new List<Payment_Plan_Item__c>();
    List<Payment_Plan_Item__c> partiallyReceivedppis = new List<Payment_Plan_Item__c>();
    List<Payment_Plan_Item__c> invoicedppis = new List<Payment_Plan_Item__c>();
    for (Payment_Plan_Item__c ppi : distributedPaymentPlanItems) {
      if (ppi.Amount__c == ppi.Received_Amount__c) {
        receivedppis.add(ppi);
      }
      if (
        ppi.Amount__c != ppi.Received_Amount__c &&
        ppi.Status__c != 'Partially Received'
      ) {
        partiallyReceivedppis.add(ppi);
      }
      if (ppi.Received_Amount__c == 0) {
        invoicedppis.add(ppi);
      }
    }
    if (receivedppis != null && receivedppis.size() > 0) {
      for (Payment_Plan_Item__c ppi : receivedppis) {
        Payment_Plan_Item__c fullyReceivedPPI = new Payment_Plan_Item__c();
        fullyReceivedPPI.Id = ppi.Id;
        fullyReceivedPPI.Payment_Completed__c = 'Yes';
        fullyReceivedPPI.Payment_Received__c = 'Yes';
        fullyReceivedPPI.Status__c = 'Received';
        fullyReceivedPPI.Payment_Completed_Date__c = system.Today();
        ppisForUpdate.add(fullyReceivedPPI);
      }
    }
    if (partiallyReceivedppis != null && partiallyReceivedppis.size() > 0) {
      for (Payment_Plan_Item__c ppi : partiallyReceivedppis) {
        Payment_Plan_Item__c partiallyReceivedPPI = new Payment_Plan_Item__c();
        partiallyReceivedPPI.Payment_Completed__c = 'No';
        partiallyReceivedPPI.Payment_Received__c = 'No';
        partiallyReceivedPPI.Id = ppi.Id;
        partiallyReceivedPPI.Status__c = 'Partially Received';
        partiallyReceivedPPI.Payment_Completed_Date__c = null;
        ppisForUpdate.add(partiallyReceivedPPI);
      }
    }
    if (invoicedppis != null && invoicedppis.size() > 0) {
      for (Payment_Plan_Item__c ppi : invoicedppis) {
        Payment_Plan_Item__c invoicedPPI = new Payment_Plan_Item__c();
        invoicedPPI.Payment_Completed__c = 'No';
        invoicedPPI.Payment_Received__c = 'No';
        invoicedPPI.Id = ppi.Id;
        invoicedPPI.Status__c = 'Invoiced';
        invoicedPPI.Payment_Completed_Date__c = null;
        ppisForUpdate.add(invoicedPPI);
      }
    }
    return ppisForUpdate;
  }
}