/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : Nisha Tony
 * @group             : 
 * @last modified on  : 30-12-2024
 * @last modified by  : Nisha Tony
**/
public with sharing class UnitSaleTriggerDocument implements TriggerAction.AfterInsert {

    public void afterInsert(List<Unit_Sale__c> newUnitSales) {
        System.debug('Inside UnitSaleTriggerDocument afterInsert');

        String objectType = 'Unit_Sale__c';
        System.debug('Trigger is on ' + objectType);

        // Query Event_Master__c records for Unit_Sale__c
        List<Event_Master__c> eventMasters = [
            SELECT Id, Name, Object__c, Document_Master__c, Required__c, 
                   Attachment_Required__c, Condition__c, 
                   Document_Master__r.Is_Customer_Related__c,
                   Document_Master__r.Validate_expiry_date__c, 
                   Document_Master__r.Document_Type__c, 
                   Document_Master__r.Digital_Sign__c, Display_Order__c
            FROM Event_Master__c
            WHERE Object__c = :objectType
            WITH USER_MODE
        ];
        System.debug('Queried Events: ' + eventMasters);

        // Separate events with and without conditions
        Map<Id, Event_Master__c> eventMastersWithoutConditions = new Map<Id, Event_Master__c>();
        Map<Id, Event_Master__c> eventMastersWithConditions = new Map<Id, Event_Master__c>();
        Set<Event_Master__c> eventMastersToProcess = new Set<Event_Master__c>();

        for (Event_Master__c eventMaster : eventMasters) {
            if (eventMaster.Condition__c != null) {
                eventMastersWithConditions.put(eventMaster.Id, eventMaster);
            } else {
                eventMastersWithoutConditions.put(eventMaster.Id, eventMaster);
            }
        }
        System.debug('Event with condition: ' + eventMastersWithConditions);
        System.debug('Event without condition: ' + eventMastersWithoutConditions);

        // Validate conditions for events with conditions
        List<Unit_Sale__c> unitSalesSatisfyingConditions = new List<Unit_Sale__c>();
        
        for (Id eventMasterId : eventMastersWithConditions.keySet()) {
            Event_Master__c eventMaster = eventMastersWithConditions.get(eventMasterId);
            String condition = eventMaster.Condition__c;
            System.debug('Processing Event_Master__c Id: ' + eventMasterId + ', condition: ' + condition);

            if (condition != null) {
                // Split conditions at semicolons and trim whitespace
                List<String> conditions = condition.split(';');
                // Initialize a flag to determine if the offer satisfies all conditions
                Boolean satisfiesConditions;
                for (Unit_Sale__c unitSale : newUnitSales) {
                    satisfiesConditions = true;
                    for (String singleCondition : conditions) {
                        List<String> conditionParts = singleCondition.split(' = ');
                        if (conditionParts.size() == 2) {
                            String conditionField = conditionParts[0].trim();
                            String conditionValue = conditionParts[1].trim();
                            String unitSaleFieldValue = (String) unitSale.get(conditionField);
                            if (unitSaleFieldValue == null || !unitSaleFieldValue.equalsIgnoreCase(conditionValue)) {
                                satisfiesConditions = false;
                                break;
                            }
                        } else {
                            System.debug('Invalid condition format: ' + singleCondition);
                            satisfiesConditions = false;
                            break;
                        }
                    }
                    if (satisfiesConditions) {
                        unitSalesSatisfyingConditions.add(unitSale);
                        eventMastersToProcess.add(eventMaster);
                        break;
                    }
                }
            }
        }

        // Add events without conditions
        for (Id eventMasterId : eventMastersWithoutConditions.keySet()) {
            Event_Master__c eventMaster = eventMastersWithoutConditions.get(eventMasterId);
            Id documentMasterId = eventMaster.Document_Master__c;
            for (Unit_Sale__c unitSale : newUnitSales) {
                unitSalesSatisfyingConditions.add(unitSale);
                eventMastersToProcess.add(eventMaster);
            }
        }

        System.debug('Event masters to process: ' + eventMastersToProcess);

        // Create Document__c records
        Map<String, Document__c> uniqueDocumentMap = new Map<String, Document__c>();
        for (Event_Master__c eventMaster : eventMastersToProcess) {
            if (eventMaster.Required__c == true) {
                Id documentMasterId = eventMaster.Document_Master__c;
                if (documentMasterId != null) {
                    for (Unit_Sale__c unitSale : unitSalesSatisfyingConditions) {
                        String unitSaleEventKey = unitSale.Id + '-' + eventMaster.Id;
                        // Check if this combination is already processed
                        if (!uniqueDocumentMap.containsKey(unitSaleEventKey)) {
                            Document__c doc = new Document__c();
                            doc.Unit_Sale__c = unitSale.Id;
                            doc.Document_Master__c = documentMasterId;
                            doc.Name__c = eventMaster.Name;
                            doc.Status__c = 'Document Not Uploaded';
                            doc.Is_Customer_Related__c = eventMaster.Document_Master__r.Is_Customer_Related__c;
                            doc.Attachment_Required__c = eventMaster.Attachment_Required__c;
                            doc.Expiry_Date_Required__c = eventMaster.Document_Master__r.Validate_expiry_date__c;
                            doc.Document_Type__c = eventMaster.Document_Master__r.Document_Type__c;
                            doc.Digital_Sign__c = eventMaster.Document_Master__r.Digital_Sign__c;
                            doc.Display_Order__c = eventMaster.Display_Order__c;
                            uniqueDocumentMap.put(unitSaleEventKey, doc);
                        }
                    }
                }
            }
        }

        List<Document__c> docsToInsert = new List<Document__c>(uniqueDocumentMap.values());
        if (!docsToInsert.isEmpty()) {
            insert docsToInsert;
        }
    }
}