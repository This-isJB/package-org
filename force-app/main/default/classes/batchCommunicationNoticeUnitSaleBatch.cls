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
global class batchCommunicationNoticeUnitSaleBatch implements Database.Batchable<sObject> {
  global Set<Id> recordIds;
  global batchCommunicationNoticeUnitSaleBatch(Set<Id> ids) {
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
    //Initiating a list to store notice records
    List<Notice__c> noticesToCreateforUsale = new List<Notice__c>();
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
        // Create new Notice__c instance and map fields
        Notice__c newNotice = new Notice__c();
        newNotice.Type__c = batchComm.Notice_For__c;
        newNotice.Corporate_Customer__c = usale.Corporate_customer__c;
        newNotice.Primary_Contact__c = usale.Primary_Contact__c;
        newNotice.Unit__c = usale.Unit__c;
        newNotice.Unit_Sale__c = usale.Id;
        newNotice.Status__c = 'Active';
        newNotice.Batch_Communication__c = batchComm.Id;
        newNotice.Reminder_Type__c = batchComm.Reminder_Type__c;
        // Add the created Notice__c record to the list
        noticesToCreateforUsale.add(newNotice);
      }
    }
    // Insert the created Notice__c records
    if (!noticesToCreateforUsale.isEmpty()) {
      insert noticesToCreateforUsale;
      System.debug(
        'Inserted ' +
          noticesToCreateforUsale.size() +
          ' Notice records successfully.'
      );
    } else {
      System.debug('No Notice records to insert.');
    }
  }

  global void finish(Database.BatchableContext BC) {
    System.debug('batchCommunicationNoticeUnitSaleBatch finished executing.');

    List<Batch_Communication__c> batchCommunications = new List<Batch_Communication__c>();
    for (Id batchCommId : recordIds) {
      Batch_Communication__c batchCommunication = new Batch_Communication__c();
      batchCommunication.Id = batchCommId;
      batchCommunication.created_notice__c = true;
      batchCommunication.Status__c = 'Completed';
      batchCommunications.add(batchCommunication);
    }
    update batchCommunications;
  }
}