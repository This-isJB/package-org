/**
 * @module             : Real_Estate_Module
 * @description        : get units for handover using dynamic soql
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Unit Handover
 * @last modified on   : 05-23-2024
 * @last modified by   : SREERAM.R
 **/
public with sharing class GetUnitsForHandoverGeneration {
  /**
   * @description get units using dynamic soql
   * @param recordId  record id
   * @return units returns list of units
   */
  @AuraEnabled(cacheable=true)
  public static List<Units__c> getUnits(String recordId) {
    String query = 'SELECT Id,Name,Unit_Price__c,Type__c,PropertyName__c,Customer_Individual__c,Customer_Corporate__c,Status__c,Country__c,Holding_Company__c,Holding_Individual__c FROM Units__c WHERE (Status__c = \'Sold\' OR Status__c = \'Reserved\') AND Batch_Handover_Flag__c = false';
    Batch_Unit_Handover__c batchUnitHandover = new Batch_Unit_Handover__c();
    List<Batch_Unit_Handover__c> batchUnitHandovers = [
      SELECT Id, Country__c, Project__c, Properties__c
      FROM Batch_Unit_Handover__c
      WHERE Id = :recordId
      WITH USER_MODE
    ];
    batchUnitHandover = batchUnitHandovers[0];
    String country = batchUnitHandover.Country__c;
    String project = batchUnitHandover.Project__c;
    String properties = batchUnitHandover.Properties__c;
    if (batchUnitHandover.Country__c != null) {
      query += ' AND Country__c = :country';
    }
    if (batchUnitHandover.Project__c != null) {
      query += ' AND Project__c = :project';
    }
    if (batchUnitHandover.Properties__c != null) {
      query += ' AND Properties__c = :properties';
    }
    List<Units__c> units = new List<Units__c>();
    units = Database.query(query);
    return units;
  }
}