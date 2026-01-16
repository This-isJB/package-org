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
global class batchHandover implements Database.Batchable<sObject> {
  global Set<Id> recordIds;
  global batchHandover(Set<Id> ids) {
    recordIds = ids;
  }

  global Database.QueryLocator start(Database.BatchableContext BC) {
    return Database.getQueryLocator(
      [
        SELECT
          Id,
          Batch_Unit_Handover__c,
          Customer_Corporate__c,
          Customer_Individual__c,
          Project__c,
          Properties__c,
          Unit_Sale__c,
          Skip_Internal_Inspection_Flag__c,
          Type__c,
          Bedrooms__c
        FROM Units__c
        WHERE Batch_Unit_Handover__c IN :recordIds
      ]
    );
  }

  global void execute(
    Database.BatchableContext BC,
    List<Units__c> handoverUnits
  ) {
    List<Inspection_Template__c> inspectionTemplates = [
      SELECT Id, Bedrooms__c, Status__c, Unit_Type__c
      FROM Inspection_Template__c
      WHERE Status__c = 'Active'
    ];
    map<Decimal, List<Inspection_Template__c>> inspectionTemplateMap = new Map<Decimal, List<Inspection_Template__c>>();
    for (Inspection_Template__c inspectionTemplate : inspectionTemplates) {
      if (!inspectionTemplateMap.containsKey(inspectionTemplate.Bedrooms__c)) {
        inspectionTemplateMap.put(
          inspectionTemplate.Bedrooms__c,
          new List<Inspection_Template__c>()
        );
      }
      inspectionTemplateMap.get(inspectionTemplate.Bedrooms__c)
        .add(inspectionTemplate);
    }
    List<Unit_Handover__c> unitHandovers = new List<Unit_Handover__c>();
    for (Units__c Unit : handoverUnits) {
      Unit_Handover__c unitHandover = new Unit_Handover__c();
      if (Unit.Batch_Unit_Handover__c != null) {
        unitHandover.Batch_Unit_Handover__c = Unit.Batch_Unit_Handover__c;
      }
      if (Unit.Customer_Corporate__c != null) {
        unitHandover.Corporate_customer__c = Unit.Customer_Corporate__c;
      }
      if (Unit.Customer_Individual__c != null) {
        unitHandover.Customer_Contact__c = Unit.Customer_Individual__c;
      }
      if (Unit.Project__c != null) {
        unitHandover.Project__c = Unit.Project__c;
      }
      if (Unit.Properties__c != null) {
        unitHandover.Property__c = Unit.Properties__c;
      }
      if (Unit.Id != null) {
        unitHandover.Unit__c = Unit.Id;
      }
      if (Unit.Skip_Internal_Inspection_Flag__c == true) {
        unitHandover.Current_Stage__c = 'Customer Interaction';
        unitHandover.Stage__c = 'Customer Interaction';
      }
      List<Inspection_Template__c> inspectionTemps = new List<Inspection_Template__c>();
      if (
        inspectionTemplateMap.get(Unit.Bedrooms__c) != null &&
        inspectionTemplateMap.get(Unit.Bedrooms__c).size() > 0
      ) {
        inspectionTemps = inspectionTemplateMap.get(Unit.Bedrooms__c);
      }
      if (inspectionTemps != null && inspectionTemps.size() > 0) {
        for (Inspection_Template__c inspectionTemp : inspectionTemps) {
          String unitType = Unit.Type__c;
          String[] unitTypes = inspectionTemp.Unit_Type__c.split(';');
          if (unitTypes.contains(unitType)) {
            unitHandover.Inspection_Template__c = inspectionTemp.Id;
          }
        }
      }
      unitHandover.Unit_Sale__c = Unit.Unit_Sale__c;
      unitHandovers.add(unitHandover);
    }
    if (unitHandovers != null && unitHandovers.size() > 0) {
      insert unitHandovers;
    }
  }

  global void finish(Database.BatchableContext BC) {
  }
}