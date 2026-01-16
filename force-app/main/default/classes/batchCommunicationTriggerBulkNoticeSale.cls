/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-30-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class batchCommunicationTriggerBulkNoticeSale implements TriggerAction.AfterUpdate{
  /**
   * @description Start batch process for creating bulk notices for unit sale
   * @param newBatchComms
   * @param oldBatchComm
   */
  public void afterUpdate(
    List<Batch_Communication__c> newBatchComms,
    List<Batch_Communication__c> oldBatchComm
  ) {
    Map<ID, Batch_Communication__c> oldBatchCommMap = new Map<ID, Batch_Communication__c>();
    for (Batch_Communication__c batchCommunication : oldBatchComm) {
      oldBatchCommMap.put(batchCommunication.Id, batchCommunication);
    }
    //Set of Id required for creating notices for Unit Sale
    Set<Id> batchCommIdsToProcessUnitSales = new Set<Id>();
    // Iterate over new batch Communication records to check for 'Approved' status and create notice records
    for (Batch_Communication__c batchComm : newBatchComms) {
      // Check if the batch communication is new and has 'Approve' status
      if (
        batchComm.Type__c == 'Bulk Notice' &&
        !batchComm.created_notice__c &&
        batchComm.Status__c == 'Approved'
      ) {
        if (batchComm.Notification_For__c == 'Unit Sale') {
          batchCommIdsToProcessUnitSales.add(batchComm.Id);
        }
      }  
    } 
    ExecuteBatchesForBatchCommunication.executeBatchJobs(null, batchCommIdsToProcessUnitSales, null, null, null);
  }
}