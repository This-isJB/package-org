/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R & Nisha tony
 * @group             : 
 * @last modified on  : 08-29-2024
 * @last modified by  : Nisha Tony
**/



public with sharing class NoticeTriggerChequeReturn implements TriggerAction.AfterUpdate{
  
  
  public static Boolean isAlreadyProcessed = false;
  public  void afterUpdate(List<Notice__c> queriedNotices,List<Notice__c> oldQueriedNotices) {
    system.debug('Inside noticeTriggerHelper.processChequeReturns');
    
    // Prevent recursive trigger execution
    if (isAlreadyProcessed) {
      return;
    }
    isAlreadyProcessed = true;

    // List to store Notice__c records that need to have Payment Reminders created
    List<Notice__c> noticesToUpdate = new List<Notice__c>();
    Set<Id> noticeIdsForBatch = new Set<Id>(); // Set to store Notice__c IDs to be processed by the batch

    // Iterate through the queriedNotices to identify eligible records
    for (Notice__c notice : queriedNotices) {
      if (
        notice.Type__c == 'Cheque Return' &&
        !notice.created_Payment_Reminders__c &&
        (
          //  (notice.Has_Batch_Communication__c && notice.Status__c == 'Active') || // If Has_Batch_Communication__c is true
          //  (!notice.Has_Batch_Communication__c && notice.Status__c == 'Active') // or it is false and Status is Approved
          notice.Status__c == 'Active'
        )
    ) {
        // Add Notice Id to the set for batch processing
        noticeIdsForBatch.add(notice.Id);

        //createChequeReturnReminderForNoticeCheque(notice);

        // Create a new instance of the record to be updated
        // Prepare the notice for update after batch processing
        Notice__c updatedNotice = new Notice__c(Id = notice.Id);
        updatedNotice.created_Payment_Reminders__c = true;
       
        noticesToUpdate.add(updatedNotice);
      }
    }
    // Call the batch class if there are any eligible Notice__c records
    if (!noticeIdsForBatch.isEmpty()) {
      // Call the batch class to process the notices for cheque return reminders
      Database.executeBatch(new BatchChequeReminderForNotice(noticeIdsForBatch));
    }

    // Update Notice__c records to mark that Payment Reminders have been created
    if (!noticesToUpdate.isEmpty()) {
      update noticesToUpdate;
    }
  }
  
}