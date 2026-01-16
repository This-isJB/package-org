/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 08-28-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class InspectionTriggerGenerateSnags implements TriggerAction.AfterUpdate{
  public void afterUpdate(
    List<Inspection__c> newInspections,
    List<Inspection__c> oldInspections
  ) {
    Map<ID, Inspection__c> oldInspectionsMap = new Map<ID, Inspection__c>();
    for (Inspection__c inspection : oldInspections) {
      oldInspectionsMap.put(inspection.Id, inspection);
    }
    List<Id> inspectionIds = new List<Id>();
    SOBject inspectionVar = new Inspection__c();
    for (Inspection__c newInspection : newInspections) {
      inspectionVar = oldInspectionsMap.get(newInspection.Id);
      if (
        newInspection.Inspection_Complete_Trigger_Flag__c == true &&
        inspectionVar.get('Inspection_Complete_Trigger_Flag__c') == false
      ) {
        inspectionIds.add(newInspection.Id);
      }
    }
    List<Inspection_Detail__c> inspectionDetails = [
      SELECT
        Id,
        Condition__c,
        Priority__c,
        Inspection_Details_Type__c,
        Group__c,
        Item_Name_Formula__c,
        Inspection__c,
        Type__c,
        Inspection__r.Unit_Handover__c
      FROM Inspection_Detail__c
      WHERE Inspection__c IN :inspectionIds AND Problem_Detected_Flag__c = TRUE
    ];
    List<Snag_Detail__c> snagDetails = new List<Snag_Detail__c>();
    List<Id> inspectionDetailIds = new List<Id>();
    if (inspectionDetails.size() > 0 && inspectionDetails != null) {
      for (Inspection_Detail__c inspectionDetail : inspectionDetails) {
        inspectionDetailIds.add(inspectionDetail.Id);
        Snag_Detail__c snagDetail = new Snag_Detail__c();
        if (inspectionDetail.Priority__c != null) {
          snagDetail.Priority__c = inspectionDetail.Priority__c;
        }
        if (inspectionDetail.Inspection_Details_Type__c != null) {
          snagDetail.Inspection_Type__c = inspectionDetail.Inspection_Details_Type__c;
        }
        if (inspectionDetail.Condition__c != null) {
          snagDetail.Condition__c = inspectionDetail.Condition__c;
        }
        if (inspectionDetail.Group__c != null) {
          snagDetail.Section__c = inspectionDetail.Group__c;
        }
        if (inspectionDetail.Item_Name_Formula__c != null) {
          snagDetail.Item__c = inspectionDetail.Item_Name_Formula__c;
        }
        if (inspectionDetail.Inspection__c != null) {
          snagDetail.Inspection__c = inspectionDetail.Inspection__c;
        }
        snagDetail.Inspection_Detail__c = inspectionDetail.Id;
        snagDetail.Unit_Handover__c = inspectionDetail.Inspection__r.Unit_Handover__c;
        snagDetails.add(snagDetail);
      }
    }
    List<Problem__c> relatedproblems = [
      SELECT Id, Inspection_Detail__c
      FROM Problem__c
      WHERE Inspection_Detail__c IN :inspectionDetailIds AND Selected__c = TRUE
    ];
    Map<Id, List<Problem__c>> inspectionDetailProblemsMap = new Map<Id, List<Problem__c>>();
    for (Problem__c problem : relatedproblems) {
      if (
        !inspectionDetailProblemsMap.containsKey(problem.Inspection_Detail__c)
      ) {
        inspectionDetailProblemsMap.put(
          problem.Inspection_Detail__c,
          new List<Problem__c>()
        );
      }
      inspectionDetailProblemsMap.get(problem.Inspection_Detail__c)
        .add(problem);
    }
    List<Snag_Detail__c> snagDetailsList = new List<Snag_Detail__c>();
    for (Snag_Detail__c snagDetail : snagDetails) {
      List<Problem__c> relatedProblemsList = new List<Problem__c>();
      relatedProblemsList = inspectionDetailProblemsMap.get(
        snagDetail.Inspection_Detail__c
      );
        system.debug('relatedProblemsList : ' + relatedProblemsList);
      if (relatedProblemsList.size() != 0 && relatedProblemsList != null) {
        for (Problem__c problem : relatedProblemsList) {
          Snag_Detail__c newSnagDetail = new Snag_Detail__c();
          if (snagDetail.Priority__c != null) {
            newSnagDetail.Priority__c = snagDetail.Priority__c;
          }
          if (snagDetail.Inspection_Type__c != null) {
            newSnagDetail.Inspection_Type__c = snagDetail.Inspection_Type__c;
          }
          if (snagDetail.Condition__c != null) {
            newSnagDetail.Condition__c = snagDetail.Condition__c;
          }
          if (snagDetail.Section__c != null) {
            newSnagDetail.Section__c = snagDetail.Section__c;
          }
          if (snagDetail.Item__c != null) {
            newSnagDetail.Item__c = snagDetail.Item__c;
          }
          if (snagDetail.Inspection__c != null) {
            newSnagDetail.Inspection__c = snagDetail.Inspection__c;
          }
          newSnagDetail.Inspection_Detail__c = snagDetail.Inspection_Detail__c;
          newSnagDetail.Unit_Handover__c = snagDetail.Unit_Handover__c;
          newSnagDetail.Problem__c = problem.Id;
          snagDetailsList.add(newSnagDetail);
        }
      } else {
        snagDetailsList.add(snagDetail);
      }
    }
    if (snagDetailsList.size() > 0 && snagDetailsList != null) {
      insert snagDetailsList;
    }
  }
}