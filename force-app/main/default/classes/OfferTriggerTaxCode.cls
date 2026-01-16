/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-22-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class OfferTriggerTaxCode implements TriggerAction.AfterInsert{
    public void afterInsert(List<Offer__c> newOffers) {
    try {
      Id offerId;
      Id unitId;
      Id PropertyId;
      Id taxcode;
      List<offer__c> offersToUpdate = new List<offer__c>();
      Set<Tax_Rule_Master__c> taxRuleMasters = GetTaxConfigurationRecords.getTaxRuleMasters(newOffers);
      // system.debug('Tax Rule Master :' + taxRuleMasters);
      Map<Tax_Rule_Master__c, Set<Tax_Rules__c>> taxSet = GetTaxConfigurationRecords.taxRuleMap(taxRuleMasters);
      // system.debug('Tax Rule Masters and their related Tax Rules  :' + taxSet);
      Map<offer__c, Map<Id, Set<Tax_Rules__c>>> offerTaxMap = new Map<offer__c, Map<Id, Set<Tax_Rules__c>>>();
      Set<Id> newOfferIds = new Set<Id>();
      for (offer__c offer : newOffers) {
        for (Tax_Rule_Master__c taxRuleMaster : taxSet.keySet()) {
          if (
            offer.Country__c == taxRuleMaster.Country__c &&
            offer.Transaction_Type__c == taxRuleMaster.Transaction_Type__c
          ) {
            if (!offerTaxMap.containsKey(offer)) {
              offerTaxMap.put(offer, new Map<Id, Set<Tax_Rules__c>>());
            }
            Set<Tax_Rules__c> taxRulesSet = taxSet.get(taxRuleMaster);
            offerTaxMap.get(offer).put(taxRuleMaster.Tax_Code__c, taxRulesSet);
          }
        }
      }
      // system.debug('Tax code and related rules :' + offerTaxMap);
      offersToUpdate = workWithTaxSet.ProcessData(offerTaxMap);
      // system.debug('Offers to update :' + offersToUpdate);
      update offersToUpdate;
    } catch (Exception e) {
      System.debug('Exception: ' + e.getMessage());
    }
  }
}