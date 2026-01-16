/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 07-08-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class GetTaxConfigurationRecords {
  public static Set<Tax_Rule_Master__c> getTaxRuleMasters(List<Offer__c> newOffers) {
    Set<Tax_Rule_Master__c> taxRuleMasters = new Set<Tax_Rule_Master__c>();
    try {
      Set<Id> countryIds = new Set<Id>();
      Set<String> transactionTypes = new Set<String>();
      for (Offer__c offer : newOffers) {
        countryIds.add(offer.Country__c);
        transactionTypes.add(offer.Transaction_Type__c);
      }
      List<Tax_Rule_Master__c> queryResults = [
        SELECT Country__c, Name, Status__c, Tax_Code__c, Transaction_Type__c,Order__c
        FROM Tax_Rule_Master__c
        WHERE
          Country__c IN :countryIds
          AND Transaction_Type__c IN :transactionTypes
          AND Status__c = 'Active' 
        ORDER BY Order__c ASC
      ];
      taxRuleMasters.addAll(queryResults);
    } catch (QueryException e) {
      System.debug(LoggingLevel.ERROR, 'Query Exception: ' + e.getMessage());
    } catch (Exception e) {
      System.debug(LoggingLevel.ERROR, 'Exception: ' + e.getMessage());
    }
    return taxRuleMasters;
  }

  public static Map<Tax_Rule_Master__c, Set<Tax_Rules__c>> taxRuleMap(
    Set<Tax_Rule_Master__c> taxRuleMasters
  ) {
    Map<Tax_Rule_Master__c, Set<Tax_Rules__c>> taxSet = new Map<Tax_Rule_Master__c, Set<Tax_Rules__c>>();
    try {
      Set<Id> taxRuleMasterIds = new Set<Id>();
      for (Tax_Rule_Master__c taxRuleMaster : taxRuleMasters) {
        taxRuleMasterIds.add(taxRuleMaster.Id);
      }
      List<Tax_Rules__c> taxRules = [
        SELECT
          Id,
          Name,
          Tax_Rule_Master__c,
          Entity__c,
          Operator__c,
          Value__c,
          Condition_Type__c,
          Primary_Field__c,
          Field_Type__c,
          Rule_Order__c,
          Related_Rule__c,
          Field_Name__c,
          Status__c
        FROM Tax_Rules__c
        WHERE Tax_Rule_Master__c IN :taxRuleMasterIds
        AND Status__c = 'Active'
        ORDER BY Tax_Rule_Master__c, Rule_Order__c ASC
      ];
      Map<Id, Set<Tax_Rules__c>> taxRulesMap = new Map<Id, Set<Tax_Rules__c>>();
      for (Tax_Rules__c taxRule : taxRules) {
        if (!taxRulesMap.containsKey(taxRule.Tax_Rule_Master__c)) {
          taxRulesMap.put(taxRule.Tax_Rule_Master__c, new Set<Tax_Rules__c>());
        }
        taxRulesMap.get(taxRule.Tax_Rule_Master__c).add(taxRule);
      }
      for (Tax_Rule_Master__c taxRuleMaster : taxRuleMasters) {
        taxSet.put(
          taxRuleMaster,
          (taxRulesMap.containsKey(taxRuleMaster.Id)
            ? taxRulesMap.get(taxRuleMaster.Id)
            : new Set<Tax_Rules__c>())
        );
      }
    } catch (QueryException e) {
      System.debug(LoggingLevel.ERROR, 'Query Exception : ' + e.getMessage());
    } catch (Exception e) {
      System.debug(LoggingLevel.ERROR, 'Exception: ' + e.getMessage());
    }
    return taxSet;
  }
}