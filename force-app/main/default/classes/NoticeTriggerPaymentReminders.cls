/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-29-2024
 * @last modified by  : Nisha tony
**/
public with sharing class NoticeTriggerPaymentReminders implements TriggerAction.AfterUpdate{

  public static Boolean isAlreadyProcessed = false;
  
  public  void afterUpdate(List<Notice__c> queriedNotices,List<Notice__c> oldQueriedNotices) {
    system.debug('Inside noticeTriggerHelper.processPaymentReminders');
    
    // Prevent recursive trigger execution
    if (isAlreadyProcessed) {
      return;
    }
    
    // List to store Notice__c records that need to have Payment Reminders created
    List<Notice__c> noticesToUpdate = new List<Notice__c>();
    Set<Id> noticeIdsForBatch = new Set<Id>(); // Set to store Notice__c IDs to be processed by the batch

    // Iterate through the queriedNotices to identify eligible records
    for (Notice__c notice : queriedNotices) {
      if (
        notice.Type__c == 'Payment Reminder' &&
        !notice.created_Payment_Reminders__c &&
        (
            (notice.Has_Batch_Communication__c && notice.Status__c == 'Active') || // If Has_Batch_Communication__c is true
            (!notice.Has_Batch_Communication__c && notice.Status__c == 'Active') // or it is false and Status is Approved
        )
    ) {
        // Add Notice Id to the set for batch processing
        noticeIdsForBatch.add(notice.Id);

      }
    }
    // Call the batch class if there are any eligible Notice__c records
    if (!noticeIdsForBatch.isEmpty()) {
      // Call the batch class to process the notices for cheque return reminders
      Database.executeBatch(new BatchChequeReminderForNotice(noticeIdsForBatch));
      isAlreadyProcessed = true;
    }
  }
    
}