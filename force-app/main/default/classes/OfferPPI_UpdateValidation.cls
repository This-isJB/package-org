/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 08-22-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class OfferPPI_UpdateValidation implements TriggerAction.BeforeUpdate{
  public void beforeUpdate(List<Offer_Payment_Plan_Item__c> newOfferPaymentPlanItems,List<Offer_Payment_Plan_Item__c> oldOfferPaymentPlanItems) {
    system.debug('Inside offerPaymentPlanItemUpdate method');
    for (
      Offer_Payment_Plan_Item__c offerPaymentPlanItem : newOfferPaymentPlanItems
    ) {
      if (offerPaymentPlanItem.Percentage__c > 100) {
        offerPaymentPlanItem.addError(
          'Offer payment plan item percentage exceeds 100%'
        );
      }
    }
    Set<Id> offerPaymentPlanItemIds = new Set<Id>();
    Set<Id> offerItemIds = new Set<Id>();
    set<Offer_Payment_Plan_Item__c> offerPPI = new Set<Offer_Payment_Plan_Item__c>();
    for (Integer i = 0; i < newOfferPaymentPlanItems.size(); i++) {
      Offer_Payment_Plan_Item__c newItem = newOfferPaymentPlanItems[i];
      Offer_Payment_Plan_Item__c oldItem = oldOfferPaymentPlanItems[i];
      if (newItem.Percentage__c != oldItem.Percentage__c) {
        offerPaymentPlanItemIds.add(newItem.Id);
        offerItemIds.add(newItem.Offer_Item__c);
        offerPPI.add(newItem);
      }
    }
    system.debug('offerItemIds' + offerItemIds);
    system.debug('offerPaymentPlanItemIds' + offerPaymentPlanItemIds);
    system.debug('offerPPI' + offerPPI);
    List<Offer_Payment_Plan_Item__c> offerppis = [
      SELECT Id, Percentage__c, Offer_Item__c
      FROM Offer_Payment_Plan_Item__c
      WHERE
        Offer_Item__c IN :offerItemIds
        AND Id NOT IN :offerPaymentPlanItemIds
    ];
    system.debug('offerppis' + offerppis);
    Map<Id, Set<Offer_Payment_Plan_Item__c>> offerItemToPPIsMap = new Map<Id, Set<Offer_Payment_Plan_Item__c>>();
    for (Offer_Payment_Plan_Item__c newItem : offerPPI) {
      if (!offerItemToPPIsMap.containsKey(newItem.Offer_Item__c)) {
        offerItemToPPIsMap.put(
          newItem.Offer_Item__c,
          new Set<Offer_Payment_Plan_Item__c>()
        );
      }
      offerItemToPPIsMap.get(newItem.Offer_Item__c).add(newItem);
    }
    // Add existing items to the map
    for (Offer_Payment_Plan_Item__c existingItem : offerppis) {
      if (!offerItemToPPIsMap.containsKey(existingItem.Offer_Item__c)) {
        offerItemToPPIsMap.put(
          existingItem.Offer_Item__c,
          new Set<Offer_Payment_Plan_Item__c>()
        );
      }
      offerItemToPPIsMap.get(existingItem.Offer_Item__c).add(existingItem);
    }
    for (Id offerItemId : offerItemToPPIsMap.keySet()) {
      Set<Offer_Payment_Plan_Item__c> ppiSet = offerItemToPPIsMap.get(
        offerItemId
      );
      system.debug('Offer_Item__c: ' + offerItemId + ' => ' + ppiSet);
    }
    for (Id offerItemId : offerItemToPPIsMap.keySet()) {
      Decimal totalPercentage = 0;
      for (
        Offer_Payment_Plan_Item__c offPPI : offerItemToPPIsMap.get(offerItemId)
      ) {
        totalPercentage += offPPI.Percentage__c;
        if (totalPercentage > 100) {
          offPPI.addError('The total percentage exceeds 100%');
          continue;
        }
      }
    }
  }
}