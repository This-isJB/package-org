/**
 * @module             : Real_Estate_Module
 * @description        : get problems related to inspection template
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Handover Template Configuration
 * @last modified on   : 05-28-2024
 * @last modified by   : SREERAM.R
 **/
public with sharing class GetProblemsTemplateConfiguration {
  /**
   * @description get problems related to inspection template
   * @param recordId inspection template record id
   * @return problems list of problems related to inspection template
   */
  @AuraEnabled(cacheable=true)
  public static List<Problem__c> relatedProblems(String recordId) {
    List<Problem__c> problems = [
      SELECT
        Id,
        Inspection_Detail__c,
        Inspection_Template__c,
        Language__c,
        Name,
        Question__c
      FROM Problem__c
      WHERE Inspection_Template__c = :recordId
      WITH USER_MODE
    ];
    return problems;
  }
}