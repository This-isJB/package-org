/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-22-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class PaymentReminderTriggerCreateSMS implements TriggerAction.AfterUpdate{
    public void afterUpdate(List<Payment_Reminder__c> newPaymentReminders , List<Payment_Reminder__c> oldPaymentReminders) {
    List<Id> paymentReminderIdsToProcess = new List<Id>();
    system.debug('Inside PaymentReminderTriggerCreateSMS');
    system.debug('newPaymentReminders'+newPaymentReminders);
    system.debug('oldPaymentReminders'+oldPaymentReminders);

    // Iterate over new payment reminders to check for 'SMS' and 'SMS & Email' notification types and create payment reminders
    for (Payment_Reminder__c payrem : newPaymentReminders) {
      // Check if the notice is new and has 'Active' status
      if (
        (payrem.Notification_Type__c == 'SMS' ||
        payrem.Notification_Type__c == 'SMS & Email') && !payrem.created_SMS__c
      ) {
        paymentReminderIdsToProcess.add(payrem.Id);
      }
    }
    // Call the method to create sms records for the payment reminders
    if (!paymentReminderIdsToProcess.isEmpty()) {
      createSMSForPaymentReminder(paymentReminderIdsToProcess);
    }
  }

  private static void createSMSForPaymentReminder(List<Id> payRemIds) {
    // Query fields of the Payment_Reminder__c object
    List<Payment_Reminder__c> queriedPaymentReminders = [
      SELECT
        Id,
        Name,
        Cheque__c,
        created_SMS__c,
        Days__c,
        Invoice__c,
        Legal_Case_Number__c,
        Notice__c,
        Notification_Type__c,
        Order__c,
        Payment_Plan_Item__c,
        Reminder_For__c,
        Status__c,
        Type__c,
        Unit_Sale__c,
        Unit_Sale__r.Corporate_Customer__c,
        Unit_Sale__r.Primary_Contact__c,
        Unit_Sale__r.Unit__c
      FROM Payment_Reminder__c
      WHERE Id IN :payRemIds
    ];
    //Create a List Of payment reminders to update related payment Reminder record
    List<Payment_Reminder__c> payRemsToUpdate = new List<Payment_Reminder__c>();
    // Iterate over queried payment reminders
    for (Payment_Reminder__c payRem : queriedPaymentReminders) {
      if (
        payRem.Notification_Type__c == 'SMS' ||
        payRem.Notification_Type__c == 'SMS & Email'
      ) {
        createSMSRecordsForPaymentReminders(payRem);
        //updating created_SMS__c field
        payRem.created_SMS__c = true;
        payRemsToUpdate.add(payRem);
      }
    }
    // Update the payment reminders
    if (!payRemsToUpdate.isEmpty()) {
      update payRemsToUpdate;
    }
  }

  private static void createSMSRecordsForPaymentReminders(
    Payment_Reminder__c payRem
  ) {
    // List to store SMS records to be created
    List<SMS__c> smsRecordsToCreate = new List<SMS__c>();
    // Create a new SMS record
    SMS__c sms = new SMS__c();
    sms.Payment_Reminder__c = payRem.Id;
    // sms.Mobile_Number__c = payRem.Unit_Sale__r.Primary_Contact__r.MobilePhone;
    sms.Status__c = 'Open';
    sms.Payment_Plan_Item__c = payRem.Payment_Plan_Item__c;
    sms.Cheque__c = payRem.Cheque__c;
    sms.Invoice__c = payRem.Invoice__c;

    // Add the SMS record to the list to be created
    smsRecordsToCreate.add(sms);

    // Insert the list of SMS records
    if (!smsRecordsToCreate.isEmpty()) {
      insert smsRecordsToCreate;
    }
  }
}