/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-21-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class QuestionTriggerReorder implements TriggerAction.AfterUpdate{
  public void afterUpdate(
    List<Questions__c> newQuestions,
    List<Questions__c> oldQuestions
  ) {
    Map<Id,Questions__c> oldQuestionsMap = new Map<Id,Questions__c>();
    for(Questions__c question : oldQuestions){
        oldQuestionsMap.put(question.Id, question);
    }
    Set<Id> inspectionTemplateIds = new Set<Id>();
    Set<Id> groupIds = new Set<Id>();
    Set<Id> questionIds = new Set<Id>();
    for (Questions__c question : newQuestions) {
      inspectionTemplateIds.add(question.Inspection_Template__c);
      groupIds.add(question.Group__c);
      questionIds.add(question.Id);
    }
    List<Questions__c> getRelatedQuestions = [
      SELECT Id, Display_Order__c, Group__c, Inspection_Template__c
      FROM Questions__c
      WHERE
        Inspection_Template__c IN :inspectionTemplateIds
        AND Group__c IN :groupIds
        AND Id NOT IN :questionIds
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
    List<Questions__c> reorderQuestionsIncrease = new List<Questions__c>();
    List<Questions__c> reorderQuestionsDecrease = new List<Questions__c>();
    if (newQuestions != null && newQuestions.size() > 0) {
      for (Questions__c question : newQuestions) {
        SObject oldQuestion = new Questions__c();
        oldQuestion = oldQuestionsMap.get(question.Id);
        Decimal newOrder = question.Display_Order__c;
        Decimal oldOrder = (Decimal) oldQuestion.get('Display_Order__c');
        if (newOrder > oldOrder) {
          reorderQuestionsIncrease.add(question);
        }
        if (newOrder < oldOrder) {
          reorderQuestionsDecrease.add(question);
        }
      }
    }
    List<Questions__c> updateQuestions = new List<Questions__c>();
    if (
      reorderQuestionsIncrease != null &&
      reorderQuestionsIncrease.size() > 0
    ) {
      for (Questions__c question : reorderQuestionsIncrease) {
        List<Questions__c> relatedQuestionList = new List<Questions__c>();
        SObject oldQuestion = new Questions__c();
        oldQuestion = oldQuestionsMap.get(question.Id);
        Decimal newOrder = question.Display_Order__c;
        Decimal oldOrder = (Decimal) oldQuestion.get('Display_Order__c');
        relatedQuestionList = questionMap.get(question.Inspection_Template__c)
          .get(question.Group__c);
        for (Questions__c questionVariable : relatedQuestionList) {
          if (
            questionVariable.Display_Order__c > oldOrder ||
            questionVariable.Display_Order__c == newOrder
          ) {
            Questions__c updateQuestion = new Questions__c();
            updateQuestion.Id = questionVariable.Id;
            updateQuestion.Display_Order__c =
              questionVariable.Display_Order__c - 1;
            updateQuestions.add(updateQuestion);
          }
        }
      }
    }
    if (
      reorderQuestionsDecrease != null &&
      reorderQuestionsDecrease.size() > 0
    ) {
      for (Questions__c question : reorderQuestionsDecrease) {
        List<Questions__c> relatedQuestionList = new List<Questions__c>();
        SObject oldQuestion = new Questions__c();
        oldQuestion = oldQuestionsMap.get(question.Id);
        Decimal newOrder = question.Display_Order__c;
        Decimal oldOrder = (Decimal) oldQuestion.get('Display_Order__c');
        relatedQuestionList = questionMap.get(question.Inspection_Template__c)
          .get(question.Group__c);
        for (Questions__c questionVariable : relatedQuestionList) {
          if (
            (questionVariable.Display_Order__c > newOrder ||
            questionVariable.Display_Order__c == newOrder) &&
            questionVariable.Display_Order__c < oldOrder
          ) {
            Questions__c updateQuestion = new Questions__c();
            updateQuestion.Id = questionVariable.Id;
            updateQuestion.Display_Order__c =
              questionVariable.Display_Order__c + 1;
            updateQuestions.add(updateQuestion);
          }
        }
      }
    }
    update updateQuestions;
  }
}