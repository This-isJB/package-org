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
global class batchCommunicationBulkNotification implements Database.Batchable<sObject> {
  global Set<Id> recordIds;

  global batchCommunicationBulkNotification(Set<Id> ids) {
    recordIds = ids;
  }

  global Database.QueryLocator start(Database.BatchableContext BC) {
    return Database.getQueryLocator(
      [
        SELECT
          Id,
          Actual_Due_Date__c,
          Units__c,
          Contact__c,
          Contact__r.MobilePhone,
          Customer_Account__c,
          Amount__c,
          Milestone__c,
          Project__c,
          Properties__c,
          Tax_Amount__c,
          Total_Amount_Excluding_Tax__c,
          Unit_Sale__c,
          Batch_Communication__c
        FROM Payment_Plan_Item__c
        WHERE Batch_Communication__c IN :recordIds
      ]
    );
  }

  global void execute(
    Database.BatchableContext BC,
    List<Payment_Plan_Item__c> paymentPlanItem
  ) {
    List<SMS__c> SMSToCreateforPPI = new List<SMS__c>();
    // Map to store Batch_Communication__c records based on their Ids
    Map<Id, Batch_Communication__c> batchCommunicationMap = new Map<Id, Batch_Communication__c>();

    // Fetch Batch_Communication__c records related to the Payment_Plan_Item__c records
    batchCommunicationMap.putAll(
      [
        SELECT
          Id,
          Notice_For__c,
          Name,
          Reminder_Type__c,
          Notification_For__c,
          Notification_Type__c,
          Type__c
        FROM Batch_Communication__c
        WHERE Id IN :recordIds
      ]
    );
    // Iterate over Payment_Plan_Item__c records and create sms records
    for (Payment_Plan_Item__c ppItem : paymentPlanItem) {
      if (
        ppItem.Batch_Communication__c != null &&
        batchCommunicationMap.containsKey(ppItem.Batch_Communication__c)
      ) {
        Batch_Communication__c batchComm = batchCommunicationMap.get(
          ppItem.Batch_Communication__c
        );
        if (
          batchComm.Notification_Type__c == 'SMS' ||
          batchComm.Notification_Type__c == 'SMS & Email'
        ) {
          // Create new SMS instance and map fields
          SMS__c newSms = new SMS__c();
          newSms.Batch_Communication__c = batchComm.Id;
          newSms.Status__c = 'Open';
          newSms.Payment_Plan_Item__c = ppItem.Id;
          newSms.Mobile_Number__c = ppItem.Contact__r.MobilePhone;
          // Add the created SMS record to the list
          SMSToCreateforPPI.add(newSms);
        }
      }
    }
    // Insert the created sms records
    if (!SMSToCreateforPPI.isEmpty()) {
      insert SMSToCreateforPPI;
      System.debug(
        'Inserted ' + SMSToCreateforPPI.size() + ' Notice records successfully.'
      );
    } else {
      System.debug('No SMS records to insert.');
    }
  }

  global void finish(Database.BatchableContext BC) {
    System.debug(
      'batchCommunicationBulkNotification for ppi finished executing.'
    );
    List<Batch_Communication__c> batchCommunications = new List<Batch_Communication__c>();
    for (Id batchCommId : recordIds) {
      Batch_Communication__c batchCommunication = new Batch_Communication__c();
      batchCommunication.Id = batchCommId;
      batchCommunication.created_sms__c = true;
      // batchCommunication.Status__c = 'Completed';
      batchCommunications.add(batchCommunication);
    }
    update batchCommunications;
  }
}