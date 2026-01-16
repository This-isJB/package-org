/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-28-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class BrokerPayoutItemUpdateValidation implements TriggerAction.BeforeUpdate{
  public void beforeUpdate(
    List<Broker_Payout_Item__c> newBrokerPayoutItems,
    List<Broker_Payout_Item__c> oldBrokerPayoutItems
  ) {
    try {
      system.debug('Inside beforeBrokerPayoutItemUpdate method');
      // Calculate total percentage from new values
      for (Broker_Payout_Item__c brokerPayoutItem : newBrokerPayoutItems) {
        if (brokerPayoutItem.Payout__c > 100) {
          brokerPayoutItem.addError(
            'Broker Payout item percentage exceeds 100%'
          );
        }
        Set<Id> brokerPayoutItemIdsIds = new Set<Id>();
        Set<Id> brokerPayoutIds = new Set<Id>();
        Set<Broker_Payout_Item__c> brokerPI = new Set<Broker_Payout_Item__c>();
        for (Integer i = 0; i < newBrokerPayoutItems.size(); i++) {
          Broker_Payout_Item__c newItem = newBrokerPayoutItems[i];
          Broker_Payout_Item__c oldItem = oldBrokerPayoutItems[i];
          if (newItem.Payout__c != oldItem.Payout__c) {
            brokerPayoutItemIdsIds.add(newItem.Id);
            brokerPayoutIds.add(newItem.Broker_Payout__c);
            brokerPI.add(newItem);
          }
        }
        system.debug('brokerPayoutIds' + brokerPayoutIds);
        system.debug('brokerPayoutItemIdsIds' + brokerPayoutItemIdsIds);
        system.debug('brokerPI' + brokerPI);
        List<Broker_Payout_Item__c> brokerpis = [
          SELECT Id, Payout__c, Broker_Payout__c
          FROM Broker_Payout_Item__c
          WHERE
            Broker_Payout__c IN :brokerPayoutIds
            AND Id NOT IN :brokerPayoutItemIdsIds
        ];
        System.debug('brokerpis' + brokerpis);
        Map<Id, Set<Broker_Payout_Item__c>> brokerPIsToMap = new Map<Id, Set<Broker_Payout_Item__c>>();
        // Add new items to the map
        for (Broker_Payout_Item__c newItem : brokerPI) {
          if (!brokerPIsToMap.containsKey(newItem.Broker_Payout__c)) {
            brokerPIsToMap.put(
              newItem.Broker_Payout__c,
              new Set<Broker_Payout_Item__c>()
            );
          }
          brokerPIsToMap.get(newItem.Broker_Payout__c).add(newItem);
        }
        // Add existing items to the map
        for (Broker_Payout_Item__c existingItem : brokerpis) {
          if (!brokerPIsToMap.containsKey(existingItem.Broker_Payout__c)) {
            brokerPIsToMap.put(
              existingItem.Broker_Payout__c,
              new Set<Broker_Payout_Item__c>()
            );
          }
          brokerPIsToMap.get(existingItem.Broker_Payout__c).add(existingItem);
        }
        // Debugging
        List<Broker_Payout_Item__c> recordsWithErrors = new List<Broker_Payout_Item__c>();
        for (Id brokerPayoutId : brokerPIsToMap.keySet()) {
          Set<Broker_Payout_Item__c> bpiSet = brokerPIsToMap.get(
            brokerPayoutId
          );
          system.debug('Broker_Payout__c: ' + brokerPayoutId + ' => ' + bpiSet);
        }
        for (Id brokerPayoutId : brokerPIsToMap.keySet()) {
          Decimal totalPercentage = 0;
          for (
            Broker_Payout_Item__c bpPI : brokerPIsToMap.get(brokerPayoutId)
          ) {
            totalPercentage += bpPI.Payout__c;
            if (totalPercentage > 100) {
              recordsWithErrors.add(bpPI);
            }
          }
        }
        // Add errors outside of the loop
        if (!recordsWithErrors.isEmpty()) {
          for (Broker_Payout_Item__c record : recordsWithErrors) {
            record.Payout__c.addError('The total percentage exceeds 100%');
          }
        }
      }
    } catch (QueryException e) {
      system.debug('Query Exception : ' + e.getMessage());
    } catch (Exception e) {
      system.debug('Exception : ' + e.getMessage());
    }
  }
}