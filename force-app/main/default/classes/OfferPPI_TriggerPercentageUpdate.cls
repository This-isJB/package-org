/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 08-22-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class OfferPPI_TriggerPercentageUpdate implements TriggerAction.AfterUpdate {
  public void afterUpdate(
    List<Offer_Payment_Plan_Item__c> newOfferPaymentPlanItems,
    List<Offer_Payment_Plan_Item__c> oldOfferPaymentPlanItems
  ) {
    Map<Id, Offer_Payment_Plan_Item__c> oldOfferPaymentPlanItemsMap = new Map<Id, Offer_Payment_Plan_Item__c>();
    for (
      Offer_Payment_Plan_Item__c offerPaymentPlanItem : oldOfferPaymentPlanItems
    ) {
      oldOfferPaymentPlanItemsMap.put(
        offerPaymentPlanItem.Id,
        offerPaymentPlanItem
      );
    }
    SObject OldOfferPaymentPlanItemVar = new Offer_Payment_Plan_Item__c();
    List<Offer_Payment_Plan_Item__c> updatedOfferPPIS = new List<Offer_Payment_Plan_Item__c>();
    List<Id> offerItemIds = new List<Id>();
    for (
      Offer_Payment_Plan_Item__c offerPaymentPlanItem : newOfferPaymentPlanItems
    ) {
      OldOfferPaymentPlanItemVar = oldOfferPaymentPlanItemsMap.get(
        offerPaymentPlanItem.Id
      );
      if (
        offerPaymentPlanItem.Percentage__c !=
        OldOfferPaymentPlanItemVar.get('Percentage__c') &&
        offerPaymentPlanItem.Percentage_Formula__c ==
        OldOfferPaymentPlanItemVar.get('Percentage_Formula__c')
      ) {
        updatedOfferPPIS.add(offerPaymentPlanItem);
        offerItemIds.add(offerPaymentPlanItem.Offer_Item__c);
      }
    }
    if (updatedOfferPPIS != null && updatedOfferPPIS.size() > 0) {
      map<Id, Offer_Item__c> offerItemMap = new Map<Id, Offer_Item__c>();
      if (offerItemIds != null && offerItemIds.size() > 0) {
        List<Offer_Item__c> offerItems = [
          SELECT
            Id,
            Amount_Excluding_Tax__c,
            Distributed_Amount__c,
            Tax_Value__c,
            Amount__c
          FROM Offer_Item__c
          WHERE Id IN :offerItemIds
        ];
        for (Offer_Item__c offerItem : offerItems) {
          if (!offerItemMap.containsKey(offerItem.Id)) {
            offerItemMap.put(offerItem.Id, offerItem);
          }
        }
      }
      List<Offer_Payment_Plan_Item__c> offerPPISFORUpdate = new List<Offer_Payment_Plan_Item__c>();
      for (Offer_Payment_Plan_Item__c offerPaymentPlanItem : updatedOfferPPIS) {
        Offer_Payment_Plan_Item__c updatedOfferPaymentPlanItem = new Offer_Payment_Plan_Item__c();
        updatedOfferPaymentPlanItem.Id = offerPaymentPlanItem.Id;
        updatedOfferPaymentPlanItem.Amount_Excl_Tax__c = ((offerItemMap.get(
              offerPaymentPlanItem.Offer_Item__c
            )
            .Amount_Excluding_Tax__c) *
          (offerPaymentPlanItem.Percentage__c / 100))
          .setScale(2);
        updatedOfferPaymentPlanItem.Amount__c = (((offerItemMap.get(
              offerPaymentPlanItem.Offer_Item__c
            )
            .Amount__c) * (offerPaymentPlanItem.Percentage__c / 100)))
          .setScale(2);
        updatedOfferPaymentPlanItem.Tax_Amount__c = (((offerItemMap.get(
              offerPaymentPlanItem.Offer_Item__c
            )
            .Tax_Value__c) * (offerPaymentPlanItem.Percentage__c / 100)))
          .setScale(2);
        offerPPISFORUpdate.add(updatedOfferPaymentPlanItem);
      }
      map<Id, List<decimal>> offerItemIdDifferenceMap = new Map<Id, List<decimal>>();
      for (
        Offer_Payment_Plan_Item__c offerPaymentPlanItem : offerPPISFORUpdate
      ) {
        OldOfferPaymentPlanItemVar = oldOfferPaymentPlanItemsMap.get(
          offerPaymentPlanItem.Id
        );
        decimal oldAmount = (decimal) OldOfferPaymentPlanItemVar.get(
          'Amount__c'
        );
        decimal difference = offerPaymentPlanItem.Amount__c - oldAmount;
        Id offerItemId = (Id) OldOfferPaymentPlanItemVar.get('Offer_Item__c');
        if (!offerItemIdDifferenceMap.containsKey(offerItemId)) {
          offerItemIdDifferenceMap.put(offerItemId, new List<decimal>());
        }
        offerItemIdDifferenceMap.get(offerItemId).add(difference);
      }
      List<Offer_Item__c> offerItemsForUpdate = new List<Offer_Item__c>();
      for (Id offerItemId : offerItemIdDifferenceMap.keySet()) {
        List<decimal> differenceList = new List<decimal>();
        differenceList = offerItemIdDifferenceMap.get(offerItemId);
        decimal totalDifference = 0;
        for (decimal difference : differenceList) {
          totalDifference += difference;
        }
        Offer_Item__c updateOfferItem = new Offer_Item__c();
        updateOfferItem.Id = offerItemId;
        updateOfferItem.Distributed_Amount__c =
          offerItemMap.get(offerItemId).Distributed_Amount__c + totalDifference;
        offerItemsForUpdate.add(updateOfferItem);
      }
      SavePoint sp = Database.setSavePoint();
      try {
        update offerPPISFORUpdate;
        update offerItemsForUpdate;
      } catch (Exception e) {
        Database.rollback(sp);
        throw e;
      }
    }
  }
}