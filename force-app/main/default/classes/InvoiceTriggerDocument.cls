/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : Nisha Tony
 * @group             : 
 * @last modified on  : 30-11-2024
 * @last modified by  : Nisha Tony
**/
public with sharing class InvoiceTriggerDocument implements TriggerAction.AfterInsert{
    public void afterInsert(List<Invoice__c> newInvoices) {
    	system.debug('Inside InvoiceTriggerCreate Document');  
        String objectType = 'Invoice__c';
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
    		List<Invoice__c> InvoicesSatisfyingConditions = new List<Invoice__c>();// Check conditions for each Event_Master__c
        	for (Id eventMasterId : eventMastersWithConditions.keySet()) {
      			Event_Master__c eventMaster = eventMastersWithConditions.get(eventMasterId);
      			String condition = eventMaster.Condition__c;
  
      			System.debug('Processing Event_Master__c Id: ' + eventMasterId + ', condition: ' + condition);
      			if (condition != null) {
        		// Split conditions at semicolons and trim whitespace
        		List<String> conditions = condition.split(';');
         		// Initialize a flag to determine if the offer satisfies all conditions
        		Boolean satisfiesConditions = true;
        		for (Invoice__c invoice :newInvoices ) {
          			satisfiesConditions = true; // Reset for each offer
          			for (String singleCondition : conditions) {
            			List<String> conditionParts = singleCondition.split(' = ');
            			if (conditionParts.size() == 2) {
              			String conditionField = conditionParts[0].trim();
              			String conditionValue = conditionParts[1].trim();
              			String InvoiceFieldValue = (String) invoice.get(conditionField);
              			System.debug('Condition field: ' + conditionField);
              			System.debug('Condition value: ' + conditionValue);
              			System.debug('Offer field value for ' + conditionField + ': ' + InvoiceFieldValue);
              			if (InvoiceFieldValue == null || !InvoiceFieldValue.equalsIgnoreCase(conditionValue)) {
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
            			InvoicesSatisfyingConditions.add(invoice);
            			eventMastersToProcess.add(eventMaster);
            			System.debug('Invoice added to satisfying conditions: ' + invoice);
            			break; // Move to the next eventMaster after finding a match
          				} 
        			}
      			}  
    		}
        	//Add Event masters without any conditions
        	for (Id eventMasterId : eventMastersWithoutConditions.keySet()) {
      			Event_Master__c eventMaster = eventMastersWithoutConditions.get(eventMasterId);
      			Id documentMasterId = eventMaster.Document_Master__c;
      			for (Invoice__c invoice : newInvoices) {
        			InvoicesSatisfyingConditions.add(invoice);
        			System.debug('Invoice to be added without condition: ' + invoice);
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
          		for (Invoice__c invoice : invoicesSatisfyingConditions) {
            	// Debug to check which Offer and Event Master combinations are being processed
            	
            	// Construct a unique key for the invoice-Event pair
            	String InvoiceEventKey = invoice.Id + '-' + eventMaster.Id;
            	// Check if this combination is already processed
            		if (!uniqueDocumentMap.containsKey(InvoiceEventKey)) { 
                        Document__c doc = new Document__c();
                        doc.Invoice__c  = invoice.Id;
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
                        uniqueDocumentMap.put(InvoiceEventKey, doc);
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