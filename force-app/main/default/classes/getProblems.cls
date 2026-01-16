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
public with sharing class getProblems {
  public getProblems() {
    system.debug('Inside getProblems constructor.');
  }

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
    ];
    return problems;
  }
}