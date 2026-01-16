/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : 
 * @last modified on   : 05-18-2024
 * @last modified by   : SREERAM.R
 * @last modification  : 
**/
public with sharing class getRelatedProblems {
  public getRelatedProblems() {
    system.debug('Inside getRelatedProblems constructor.');
  }

  @AuraEnabled(cacheable=true)
  public static List<Problem__c> getProblems(String recordId) {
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
    ];
    return problems;
  }
}