/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-29-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class NoticeTriggerInvoiceReminder implements TriggerAction.AfterUpdate{
  public void afterUpdate(List<Notice__c> queriedNotices,List<Notice__c> oldQueriedNotices) {
  System.debug('Inside NoticeTriggerInvoiceReminder ')  ;
  System.debug('queriedNotices '+queriedNotices)  ;
  System.debug('oldQueriedNotices '+oldQueriedNotices)  ;

  List<Notice__c> noticesToUpdate = new List<Notice__c>();

  for (Notice__c notice : queriedNotices) {
      if (notice.Type__c == 'Invoice Reminder' && !notice.created_Payment_Reminders__c) {
          createChequeReturnReminderForNoticeInvoice(notice);
          // Create a new instance of the record to be updated
         Notice__c updatedNotice = new Notice__c(Id = notice.Id);
         updatedNotice.created_Payment_Reminders__c = true;
        
        noticesToUpdate.add(updatedNotice);
      }
  }

  if (!noticesToUpdate.isEmpty()) {
      update noticesToUpdate;
  }
}

private static void createChequeReturnReminderForNoticeInvoice(
    Notice__c notice
  ) {
    //Query PaymentReminder Master record
    List<Payment_Reminder_Master__c> payRemMastersPPI = [
      SELECT Id, Reminder_For__c, Name
      FROM Payment_Reminder_Master__c
      WHERE Reminder_For__c = 'Invoice Reminder'
      LIMIT 1
    ];

    if (!payRemMastersPPI.isEmpty()) {
      Payment_Reminder_Master__c payRemMasterPPI = payRemMastersPPI[0];
      //Query Payment Master Item records
      List<Payment_Reminder_Master_Item__c> payRemMasterItemsPPI = [
        SELECT
          Id,
          Days__c,
          Notification_Type__c,
          Order__c,
          Name,
          Payment_Reminder_Master__c
        FROM Payment_Reminder_Master_Item__c
        WHERE Payment_Reminder_Master__c = :payRemMasterPPI.Id
      ];
      system.debug('PaymentReminder Master record ' + payRemMasterPPI);

      if (!payRemMasterItemsPPI.isEmpty()) {
        // List to store Payment Reminder records to be created
        List<Payment_Reminder__c> paymentRemindersToCreate = new List<Payment_Reminder__c>();
        // Iterate over each Payment Reminder Master Item record
        for (Payment_Reminder_Master_Item__c item : payRemMasterItemsPPI) {
          // Create a new Payment Reminder record
          Payment_Reminder__c paymentReminder = new Payment_Reminder__c();
          paymentReminder.Days__c = item.Days__c;
          paymentReminder.Notice__c = notice.Id;
          paymentReminder.Notification_Type__c = item.Notification_Type__c;
          paymentReminder.Order__c = item.Order__c;
          paymentReminder.Invoice__c = notice.Invoice__c;
          paymentReminder.Type__c = notice.Reminder_Type__c;
          paymentReminder.Reminder_For__c = notice.Type__c;
          paymentReminder.Unit_Sale__c = notice.Unit_Sale__c;
          // Add the Payment Reminder record to the list to be created
          paymentRemindersToCreate.add(paymentReminder);
        }
        // Insert the list of Payment Reminder records
        if (!paymentRemindersToCreate.isEmpty()) {
          insert paymentRemindersToCreate;
        }
      } else {
        // Handle the scenario where no Payment Reminder Master Item records are found
        System.debug(
          'No Payment Reminder Master Item records found for Payment Reminder Master: ' +
          payRemMasterPPI
        );
      }
    } else {
      // Handle the scenario where no Payment Reminder Master record is found
      System.debug('No Payment Reminder Master record found');
    }
  }
}