/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 05-20-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class workWithTaxSet {
  public workWithTaxSet() {
    system.debug('Inside workWithTaxSet constructor');
  }

  public static List<offer__c> ProcessData(
    Map<offer__c, Map<Id, Set<Tax_Rules__c>>> offerTaxMap
  ) {
    List<offer__c> offersToUpdate = new List<offer__c>();
    Id passedTaxCode;
    // system.debug('Tax code and related rules :' + offerTaxMap);
    try {
      Id taxcode;
      String relatedRule;
      Date today = Date.today();
      boolean innerLoopFlag = true;
      boolean previousRuleOutput;
      for (offer__c offer : offerTaxMap.keySet()) {
        // system.debug('Offers to update : ' + offersToUpdate);
        Id unitId;
        Id propertyId;
        unitId = offer.Unit__c;
        propertyId = offer.property_id__c;
        // system.debug('Offer : ' + offer);
        // system.debug('unitId : ' + unitId);
        // system.debug('propertyId : ' + propertyId);
        Map<Id, Set<Tax_Rules__c>> taxRulesMap = offerTaxMap.get(offer);
        for (Id taxCodeReturn : taxRulesMap.keySet()) {
          if (passedTaxCode != null) {
            break;
          }
          Set<Tax_Rules__c> taxRules = taxRulesMap.get(taxCodeReturn);
          for (Tax_Rules__c taxRule : taxRules) {
            String objectName = taxRule.Entity__c;
            // system.debug('objectName : ' + objectName );
            String value = taxRule.Value__c;
            // system.debug(' value: ' + value);
            String operator = taxRule.Operator__c;
            // system.debug('operator : ' + operator );
            relatedRule = taxRule.Related_Rule__c;
            // system.debug(' relatedRule: ' + relatedRule );
            String primaryField;
            String searchFieldtype = taxRule.Field_Type__c;
            // system.debug(' searchFieldtype: ' + searchFieldtype );
            String queriedField = taxRule.Field_Name__c;
            // system.debug(' queriedField: ' + queriedField);
            boolean input;
            sObject record;
            if (objectName == 'Units__c') {
              primaryField = unitId;
            } else {
              primaryField = propertyId;
            }
            // system.debug('primaryField : ' + primaryField);
            String query =
              'SELECT ' +
              queriedField +
              ' FROM ' +
              objectName +
              ' WHERE Id = :primaryField';
            record = Database.query(query);
            // system.debug('Query : ' + query);
            // system.debug('Record : ' + record);
            if (record != null) {
              if (
                !(searchFieldtype == 'Date' ||
                searchFieldtype == 'Boolean' ||
                searchFieldtype == 'Currency')
              ) {
                // system.debug('Type equal to picklist');
                string output1 = (string) record.get(queriedField);
                // system.debug( 'output : ' + output1);
                // system.debug('required value : ' + value);
                if (output1 == value) {
                  if (
                    String.isBlank(taxRule.Related_Rule__c) ||
                    taxRule.Related_Rule__c == null
                  ) {
                    passedTaxCode = taxCodeReturn;
                    // system.debug('Return tax code : ' + passedTaxCode);
                    offer__c newOffer = new offer__c(
                      Id = offer.Id,
                      Tax_Code__c = taxCodeReturn
                    );
                    // system.debug(newOffer);
                    offersToUpdate.add(newOffer);
                    taxCodeReturn = null;
                    break;
                  } else {
                    continue;
                  }
                } else {
                  break;
                }
              } else if (searchFieldtype == 'Date') {
                // system.debug('Inside type Date');
                date queriedFieldValue = (date) record.get(queriedField);
                if (queriedFieldValue != null) {
                  if (queriedField != null) {
                    Date output2 = (Date) record.get(queriedField);
                    output2 = Date.valueOf(output2);
                    integer years = today.year() - output2.year();
                    // system.debug('bcc date'+output2);
                    // system.debug('year'+output2.year());
                    // system.debug(years);
                    if (operator == 'EQ') {
                      if (years == Integer.valueOf(taxRule.Value__c)) {
                        // system.debug('true');
                        if (
                          String.isBlank(taxRule.Related_Rule__c) ||
                          taxRule.Related_Rule__c == null
                        ) {
                          passedTaxCode = taxCodeReturn;
                          offer__c newOffer = new offer__c(
                            Id = offer.Id,
                            Tax_Code__c = taxCodeReturn
                          );
                          // system.debug(newOffer);
                          offersToUpdate.add(newOffer);
                          taxCodeReturn = null;
                          break;
                        }
                      } else {
                        continue;
                      }
                    } else if (operator == 'GT') {
                      if (years > Integer.valueOf(taxRule.Value__c)) {
                        // system.debug('true');
                        if (
                          String.isBlank(taxRule.Related_Rule__c) ||
                          taxRule.Related_Rule__c == null
                        ) {
                          passedTaxCode = taxCodeReturn;
                          offer__c newOffer = new offer__c(
                            Id = offer.Id,
                            Tax_Code__c = taxCodeReturn
                          );
                          // system.debug(newOffer);
                          offersToUpdate.add(newOffer);
                          taxCodeReturn = null;
                          break;
                        }
                      } else {
                        continue;
                      }
                    } else if (operator == 'LT') {
                      if (years > Integer.valueOf(taxRule.Value__c)) {
                        if (
                          String.isBlank(taxRule.Related_Rule__c) ||
                          taxRule.Related_Rule__c == null
                        ) {
                          passedTaxCode = taxCodeReturn;
                          offer__c newOffer = new offer__c(
                            Id = offer.Id,
                            Tax_Code__c = taxCodeReturn
                          );
                          // system.debug(newOffer);
                          offersToUpdate.add(newOffer);
                          taxCodeReturn = null;
                          break;
                        }
                      } else {
                        continue;
                      }
                    }
                  }
                } else {
                  continue;
                }
              } else if (searchFieldtype == 'Currency') {
                // system.debug('Inside type Currency');
                Integer output4 = (Integer) record.get(queriedField);
                // system.debug(output4);
              } else if (searchFieldtype == 'Boolean') {
                // system.debug('Inside type Boolean');
                if (value == '1') {
                  input = true;
                } else {
                  input = false;
                }
                Boolean output5 = (Boolean) record.get(queriedField);
                // system.debug(output5);
                if (operator == 'EQ') {
                  if (output5 == input) {
                    // system.debug('true');
                    if (
                      String.isBlank(taxRule.Related_Rule__c) ||
                      taxRule.Related_Rule__c == null
                    ) {
                      passedTaxCode = taxCodeReturn;
                      offer__c newOffer = new offer__c(
                        Id = offer.Id,
                        Tax_Code__c = taxCodeReturn
                      );
                      // system.debug(newOffer);
                      offersToUpdate.add(newOffer);
                      taxCodeReturn = null;
                      break;
                    }
                    if (taxRule.Related_Rule__c != null) {
                      continue;
                    }
                  } else {
                    break;
                  }
                } else {
                  if (output5 != input) {
                    continue;
                  } else {
                    continue;
                  }
                }
              }
            }
          }
          taxCodeReturn = null;
        }
        passedTaxCode = null;
      }
      // system.debug('outside all for loops');
      // system.debug('Passed tax Code : ' + passedTaxCode);
    } catch (QueryException e) {
      System.debug('Query Exception: ' + e.getMessage());
    } catch (Exception e) {
      system.debug('Exception: ' + e.getMessage());
    }
    // system.debug(offersToUpdate);
    return offersToUpdate;
  }
}