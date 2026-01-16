/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-22-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class OfferPPI_TriggerCreatedOfferItemUpdate implements TriggerAction.AfterInsert{
    public void afterInsert(
    List<Offer_Payment_Plan_Item__c> newOfferPaymentPlanItems
  ) {
    system.debug(
      'Inside offerPaymentPlanItemtriggerHelper.OfferPaymentPlanItemCreated'
    );
    Set<Id> offerItemIds = new Set<Id>();
    map<Id, List<decimal>> offerItemAmountsMap = new Map<Id, List<decimal>>();
    List<Offer_Payment_Plan_Item__c> updatedOfferPaymentPlanItems = new List<Offer_Payment_Plan_Item__c>();
    for (
      Offer_Payment_Plan_Item__c offerPaymentPlanItem : newOfferPaymentPlanItems
    ) {
      if (offerPaymentPlanItem.Validation__c != true) {
        updatedOfferPaymentPlanItems.add(offerPaymentPlanItem);
      }
    }
    for (
      Offer_Payment_Plan_Item__c offerPaymentPlanItem : updatedOfferPaymentPlanItems
    ) {
      offerItemIds.add(offerPaymentPlanItem.Offer_Item__c);
      if (
        !offerItemAmountsMap.containsKey(offerPaymentPlanItem.Offer_Item__c)
      ) {
        offerItemAmountsMap.put(
          offerPaymentPlanItem.Offer_Item__c,
          new List<decimal>()
        );
      }
      offerItemAmountsMap.get(offerPaymentPlanItem.Offer_Item__c)
        .add(offerPaymentPlanItem.Amount__c);
    }
    map<Id, decimal> offerItemAmountMap = new Map<Id, decimal>();
    for (Id offerItemId : offerItemAmountsMap.keySet()) {
      decimal totalAmount = 0;
      List<decimal> amounts = new List<decimal>();
      amounts = offerItemAmountsMap.get(offerItemId);
      for (decimal amount : amounts) {
        totalAmount += amount;
      }
      if (!offerItemAmountMap.containsKey(offerItemId)) {
        offerItemAmountMap.put(offerItemId, totalAmount);
      }
    }
    List<Offer_Item__c> offerItems = [
      SELECT Id, Distributed_Amount__c
      FROM Offer_Item__c
      WHERE ID IN :offerItemIds
    ];
    Map<Id, Offer_Item__c> offerItemMap = new Map<Id, Offer_Item__c>();
    for (Offer_Item__c offerItem : offerItems) {
      if (!offerItemMap.containsKey(offerItem.Id)) {
        offerItemMap.put(offerItem.Id, offerItem);
      }
    }
    List<Offer_Item__c> updateOfferItem = new List<Offer_Item__c>();
    for (Id offerItemId : offerItemAmountMap.keySet()) {
      Offer_Item__c offerItem = new Offer_Item__c();
      offerItem.Id = offerItemId;
      offerItem.Distributed_Amount__c =
        offerItemMap.get(offerItemId).Distributed_Amount__c +
        offerItemAmountMap.get(offerItemId);
      updateOfferItem.add(offerItem);
    }
    update updateOfferItem;
  }
}