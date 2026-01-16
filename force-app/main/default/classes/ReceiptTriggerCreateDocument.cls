/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : Nisha Tony
 * @group             : 
 * @last modified on  : 30-11-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class ReceiptTriggerCreateDocument implements TriggerAction.AfterInsert{
    public void afterInsert(List<Receipt__c> newReceipts) {
        system.debug('Inside ReceiptTriggerCreate Document');

   // String objectType = newReceipts[0].getSObjectType().getDescribe().getName();
  	String objectType = 'Receipt__c';
    System.debug('Trigger is on '+objectType);
    List<Event_Master__c> eventMasters = [
      SELECT Id, Name,Object__c,Document_Master__c,Required__c,Attachment_Required__c,Condition__c, Document_Master__r.Is_Customer_Related__c,
        Document_Master__r.Validate_expiry_date__c,Document_Master__r.Document_Type__c,Document_Master__r.Digital_Sign__c,Display_Order__c
      FROM Event_Master__c 
      WHERE Object__c = :objectType
      WITH USER_MODE
      ];
    System.debug('Queried Events: ' + eventMasters);
    // Initialize a list to hold Event_Master__c records that satisfy conditions
     
    Map<Id, Event_Master__c> eventMastersWithoutConditions = new Map<Id, Event_Master__c>();
    Map<Id, Event_Master__c> eventMastersWithConditions = new Map<Id, Event_Master__c>();
    Set<Event_Master__c> eventMastersToProcess = new Set<Event_Master__c>();
    
    // Categorize Event_Master__c records
    for (Event_Master__c eventMaster : eventMasters) {
        
      if (eventMaster.Condition__c != null) {
        eventMastersWithConditions.put(eventMaster.Id, eventMaster);
      }
      else {
        eventMastersWithoutConditions.put(eventMaster.Id, eventMaster);
      }
    }

    System.debug('Event with condition: ' + eventMastersWithConditions);
    System.debug('Event without condition: ' + eventMastersWithoutConditions);
    // Initialize list to hold accounts satisfying conditions
    List<Receipt__c> ReceiptsSatisfyingConditions = new List<Receipt__c>();// Check conditions for each Event_Master__c
    for (Id eventMasterId : eventMastersWithConditions.keySet()) {
      Event_Master__c eventMaster = eventMastersWithConditions.get(eventMasterId);
      String condition = eventMaster.Condition__c;
  
      System.debug('Processing Event_Master__c Id: ' + eventMasterId + ', condition: ' + condition);
      if (condition != null) {
        // Split conditions at semicolons and trim whitespace
        List<String> conditions = condition.split(';');
         // Initialize a flag to determine if the offer satisfies all conditions
        Boolean satisfiesConditions = true;
        for (Receipt__c receipt :newReceipts ) {
          satisfiesConditions = true; // Reset for each offer
          for (String singleCondition : conditions) {
            List<String> conditionParts = singleCondition.split(' = ');
            if (conditionParts.size() == 2) {
              String conditionField = conditionParts[0].trim();
              String conditionValue = conditionParts[1].trim();
              String ReceiptFieldValue = (String) receipt.get(conditionField);
              System.debug('Condition field: ' + conditionField);
              System.debug('Condition value: ' + conditionValue);
              System.debug('Receipt field value for ' + conditionField + ': ' + ReceiptFieldValue);
              if (ReceiptFieldValue == null || !ReceiptFieldValue.equalsIgnoreCase(conditionValue)) {
                satisfiesConditions = false; // AND condition failed, no need to check further
                break;
              }
            } else {
              System.debug('Invalid condition format: ' + singleCondition);
              satisfiesConditions = false; // Invalid format, skip this offer
              break;
            }
          } 
          if (satisfiesConditions) {
            ReceiptsSatisfyingConditions.add(receipt);
            eventMastersToProcess.add(eventMaster);
            System.debug('Receipt added to satisfying conditions: ' + receipt);
            break; // Move to the next eventMaster after finding a match
          } 
        }
      }  
    }
       //Add Event masters without any conditions
    for (Id eventMasterId : eventMastersWithoutConditions.keySet()) {
      Event_Master__c eventMaster = eventMastersWithoutConditions.get(eventMasterId);
      Id documentMasterId = eventMaster.Document_Master__c;
      for (Receipt__c receipt :newReceipts) {
        
        ReceiptsSatisfyingConditions.add(receipt);
        System.debug('Receipt to be added without condition: ' + receipt);
        eventMastersToProcess.add(eventMaster); 
      }
    }
    System.debug('Event masters to process: ' + eventMastersToProcess);
    Map<String, Document__c> uniqueDocumentMap = new Map<String, Document__c>(); 
    // Create Document__c records for all Event_Master__c records that are required
    for (Event_Master__c eventMaster : eventMastersToProcess) {
      if (eventMaster.Required__c == true) {
          
        Id documentMasterId = eventMaster.Document_Master__c;
           
        if (documentMasterId != null) {
          for (Receipt__c receipt : ReceiptsSatisfyingConditions) {
            // Debug to check which Receipt and Event Master combinations are being processed
            System.debug('Processing Document creation for receipt: ' + receipt.Id + ', receipt Name: ' + receipt.Name +
            ' and Event Master: ' + eventMaster.Id + ', Event Master Name: ' + eventMaster.Name);
            // Construct a unique key for the Receipt-Event pair
            String receiptEventKey = receipt.Id + '-' + eventMaster.Id;
            // Check if this combination is already processed
            if (!uniqueDocumentMap.containsKey(receiptEventKey)) { 
              Document__c doc = new Document__c();
                doc.Receipt__c  = receipt.Id;
                doc.Document_Master__c = documentMasterId;
                doc.Name__c = eventMaster.Name;
                doc.Status__c = 'Document Not Uploaded';
                doc.Is_Customer_Related__c = eventMaster.Document_Master__r.Is_Customer_Related__c;
                doc.Attachment_Required__c = eventMaster.Attachment_Required__c;
                doc.Expiry_Date_Required__c= eventMaster.Document_Master__r.Validate_expiry_date__c;
                doc.Document_Type__c = eventMaster.Document_Master__r.Document_Type__c;
                doc.Digital_Sign__c = eventMaster.Document_Master__r.Digital_Sign__c;
                doc.Display_Order__c = eventMaster.Display_Order__c;
                // Add to the map to track this combination
                uniqueDocumentMap.put(receiptEventKey, doc);
            }
          }
        }
      }
    }
    // Convert the map values to a list for DML operation
    List<Document__c> docsToInsert = new List<Document__c>(uniqueDocumentMap.values());
    // Insert the Document__c records
    if (!docsToInsert.isEmpty()) {
      insert docsToInsert;
    }
    }
}