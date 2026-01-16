/**
 * @module             : Real_Estate_Module
 * @description        : get problems related to the inspection detail
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Handover Template
 * @last modified on   : 05-29-2024
 * @last modified by   : SREERAM.R
 **/
public with sharing class GetRelatedProblemsHandoverTemplate {
  /**
   * @description get properties
   * @param recordId record id of inspection detail
   * @return problems return problems related to the inspection detail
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
        Question__c,
        Problem__c,
        Problem_Id__c,
        Selected__c
      FROM Problem__c
      WHERE Inspection_Detail__c = :recordId
      WITH USER_MODE
    ];
    return problems;
  }
}