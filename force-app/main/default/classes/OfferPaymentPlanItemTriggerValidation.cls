/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 08-22-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class OfferPaymentPlanItemTriggerValidation implements TriggerAction.BeforeInsert {
  public void beforeInsert(
    List<Offer_Payment_Plan_Item__c> newOfferPaymentPlanItems
  ) {
    Set<Id> offerItemIds = new Set<Id>();
    Set<Id> offerPaymentItemMasterIds = new Set<Id>();
    for (Offer_Payment_Plan_Item__c item : newOfferPaymentPlanItems) {
      if (!item.Validation__c) {
        offerItemIds.add(item.Offer_Item__c);
        offerPaymentItemMasterIds.add(item.Payment_Item_Master__c);
      }
    }
    map<Id, String> paymentItemMasterIdNameMap = new Map<Id, String>();
    system.debug('offerItemIds : ' + offerItemIds);
    Map<Id, Offer_Item__c> offerItems = new Map<Id, Offer_Item__c>(
      [
        SELECT Id, Amount__c, Distribution_Completed__c, Distributed_Amount__c
        FROM Offer_Item__c
        WHERE Id IN :offerItemIds
      ]
    );
    system.debug(offerItems);
    for (Offer_Payment_Plan_Item__c item : newOfferPaymentPlanItems) {
      if (!item.Validation__c) {
        Offer_Item__c relatedOfferItem = offerItems.get(item.Offer_Item__c);
        if (
          item.Offer_Item_Amount__c <
          (relatedOfferItem.Distributed_Amount__c + item.Amount__c)
        ) {
          item.addError('Custom Error Message: Amount is not valid.');
        }
      }
    }
    if (
      offerPaymentItemMasterIds != null &&
      offerPaymentItemMasterIds.size() > 0
    ) {
      List<Payment_Item_Master__c> paymentItemMasters = [
        SELECT Id, Name
        FROM Payment_Item_Master__c
        WHERE Id IN :offerPaymentItemMasterIds
      ];
      for (Payment_Item_Master__c paymentItemMaster : paymentItemMasters) {
        if (!paymentItemMasterIdNameMap.containsKey(paymentItemMaster.Id)) {
          paymentItemMasterIdNameMap.put(
            paymentItemMaster.Id,
            paymentItemMaster.Name
          );
        }
      }
      for (Offer_Payment_Plan_Item__c item : newOfferPaymentPlanItems) {
        if (item.Name__c == null) {
          item.Name__c = paymentItemMasterIdNameMap.get(
            item.Payment_Item_Master__c
          );
        }
      }
    }
  }
}