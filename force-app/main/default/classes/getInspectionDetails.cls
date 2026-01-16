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
public with sharing class getInspectionDetails {
  public getInspectionDetails() {
    system.debug('Inside getInspectionDetails constructor.');
  }

  @AuraEnabled(cacheable=true)
  public static List<Inspection_Detail__c> getInspectionDetails(
    String recordId
  ) {
    List<Inspection_Detail__c> inspectionDetails = [
      SELECT
        Id,
        Display_Order__c,
        Group__c,
        Group__r.Name,
        Condition__c,
        Handover_SLA_Start__c,
        Inspection__c,
        Name,
        Inspection_Details_Type__c,
        Item_Name_Formula__c,
        Multi_Option__c,
        Priority__c,
        Problems_Selected__c,
        Question__c,
        Single_Line_of_Text__c,
        Type__c,
        Inspection__r.Inspection_Template__c
      FROM Inspection_Detail__c
      WHERE Inspection__c = :recordId
      ORDER BY Group__r.Name, Display_Order__c
    ];
    return inspectionDetails;
  }
}