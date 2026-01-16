/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-21-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class QuestionTriggerSetOrder implements TriggerAction.BeforeInsert{
  public void beforeInsert(List<Questions__c> newQuestions) {
    system.debug('Inside questionTriggerHelper.setQuestionOrder');
    Set<Id> inspectionTemplateIds = new Set<Id>();
    Set<Id> groupIds = new Set<Id>();
    for (Questions__c question : newQuestions) {
      inspectionTemplateIds.add(question.Inspection_Template__c);
      groupIds.add(question.Group__c);
    }
    List<Questions__c> getRelatedQuestions = [
      SELECT Id, Display_Order__c, Group__c, Inspection_Template__c
      FROM Questions__c
      WHERE
        Inspection_Template__c IN :inspectionTemplateIds
        AND Group__c IN :groupIds
      WITH USER_MODE
      ORDER BY Inspection_Template__c, Group__c, Display_Order__c
    ];
    Map<Id, Map<Id, Questions__c>> questionMap = new Map<Id, Map<Id, Questions__c>>();
    if (getRelatedQuestions != null && getRelatedQuestions.size() > 0) {
      for (Questions__c question : getRelatedQuestions) {
        if (!questionMap.containsKey(question.Inspection_Template__c)) {
          questionMap.put(
            question.Inspection_Template__c,
            new Map<Id, Questions__c>()
          );
        }
        if (
          !questionMap.get(question.Inspection_Template__c)
            .containsKey(question.Group__c)
        ) {
          questionMap.get(question.Inspection_Template__c)
            .put(question.Group__c, question);
        }
        if (
          questionMap.containsKey(question.Inspection_Template__c) &&
          questionMap.get(question.Inspection_Template__c)
            .containsKey(question.Group__c) &&
          questionMap.get(question.Inspection_Template__c)
            .get(question.Group__c) != null &&
          questionMap.get(question.Inspection_Template__c)
            .get(question.Group__c)
            .Display_Order__c < question.Display_Order__c
        ) {
          questionMap.get(question.Inspection_Template__c)
            .put(question.Group__c, question);
        }
      }
      for (Questions__c question : newQuestions) {
        Decimal displayOrder;
        if (
          questionMap.get(question.Inspection_Template__c)
            .get(question.Group__c)
            .Display_Order__c != null
        ) {
          displayOrder =
            questionMap.get(question.Inspection_Template__c)
              .get(question.Group__c)
              .Display_Order__c + 1;
        } else {
          displayOrder = 1.0;
        }
        question.Display_Order__c = displayOrder;
      }
    } else {
      for (Questions__c question : newQuestions) {
        question.Display_Order__c = 1;
      }
    }
  }
}