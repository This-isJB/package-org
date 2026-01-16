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
global class batchCommunicationNoticebatch implements Database.Batchable<sObject> {
  global Set<Id> recordIds;
  global batchCommunicationNoticebatch(Set<Id> ids) {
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
    List<Notice__c> noticesToCreateforPPI = new List<Notice__c>();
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
    /*
        for (Payment_Plan_Item__c ppItem : paymentPlanItem) {
            if (ppItem.Batch_Communication__c != null) {
                batchCommunicationMap.put(ppItem.Batch_Communication__c, null);
            }
            //Get all fields from batch communication record you want to map
            batchCommunicationMap.putAll([SELECT Id, Notice_For__c,Name,Notification_For__c,Notification_Type__c,Type__c  FROM Batch_Communication__c WHERE Id IN :batchCommunicationMap.keySet()]);
        }
        */
    // Iterate over Payment_Plan_Item__c records and create Notice__c records
    for (Payment_Plan_Item__c ppItem : paymentPlanItem) {
      if (
        ppItem.Batch_Communication__c != null &&
        batchCommunicationMap.containsKey(ppItem.Batch_Communication__c)
      ) {
        Batch_Communication__c batchComm = batchCommunicationMap.get(
          ppItem.Batch_Communication__c
        );
        // Create new Notice__c instance and map fields
        Notice__c newNotice = new Notice__c();
        newNotice.Type__c = batchComm.Notice_For__c;
        newNotice.Corporate_Customer__c = ppItem.Customer_Account__c;
        newNotice.Primary_Contact__c = ppItem.Contact__c;
        newNotice.Unit__c = ppItem.Units__c;
        newNotice.Payment_Plan_Item__c = ppItem.Id;
        newNotice.Status__c = 'Active';
        newNotice.Batch_Communication__c = batchComm.Id;
        newNotice.Reminder_Type__c = batchComm.Reminder_Type__c;
        // Add the created Notice__c record to the list
        noticesToCreateforPPI.add(newNotice);
      }
    }
    // Insert the created Notice__c records
    if (!noticesToCreateforPPI.isEmpty()) {
      insert noticesToCreateforPPI;
      System.debug(
        'Inserted ' +
          noticesToCreateforPPI.size() +
          ' Notice records successfully.'
      );
    } else {
      System.debug('No Notice records to insert.');
    }
  }

  global void finish(Database.BatchableContext BC) {
    System.debug('batchCommunicationNoticebatch finished executing.');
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