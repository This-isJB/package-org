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
global class batchCommunicationBulkNotificationUS implements Database.Batchable<sObject> {
  global Set<Id> recordIds;

  global batchCommunicationBulkNotificationUS(Set<Id> ids) {
    recordIds = ids;
  }

  global Database.QueryLocator start(Database.BatchableContext BC) {
    return Database.getQueryLocator(
      [
        SELECT
          Id,
          Name,
          Corporate_customer__c,
          Primary_Contact__c,
          Primary_Contact__r.MobilePhone,
          Project__c,
          Property__c,
          Status__c,
          Total_deal_value__c,
          Type__c,
          Unit__c,
          Batch_Communication__c
        FROM Unit_Sale__c
        WHERE Batch_Communication__c IN :recordIds
      ]
    );
  }

  global void execute(
    Database.BatchableContext BC,
    List<Unit_Sale__c> unitSale
  ) {
    List<SMS__c> SMSToCreateforUS = new List<SMS__c>();
    // Map to store Batch_Communication__c records based on their Ids
    Map<Id, Batch_Communication__c> batchCommunicationMap = new Map<Id, Batch_Communication__c>();
    // Fetch Batch_Communication__c records related to the unit sale records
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
    // Iterate over unit sale records and create Notice__c records
    for (Unit_Sale__c usale : unitSale) {
      if (
        usale.Batch_Communication__c != null &&
        batchCommunicationMap.containsKey(usale.Batch_Communication__c)
      ) {
        Batch_Communication__c batchComm = batchCommunicationMap.get(
          usale.Batch_Communication__c
        );
        if (
          batchComm.Notification_Type__c == 'SMS' ||
          batchComm.Notification_Type__c == 'SMS & Email'
        ) {
          // Create new SMS instance and map fields
          SMS__c newSms = new SMS__c();
          newSms.Batch_Communication__c = batchComm.Id;
          newSms.Status__c = 'Open';
          newSms.Unit_Sale__c = usale.Id;
          newSms.Mobile_Number__c = usale.Primary_Contact__r.MobilePhone;
          // Add the created SMS record to the list
          SMSToCreateforUS.add(newSms);
        }
      }
    }
    // Insert the created sms records
    if (!SMSToCreateforUS.isEmpty()) {
      insert SMSToCreateforUS;
      System.debug(
        'Inserted ' + SMSToCreateforUS.size() + ' SMS records successfully.'
      );
    } else {
      System.debug('No SMS records to insert.');
    }
  }

  global void finish(Database.BatchableContext BC) {
    System.debug(
      'batchCommunicationBulkNotificationUS for unit sale finished executing.'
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