/**
 * @module             : Real_Estate_Module
 * @description        : get questions related to inspection template
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Handover Template Configuration
 * @last modified on   : 05-28-2024
 * @last modified by   : SREERAM.R
 **/
public with sharing class GetQuestionsTemplateConfiguration {
  /**
   * @description get questions related to inspection template
   * @param recordId record id of inspection template
   * @return questions return list of questions related to inspection template
   */
  @AuraEnabled(cacheable=true)
  public static List<Questions__c> getQuestions(String recordId) {
    List<Questions__c> questions = [
      SELECT
        Id,
        Display_Order__c,
        Group__c,
        Group__r.Name,
        Inspection_Template__c,
        Multi_Option__c,
        Priority__c,
        Question__c,
        Name,
        Type__c,
        Language__c,
        Problems__c
      FROM Questions__c
      WHERE Inspection_Template__c = :recordId
      WITH USER_MODE
      ORDER BY Group__r.Name, Display_Order__c
    ];
    return questions;
  }
}