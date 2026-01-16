/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-20-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class UnitHandoverTriggerGenerateInspection implements TriggerAction.AfterUpdate{
  public void afterUpdate(
    List<Unit_Handover__c> newUnitHandovers,
    List<Unit_Handover__c> oldUnitHandovers
  ) {
        Map<Id, Unit_Handover__c> oldUnitHandoversMap = new Map<Id, Unit_Handover__c>();
    for (Unit_Handover__c unitHandover : oldUnitHandovers) {
      oldUnitHandoversMap.put(unitHandover.Id, unitHandover);
    }
    List<Inspection__c> inspections = new List<Inspection__c>();
    Set<Id> inspectionTemplateIds = new Set<Id>();
    List<Unit_Handover__c> generatedInspectionChecked = new List<Unit_Handover__c>();
    SOBject unitHandoverVar = new Unit_Handover__c();
    for (Unit_Handover__c newUnitHandover : newUnitHandovers) {
      unitHandoverVar = oldUnitHandoversMap.get(newUnitHandover.Id);
      if (
        newUnitHandover.Generate_Inspection_Flag__c == true &&
        unitHandoverVar.get('Generate_Inspection_Flag__c') == false
      ) {
        generatedInspectionChecked.add(newUnitHandover);
        inspectionTemplateIds.add(newUnitHandover.Inspection_Template__c);
      }
    }
    List<Problem__c> prbs = [
      SELECT Id, Inspection_Template__c, Name, Language__c
      FROM Problem__c
      WHERE Inspection_Template__c IN :inspectionTemplateIds
      WITH USER_MODE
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
      WITH USER_MODE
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
    for (Unit_Handover__c newUnitHandover : generatedInspectionChecked) {
      Inspection__c inspection = new Inspection__c();
      inspection.Inspection_Start_Date__c = system.Now();
      if (newUnitHandover.Inspection_Template__c != null) {
        inspection.Inspection_Template__c = newUnitHandover.Inspection_Template__c;
      }
      if (newUnitHandover.Current_Stage__c == 'Customer Interaction') {
        inspection.Type__c = 'External';
      }
      if (newUnitHandover.Unit__c != null) {
        inspection.Unit__c = newUnitHandover.Unit__c;
      }
      if (newUnitHandover.Id != null) {
        inspection.Unit_Handover__c = newUnitHandover.Id;
      }
      inspections.add(inspection);
    }
    insert as user inspections;
  }
}