/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 09-09-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class OfferPPI_TriggerBeforeDelete implements TriggerAction.BeforeDelete {
  public void beforeDelete(
    List<Offer_Payment_Plan_Item__c> oldOfferPaymentPlanItems
  ) {
      Map<Id, Decimal> offerItemAmountMap = new Map<Id, Decimal>();
      for (Offer_Payment_Plan_Item__c offerPPI : oldOfferPaymentPlanItems) {
        Decimal amount = offerPPI.Amount__c;
        Id offerItemId = offerPPI.Offer_Item__c;
        // Update the map with the sum of amounts for each Offer_Item__c
        if (offerItemAmountMap.containsKey(offerItemId)) {
          offerItemAmountMap.put(
            offerItemId,
            offerItemAmountMap.get(offerItemId) + amount
          );
        } else {
          offerItemAmountMap.put(offerItemId, amount);
        }
      }
      List<Id> offerItemIds = new List<Id>(offerItemAmountMap.keySet());
      List<Offer_Item__c> offerItems = [
        SELECT Id, Distributed_Amount__c
        FROM Offer_Item__c
        WHERE Id IN :offerItemIds
      ];
      Map<Id, Decimal> offerItemDistributedAmountMap = mapOfferItem(offerItems);
      updateOfferItemOfferPPIDeleted(
        offerItemAmountMap,
        offerItemDistributedAmountMap
      );
  }

  private Map<Id, Decimal> mapOfferItem(List<Offer_Item__c> offerItems) {
    Map<Id, Decimal> offerItemDistributedAmountMap = new Map<Id, Decimal>();
      for (Offer_Item__c offerItem : offerItems) {
        offerItemDistributedAmountMap.put(
          offerItem.Id,
          offerItem.Distributed_Amount__c
        );
      }
    return offerItemDistributedAmountMap;
  }

  private static void updateOfferItemOfferPPIDeleted(
    Map<Id, Decimal> offerItemAmountMap,
    Map<Id, Decimal> offerItemDistributedAmountMap
  ) {
      list<Offer_Item__c> offerItemsForUpdate = new List<Offer_Item__c>();
      for (Id key : offerItemAmountMap.keySet()) {
        Decimal distributedAmount = offerItemDistributedAmountMap.get(key);
        Decimal amountToDeduct = offerItemAmountMap.get(key);
        Decimal newDistributedAmount = distributedAmount - amountToDeduct;

        Offer_Item__c offerItem = new Offer_Item__c(
          Id = key,
          Distributed_Amount__c = newDistributedAmount
        );
        offerItemsForUpdate.add(offerItem);
      }
      update offerItemsForUpdate;
  }
}