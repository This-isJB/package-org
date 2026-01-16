/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 08-28-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class InspectionDetailTriggerAddProblems implements TriggerAction.AfterUpdate {
  public void afterUpdate(
    List<Inspection_Detail__c> newInspectionDetails,
    List<Inspection_Detail__c> oldInspectionDetail
  ) {
    Map<ID, Inspection_Detail__c> oldInspectionDetailsMap = new Map<ID, Inspection_Detail__c>();
    for (Inspection_Detail__c inspectionDetail : oldInspectionDetail) {
      oldInspectionDetailsMap.put(inspectionDetail.Id, inspectionDetail);
    }
    List<Id> inspectionTemplateIds = new List<Id>();
    List<Inspection_Detail__c> updatedInspectionDetails = new List<Inspection_Detail__c>();
    for (Inspection_Detail__c inspectionDetail : newInspectionDetails) {
      system.debug(
        'Inspection_Detail_Updated_Flag__c : ' +
        inspectionDetail.Inspection_Detail_Updated_Flag__c
      );
      system.debug(
        'Inspection_Detail_Updated_Flag__c : ' +
        oldInspectionDetailsMap.get(inspectionDetail.Id)
          .get('Inspection_Detail_Updated_Flag__c')
      );
      if (
        inspectionDetail.Inspection_Detail_Updated_Flag__c == true &&
        oldInspectionDetailsMap.get(inspectionDetail.Id)
          .get('Inspection_Detail_Updated_Flag__c') != true
      ) {
        inspectionTemplateIds.add(inspectiondetail.Inspection_Template__c);
        updatedInspectionDetails.add(inspectionDetail);
      }
    }
    List<Problem__c> newList = new List<Problem__c>();
    List<Problem__c> prbs = [
      SELECT Id, Inspection_Template__c, Name, Language__c
      FROM Problem__c
      WHERE Inspection_Template__c IN :inspectionTemplateIds
    ];
    Map<Id, Problem__c> problemMap = new Map<Id, Problem__c>();
    for (Problem__c prb : prbs) {
      if (!problemMap.containsKey(prb.Id)) {
        problemMap.put(prb.Id, prb);
      }
    }
    for (Inspection_Detail__c inspectionDetail : updatedInspectionDetails) {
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
    insert newList;
  }
}