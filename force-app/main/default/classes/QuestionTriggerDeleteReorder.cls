/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-21-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class QuestionTriggerDeleteReorder implements TriggerAction.BeforeDelete{
  public void beforeDelete(List<Questions__c> oldQuestions) {
    system.debug('Inside questionTriggerHelper.setQuestionOrderDelete');
    Set<Id> inspectionTemplateIds = new Set<Id>();
    Set<Id> groupIds = new Set<Id>();
    Map<Id, Map<Id, Questions__c>> deletedQuestionMap = new Map<Id, Map<Id, Questions__c>>();
    for (Questions__c question : oldQuestions) {
      inspectionTemplateIds.add(question.Inspection_Template__c);
      groupIds.add(question.Group__c);
      if (!deletedQuestionMap.containsKey(question.Inspection_Template__c)) {
        deletedQuestionMap.put(
          question.Inspection_Template__c,
          new Map<Id, Questions__c>()
        );
      }
      if (
        !deletedQuestionMap.get(question.Inspection_Template__c)
          .containsKey(question.Group__c)
      ) {
        deletedQuestionMap.get(question.Inspection_Template__c)
          .put(question.Group__c, question);
      }
      if (
        deletedQuestionMap.containsKey(question.Inspection_Template__c) &&
        deletedQuestionMap.get(question.Inspection_Template__c)
          .containsKey(question.Group__c) &&
        deletedQuestionMap.get(question.Inspection_Template__c)
          .get(question.Group__c) != null
      ) {
        deletedQuestionMap.get(question.Inspection_Template__c)
          .put(question.Group__c, question);
      }
    }
    List<Questions__c> getRelatedQuestions = [
      SELECT Id, Display_Order__c, Group__c, Inspection_Template__c
      FROM Questions__c
      WHERE
        Inspection_Template__c IN :inspectionTemplateIds
        AND Group__c IN :groupIds
      ORDER BY Inspection_Template__c, Group__c, Display_Order__c
    ];
    Map<Id, Map<Id, List<Questions__c>>> questionMap = new Map<Id, Map<Id, List<Questions__c>>>();
    for (Questions__c question : getRelatedQuestions) {
      if (!questionMap.containsKey(question.Inspection_Template__c)) {
        questionMap.put(
          question.Inspection_Template__c,
          new Map<Id, List<Questions__c>>()
        );
      }
      if (
        !questionMap.get(question.Inspection_Template__c)
          .containsKey(question.Group__c)
      ) {
        questionMap.get(question.Inspection_Template__c)
          .put(question.Group__c, new List<Questions__c>());
      }
      if (
        questionMap.containsKey(question.Inspection_Template__c) &&
        questionMap.get(question.Inspection_Template__c)
          .containsKey(question.Group__c) &&
        questionMap.get(question.Inspection_Template__c)
          .get(question.Group__c) != null
      ) {
        questionMap.get(question.Inspection_Template__c)
          .get(question.Group__c)
          .add(question);
      }
    }
    list<Questions__c> reorderQuestions = new List<Questions__c>();
    for (Questions__c question : oldQuestions) {
      Decimal displayOrder = question.Display_Order__c;
      list<Questions__c> questions = new List<Questions__c>();
      questions = questionMap.get(question.Inspection_Template__c)
        .get(question.Group__c);
      for (Questions__c oldQuestion : questions) {
        Questions__c updateQuestion = new Questions__c();
        if (oldQuestion.Display_Order__c > displayOrder) {
          updateQuestion.Id = oldQuestion.Id;
          updateQuestion.Display_Order__c = oldQuestion.Display_Order__c - 1;
          reorderQuestions.add(updateQuestion);
        }
      }
    }
    update reorderQuestions;
  }
}