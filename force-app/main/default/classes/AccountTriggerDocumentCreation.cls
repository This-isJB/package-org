/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R AND Nisha
 * @group             :
 * @last modified on  : 10-16-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class AccountTriggerDocumentCreation implements TriggerAction.AfterInsert {
  //This after insert helper class method  creates document records for account document checklist.
  public void afterInsert(List<Account> newAccounts) {
    // String objectType = newAccounts[0].getSObjectType().getDescribe().getName();
    String objectType = 'Account';
    List<Event_Master__c> eventMasters = [
      SELECT
        Id,
        Name,
        Object__c,
        Document_Master__c,
        Required__c,
        Attachment_Required__c,
        Condition__c,
        Document_Master__r.Is_Customer_Related__c,
        Document_Master__r.Validate_expiry_date__c,
        Document_Master__r.Digital_Sign__c,
        Display_Order__c
      FROM Event_Master__c
      WHERE Object__c = :objectType
      AND Required__c = true
      WITH USER_MODE
    ];
    // Initialize a list to hold Event_Master__c records that satisfy conditions

    Map<Id, Event_Master__c> eventMastersWithoutConditions = new Map<Id, Event_Master__c>();
    Map<Id, Event_Master__c> eventMastersWithConditions = new Map<Id, Event_Master__c>();
    Set<Event_Master__c> eventMastersToProcess = new Set<Event_Master__c>();

    // Categorize Event_Master__c records
    for (Event_Master__c eventMaster : eventMasters) {
      if (eventMaster.Condition__c != null) {
        eventMastersWithConditions.put(eventMaster.Id, eventMaster);
      } else {
        eventMastersWithoutConditions.put(eventMaster.Id, eventMaster);
      }
    }

    // Initialize list to hold offers satisfying conditions
    List<Account> accountsSatisfyingConditions = new List<Account>();
    for (Id eventMasterId : eventMastersWithConditions.keySet()) {
      Event_Master__c eventMaster = eventMastersWithConditions.get(
        eventMasterId
      );
      String condition = eventMaster.Condition__c;

      if (condition != null) {
        // Split conditions at semicolons and trim whitespace
        List<String> conditions = condition.split(';');
        // Initialize a flag to determine if the offer satisfies all conditions
        Boolean satisfiesConditions = true;
        for (Account account : newAccounts) {
          satisfiesConditions = true; // Reset for each offer
          for (String singleCondition : conditions) {
            List<String> conditionParts = singleCondition.split(' = ');
            if (conditionParts.size() == 2) {
              String conditionField = conditionParts[0].trim();
              String conditionValue = conditionParts[1].trim();
              String accountFieldValue = (String) account.get(conditionField);

              if (
                accountFieldValue == null ||
                !accountFieldValue.equalsIgnoreCase(conditionValue)
              ) {
                satisfiesConditions = false; // AND condition failed, no need to check further
                break;
              }
            } else {
              satisfiesConditions = false; // Invalid format, skip this offer
              break;
            }
          }
          if (satisfiesConditions) {
            accountsSatisfyingConditions.add(account);
            eventMastersToProcess.add(eventMaster);
            break; // Move to the next eventMaster after finding a match
          }
        }
      }
    }

    //Add Event masters without any conditions
    for (Id eventMasterId : eventMastersWithoutConditions.keySet()) {
      Event_Master__c eventMaster = eventMastersWithoutConditions.get(
        eventMasterId
      );
      Id documentMasterId = eventMaster.Document_Master__c;
      for (Account account : newAccounts) {
        accountsSatisfyingConditions.add(account);
        eventMastersToProcess.add(eventMaster);
      }
    }
    // Initialize a map to track unique Offer-Event combinations
    Map<String, Document__c> uniqueDocumentMap = new Map<String, Document__c>();
    // Map to hold accounts that need to be updated
    Map<Id, Account> accountsToUpdate = new Map<Id, Account>();

    // Create Document__c records for all Event_Master__c records that are required
    for (Event_Master__c eventMaster : eventMastersToProcess) {
        Id documentMasterId = eventMaster.Document_Master__c;
        if (documentMasterId != null) {
          for (Account account : accountsSatisfyingConditions) {
            // Construct a unique key for the Offer-Event pair
            String accountEventKey = account.Id + '-' + eventMaster.Id;
            // Check if this combination is already processed
            if (!uniqueDocumentMap.containsKey(accountEventKey)) {
              Document__c doc = new Document__c();
              doc.Account__c = account.Id;
              doc.Document_Master__c = documentMasterId;
              doc.Name__c = eventMaster.Name;
              doc.Status__c = 'Document Not Uploaded';
              doc.Is_Customer_Related__c = eventMaster.Document_Master__r.Is_Customer_Related__c;
              doc.Attachment_Required__c = eventMaster.Attachment_Required__c;
              doc.Expiry_Date_Required__c = eventMaster.Document_Master__r.Validate_expiry_date__c;
              doc.Digital_Sign__c = eventMaster.Document_Master__r.Digital_Sign__c;
              doc.Display_Order__c = eventMaster.Display_Order__c;
              uniqueDocumentMap.put(accountEventKey, doc);
            }
          }
        }
    }
    // Convert the map values to a list for DML operation
    List<Document__c> docsToInsert = new List<Document__c>(
      uniqueDocumentMap.values()
    );
    if (!docsToInsert.isEmpty()) {
      database.insert(docsToInsert,AccessLevel.USER_MODE);
    }
  }
}