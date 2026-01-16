/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-28-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class BrokerPayoutItemTriggerCreateValidation implements TriggerAction.BeforeInsert {
  public void beforeInsert(
    List<Broker_Payout_Item__c> newBrokerPayoutItems
  ) {
    try {
      Date today = Date.today();
      for (Broker_Payout_Item__c brokerPayoutItem : newBrokerPayoutItems) {
        if (brokerPayoutItem.Payout__c > 100) {
          brokerPayoutItem.Payout__c.addError(
            'The total percentage exceeds 100%'
          );
        }
        if (brokerPayoutItem.Payout_Date__c < today) {
          brokerPayoutItem.Payout__c.addError(
            'Please enter a valid date.'
          );
        }
      }
      Set<Id> brokerPayoutItemIds = new Set<Id>();
      for (Broker_Payout_Item__c brokerPayoutItem : newBrokerPayoutItems) {
        brokerPayoutItemIds.add(brokerPayoutItem.Broker_Payout__c);
      }
      Map<Id, Decimal> brokerPayoutItemTotalPercentage = new Map<Id, Decimal>();
      if (!brokerPayoutItemIds.isEmpty()) {
        for (AggregateResult result : [
          SELECT Broker_Payout__c, SUM(Payout__c) totalPercentage
          FROM Broker_Payout_Item__c
          WHERE Broker_Payout__c IN :brokerPayoutItemIds
          WITH USER_MODE
          GROUP BY Broker_Payout__c
        ]) {
          brokerPayoutItemTotalPercentage.put(
            (Id) result.get('Broker_Payout__c'),
            (Decimal) result.get('totalPercentage')
          );
        }
      }
      for (Broker_Payout_Item__c brokerPayoutItem : newBrokerPayoutItems) {
        Decimal existingTotalPercentage = brokerPayoutItemTotalPercentage.containsKey(
            brokerPayoutItem.Broker_Payout__c
          )
          ? brokerPayoutItemTotalPercentage.get(
              brokerPayoutItem.Broker_Payout__c
            )
          : 0;
        if (existingTotalPercentage + brokerPayoutItem.Payout__c > 100) {
          brokerPayoutItem.addError('Total percentage exceeds 100%');
        }
      }
    } catch (QueryException e) {
      System.debug('Query Exception: ' + e.getMessage());
    } catch (Exception e) {
      System.debug('An exception occurred: ' + e.getMessage());
    }
  }
}