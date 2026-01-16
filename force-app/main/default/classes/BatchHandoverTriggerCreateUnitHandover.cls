/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 08-30-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class BatchHandoverTriggerCreateUnitHandover implements TriggerAction.AfterUpdate {
  /**
   * @description Start batch process for creating unit handovers 
   * @param newBatchUnitHandovers
   * @param oldBatchUnitHandovers
  */
  public void afterUpdate(
    List<Batch_Unit_Handover__c> newBatchUnitHandovers,
    List<Batch_Unit_Handover__c> oldBatchUnitHandovers
  ) {
    Map<ID, Batch_Unit_Handover__c> oldBatchUnitHandoversMap = new Map<ID, Batch_Unit_Handover__c>();
    for (Batch_Unit_Handover__c batchHandover : oldBatchUnitHandovers) {
      oldBatchUnitHandoversMap.put(batchHandover.Id, batchHandover);
    }
    Set<Id> approvedBatchUnitHandovers = new Set<Id>();
    SObject batchUnitHandoverVar = new Batch_Unit_Handover__c();
    for (Batch_Unit_Handover__c batchUnitHandovers : newBatchUnitHandovers) {
      batchUnitHandoverVar = oldBatchUnitHandoversMap.get(
        batchUnitHandovers.Id
      );
      if (
        batchUnitHandovers.Approval_Flag__c == true &&
        batchUnitHandoverVar.get('Approval_Flag__c') == false
      ) {
        approvedBatchUnitHandovers.add(batchUnitHandovers.Id);
      }
    }
    //pass the ids to apex batch class
    if (
      approvedBatchUnitHandovers != null &&
      approvedBatchUnitHandovers.size() > 0
    ) {
      Database.executeBatch(new batchHandover(approvedBatchUnitHandovers));
    }
  }
}