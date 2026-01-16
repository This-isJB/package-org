/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 08-28-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class InspectionTriggerGenInspectionDetails implements TriggerAction.AfterUpdate {
  public void afterUpdate(
    List<Inspection__c> newInspections,
    List<Inspection__c> oldInspections
  ) {
    Map<ID, Inspection__c> oldInspectionsMap = new Map<ID, Inspection__c>();
    for (Inspection__c inspection : oldInspections) {
      oldInspectionsMap.put(inspection.Id, inspection);
    }
    List<Inspection__c> inspections = new List<Inspection__c>();
    Set<Id> inspectionTemplateIds = new Set<Id>();
    List<Id> unitHandoverIds = new List<Id>();
    SOBject inspectionVar = new Inspection__c();
    for (Inspection__c newInspection : newInspections) {
      inspectionVar = oldInspectionsMap.get(newInspection.Id);
      if (
        newInspection.Generate_Inspection_Flag__c == true &&
        inspectionVar.get('Generate_Inspection_Flag__c') == false
      ) {
        unitHandoverIds.add(newInspection.Unit_Handover__c);
        inspectionTemplateIds.add(newInspection.Inspection_Template__c);
        inspections.add(newInspection);
      }
    }
    List<Problem__c> prbs = [
      SELECT Id, Inspection_Template__c, Name, Language__c
      FROM Problem__c
      WHERE Inspection_Template__c IN :inspectionTemplateIds
    ];
    List<Questions__c> questions = [
      SELECT
        Id,
        Display_Order__c,
        Group__c,
        Inspection_Template__c,
        Language__c,
        Multi_Option__c,
        Priority__c,
        Question__c,
        Name,
        Type__c,
        Problems__c
      FROM Questions__c
      WHERE Inspection_Template__c IN :inspectionTemplateIds
    ];
    Map<Id, List<Questions__c>> inspectionTemplateQuestionsMap = new Map<Id, List<Questions__c>>();
    for (Questions__c question : questions) {
      if (
        !inspectionTemplateQuestionsMap.containsKey(
          question.Inspection_Template__c
        )
      ) {
        inspectionTemplateQuestionsMap.put(
          question.Inspection_Template__c,
          new List<Questions__c>()
        );
      }
      inspectionTemplateQuestionsMap.get(question.Inspection_Template__c)
        .add(question);
    }
    Map<Id, Problem__c> problemMap = new Map<Id, Problem__c>();
    for (Problem__c prb : prbs) {
      if (!problemMap.containsKey(prb.Id)) {
        problemMap.put(prb.Id, prb);
      }
    }
    List<Inspection_Detail__c> inspectiondetails = new List<Inspection_Detail__c>();
    for (Inspection__c Inspection : inspections) {
      List<Questions__c> relatedQuestions = new List<Questions__c>();
      relatedQuestions = inspectionTemplateQuestionsMap.get(
        Inspection.Inspection_Template__c
      );
      for (Questions__c relatedQuestion : relatedQuestions) {
        Inspection_Detail__c inspectiondetail = new Inspection_Detail__c();
        // inspectiondetail.Condition__c = relatedQuestion. / Inspection.;
        inspectiondetail.Display_Order__c = relatedQuestion.Display_Order__c;
        inspectiondetail.Inspection__c = Inspection.Id;
        if (Inspection.Type__c == 'External') {
          inspectiondetail.Inspection_Details_Type__c = 'External';
        }
        inspectiondetail.Multi_Option__c = relatedQuestion.Multi_Option__c;
        inspectiondetail.Priority__c = relatedQuestion.Priority__c;
        inspectiondetail.Problems_Selected__c = relatedQuestion.Problems__c;
        inspectiondetail.Question__c = relatedQuestion.Id;
        inspectiondetail.Group__c = relatedQuestion.Group__c;
        inspectiondetail.Type__c = relatedQuestion.Type__c;
        inspectiondetail.Inspection_Template__c = Inspection.Inspection_Template__c;
        inspectiondetails.add(inspectiondetail);
      }
    }
    insert inspectiondetails;
    List<Problem__c> newList = new List<Problem__c>();
    for (Inspection_Detail__c inspectiondetail : inspectiondetails) {
      if (inspectiondetail.Problems_Selected__c != null) {
        List<String> idsList = inspectiondetail.Problems_Selected__c.split(';');
        for (String Id : idsList) {
          Problem__c prb = new Problem__c();
          prb.Inspection_Detail__c = inspectiondetail.Id;
          prb.Problem__c = Id;
          prb.Name = problemMap.get(Id).Name;
          prb.Language__c = problemMap.get(Id).Language__c;
          newList.add(prb);
        }
      }
    }
    if (newList != null && newList.size() > 0) {
      insert newList;
    }
  }
}