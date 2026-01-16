/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-28-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class BrokerPayoutItemTriggerDefaultValues implements TriggerAction.AfterInsert{
  public void afterInsert(
    List<Broker_Payout_Item__c> newBrokerPayoutItems
  ) {
    try {
      set<Id> brokerPayoutIDList = new Set<Id>();
      for (Broker_Payout_Item__c brokerPayoutItem : newBrokerPayoutItems) {
        if (brokerPayoutItem.Broker_Payout__c != null) {
          brokerPayoutIDList.add(brokerPayoutItem.Broker_Payout__c);
        }
      }
      if (!brokerPayoutIDList.isEmpty()) {
        list<Broker_Payout__c> BrokerPayouts = [
          SELECT Id, Broker_Company__c, Broker_Individual__c, Unit_Sale__c
          FROM Broker_Payout__c
          WHERE Id IN :brokerPayoutIDList
        ];
        Map<Broker_Payout__c, list<Broker_Payout_Item__c>> brokerPayoutMap = new Map<Broker_Payout__c, list<Broker_Payout_Item__c>>();
        for (Broker_Payout__c BrokerPayout : BrokerPayouts) {
          list<Broker_Payout_Item__c> BrokerPayoutItems = new List<Broker_Payout_Item__c>();
          for (
            Broker_Payout_Item__c newBrokerPayoutItem : newBrokerPayoutItems
          ) {
            if (BrokerPayout.Id == newBrokerPayoutItem.Broker_Payout__c) {
              BrokerPayoutItems.add(newBrokerPayoutItem);
            }
          }
          brokerPayoutMap.put(BrokerPayout, BrokerPayoutItems);
        }
        list<Broker_Payout_Item__c> BrokerPayoutItemsForUpdate = new List<Broker_Payout_Item__c>();
        for (Broker_Payout__c brokerPayout : brokerPayoutMap.keySet()) {
          Id brokerCompany = brokerPayout.Broker_Company__c;
          Id brokerContact = brokerPayout.Broker_Individual__c;
          Id unitSale = brokerPayout.Unit_Sale__c;
          for (
            Broker_Payout_Item__c newBrokerPayoutItem : brokerPayoutMap.get(
              brokerPayout
            )
          ) {
            Broker_Payout_Item__c BrokerPayoutItemForUpdate = new Broker_Payout_Item__c(
              Id = newBrokerPayoutItem.Id,
              Broker_Company_payoutItem__c = brokerCompany,
              Broker_Contact_payoutItem__c = brokerContact,
              Unit_Sale__c = unitSale
            );
            BrokerPayoutItemsForUpdate.add(BrokerPayoutItemForUpdate);
          }
        }
        update BrokerPayoutItemsForUpdate;
      }
    } catch (QueryException e) {
      system.debug('Query Exception : ' + e.getMessage());
    } catch (DmlException e) {
      system.debug('DML Exception : ' + e.getMessage());
    } catch (Exception e) {
      system.debug('Exception : ' + e.getMessage());
    }
  }
}