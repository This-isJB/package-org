/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-08-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class OpportunityTriggerPassRelatedRecords implements TriggerAction.AfterInsert {
    public void afterInsert(List<Opportunity> newOpportunity) {
        List<Opportunity> opportunitiesForUpdate = new List<Opportunity>();
        for (Opportunity opp : newOpportunity) {
            Opportunity oppToUpdate = new Opportunity(Id = opp.Id, Originating_Lead__c = opp.Lead_Id__c);
            opportunitiesForUpdate.add(oppToUpdate);
        }

        List<Unit_Preference__c> unitPrefForUpdate = new List<Unit_Preference__c>();
        List<Broker_Accounts__c> broAccForUpdate = new List<Broker_Accounts__c>();
        List<Broker_Contact__c> broConForUpdate = new List<Broker_Contact__c>();
        Set<String> leadIds = new Set<String>();
        Map<Id, Id> opportunityMap = new Map<Id, Id>();

        for (Opportunity opp : newOpportunity) {
            if (opp.Lead_Id__c != null) {
                leadIds.add(opp.Lead_Id__c);
                opportunityMap.put(opp.Lead_Id__c, opp.Id);
            }
        }

        List<Unit_Preference__c> unitPreferences = [
            SELECT Id, Lead__c
            FROM Unit_Preference__c
            WHERE Lead__c IN :leadIds
            WITH USER_MODE
        ];
        List<Broker_Accounts__c> brokerAccounts = [
            SELECT Id, Lead__c
            FROM Broker_Accounts__c
            WHERE Lead__c IN :leadIds
            WITH USER_MODE
        ];
        List<Broker_Contact__c> brokerContacts = [
            SELECT Id, Lead__c
            FROM Broker_Contact__c
            WHERE Lead__c IN :leadIds
            WITH USER_MODE
        ];

        Map<Id, Set<Unit_Preference__c>> unitPreferencesMap = new Map<Id, Set<Unit_Preference__c>>();
        Map<Id, Set<Unit_Preference__c>> unitPreferencesIdMap = new Map<Id, Set<Unit_Preference__c>>();
        Map<Id, Set<Broker_Accounts__c>> brokerAccountMap = new Map<Id, Set<Broker_Accounts__c>>();
        Map<Id, Set<Broker_Accounts__c>> brokerAccountIdMap = new Map<Id, Set<Broker_Accounts__c>>();
        Map<Id, Set<Broker_Contact__c>> brokerContactMap = new Map<Id, Set<Broker_Contact__c>>();
        Map<Id, Set<Broker_Contact__c>> brokerContactIdMap = new Map<Id, Set<Broker_Contact__c>>();

        if (unitPreferences != null && unitPreferences.size() > 0) {
            for (Unit_Preference__c unitPref : unitPreferences) {
                if (!unitPreferencesIdMap.containsKey(unitPref.Lead__c)) {
                    unitPreferencesIdMap.put(unitPref.Lead__c, new Set<Unit_Preference__c>());
                }
                unitPreferencesIdMap.get(unitPref.Lead__c).add(unitPref);
            }
        }

        if (brokerAccounts != null && brokerAccounts.size() > 0) {
            for (Broker_Accounts__c broacc : brokerAccounts) {
                if (!brokerAccountIdMap.containsKey(broacc.Lead__c)) {
                    brokerAccountIdMap.put(broacc.Lead__c, new Set<Broker_Accounts__c>());
                }
                brokerAccountIdMap.get(broacc.Lead__c).add(broacc);
            }
        }

        if (brokerContacts != null && brokerContacts.size() > 0) {
            for (Broker_Contact__c brocon : brokerContacts) {
                if (!brokerContactIdMap.containsKey(brocon.Lead__c)) {
                    brokerContactIdMap.put(brocon.Lead__c, new Set<Broker_Contact__c>());
                }
                brokerContactIdMap.get(brocon.Lead__c).add(brocon);
            }
        }

        for (Id leadId : opportunityMap.keySet()) {
            Id oppId = opportunityMap.get(leadId);
            if (unitPreferencesIdMap.containsKey(leadId)) {
                unitPreferencesMap.put(oppId, unitPreferencesIdMap.get(leadId));
            }
            if (brokerAccountIdMap.containsKey(leadId)) {
                brokerAccountMap.put(oppId, brokerAccountIdMap.get(leadId));
            }
            if (brokerContactIdMap.containsKey(leadId)) {
                brokerContactMap.put(oppId, brokerContactIdMap.get(leadId));
            }
        }

        for (Set<Unit_Preference__c> unitPrefs : unitPreferencesMap.values()) {
            for (Unit_Preference__c unitPref : unitPrefs) {
                unitPref.Opportunity__c = opportunityMap.get(unitPref.Lead__c);
                unitPrefForUpdate.add(unitPref);
            }
        }

        for (Set<Broker_Accounts__c> brokerAccs : brokerAccountMap.values()) {
            for (Broker_Accounts__c broAcc : brokerAccs) {
                broAcc.Opportunity__c = opportunityMap.get(broAcc.Lead__c);
                broAccForUpdate.add(broAcc);
            }
        }

        for (Set<Broker_Contact__c> brokerCons : brokerContactMap.values()) {
            for (Broker_Contact__c broCon : brokerCons) {
                broCon.Opportunity__c = opportunityMap.get(broCon.Lead__c);
                broConForUpdate.add(broCon);
            }
        }

        if (!unitPrefForUpdate.isEmpty()) {
            // database.update(unitPrefForUpdate, AccessLevel.USER_MODE);
            update unitPrefForUpdate;
        }
        if (!broAccForUpdate.isEmpty()) {
            // database.update(broAccForUpdate, AccessLevel.USER_MODE);
            update broAccForUpdate;
        }
        if (!broConForUpdate.isEmpty()) {
            // database.update(broConForUpdate, AccessLevel.USER_MODE);
            update broConForUpdate;
        }
        if (!opportunitiesForUpdate.isEmpty()) {
            update opportunitiesForUpdate;
        }
    }
}