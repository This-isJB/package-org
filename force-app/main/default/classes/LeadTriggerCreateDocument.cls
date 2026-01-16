public with sharing class LeadTriggerCreateDocument implements TriggerAction.AfterUpdate {
    public void afterUpdate(List<Lead> newLeads, List<Lead> oldLeads) {
        System.debug('Inside leadTriggerHelper.createBrokerAccountDocuments');
        Map<Id, Lead> oldLeadsMap = new Map<Id, Lead>(oldLeads);

        // Filter leads where the flag field is changed to 'Yes'
        List<Lead> leadsWithFlagChangedToYes = new List<Lead>();
        for (Lead newLead : newLeads) {
            Lead oldLead = oldLeadsMap.get(newLead.Id);
            if (newLead.Document_Trigger_Flag__c == 'Yes' && (oldLead.Document_Trigger_Flag__c == null || oldLead.Document_Trigger_Flag__c != 'Yes')) {
                leadsWithFlagChangedToYes.add(newLead);
            }
        }

        // If no leads meet the condition, exit early
        if (leadsWithFlagChangedToYes.isEmpty()) {
            System.debug('No leads with Trigger_Flag__c changed to Yes.');
            return;
        }

        System.debug('Leads with Trigger_Flag__c changed to Yes: ' + leadsWithFlagChangedToYes);

        // Query Event_Master__c records for Lead object
        String objectType = 'Lead';
        System.debug('Trigger is on ' + objectType);

        List<Event_Master__c> eventMasters = [
            SELECT Id, Name, Object__c, Document_Master__c, Required__c, Attachment_Required__c, Condition__c,
                   Document_Master__r.Is_Customer_Related__c, Document_Master__r.Validate_expiry_date__c,
                   Document_Master__r.Document_Type__c, Document_Master__r.Digital_Sign__c, Display_Order__c
            FROM Event_Master__c
            WHERE Object__c = :objectType
            WITH USER_MODE
        ];

        System.debug('Queried Events: ' + eventMasters);

        // Initialize maps for categorizing Event_Master__c records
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

        System.debug('Event with condition: ' + eventMastersWithConditions);
        System.debug('Event without condition: ' + eventMastersWithoutConditions);

        // Filter leads satisfying conditions and process event masters
        List<Lead> leadsSatisfyingConditions = new List<Lead>();

        // Check conditions for each Event_Master__c
        for (Id eventMasterId : eventMastersWithConditions.keySet()) {
            List<Lead> leadsSatisfyingConditionsForCurrentEvent = new List<Lead>(); // Separate list for current event master
            Event_Master__c eventMaster = eventMastersWithConditions.get(eventMasterId);
            String condition = eventMaster.Condition__c;

            System.debug('Processing Event_Master__c Id: ' + eventMasterId + ', condition: ' + condition);
            if (condition != null) {
                // Split conditions at semicolons and trim whitespace
                List<String> conditions = condition.split(';');
                for (Lead lead : leadsWithFlagChangedToYes) {
                    Boolean satisfiesConditions = true; // Initialize flag for AND logic
                    for (String singleCondition : conditions) {
                        List<String> conditionParts = singleCondition.split(' = ');
                        if (conditionParts.size() == 2) {
                            String conditionField = conditionParts[0].trim();
                            String conditionValue = conditionParts[1].trim();
                            String leadFieldValue = (String) lead.get(conditionField);
                            System.debug('Condition field: ' + conditionField);
                            System.debug('Condition value: ' + conditionValue);
                            System.debug('Lead field value for ' + conditionField + ': ' + leadFieldValue);

                            if (leadFieldValue == null || !leadFieldValue.equalsIgnoreCase(conditionValue)) {
                                satisfiesConditions = false; // AND condition failed
                                break;
                            }
                        } else {
                            System.debug('Invalid condition format: ' + singleCondition);
                            satisfiesConditions = false; // Invalid format
                            break;
                        }
                    }
                    if (satisfiesConditions) {
                        leadsSatisfyingConditionsForCurrentEvent.add(lead); // Add to local list
                        eventMastersToProcess.add(eventMaster);
                    }
                }
            }
            leadsSatisfyingConditions.addAll(leadsSatisfyingConditionsForCurrentEvent); // Add to global list
        }

        // Add leads to process for Event_Master__c records without conditions
        for (Id eventMasterId : eventMastersWithoutConditions.keySet()) {
            Event_Master__c eventMaster = eventMastersWithoutConditions.get(eventMasterId);
            for (Lead lead : leadsWithFlagChangedToYes) {
                leadsSatisfyingConditions.add(lead);
                eventMastersToProcess.add(eventMaster);
            }
        }

        System.debug('Leads satisfying conditions: ' + leadsSatisfyingConditions);
        System.debug('Event masters to process: ' + eventMastersToProcess);

        // Create Document__c records
        Map<String, Document__c> uniqueDocumentMap = new Map<String, Document__c>();

        for (Event_Master__c eventMaster : eventMastersToProcess) {
            if (eventMaster.Required__c == true) {
                Id documentMasterId = eventMaster.Document_Master__c;
                if (documentMasterId != null) {
                    for (Lead lead : leadsSatisfyingConditions) {
                        // Construct a unique key for Lead-Event pair
                        String leadEventKey = lead.Id + '-' + eventMaster.Id;
                        if (!uniqueDocumentMap.containsKey(leadEventKey)) {
                            Document__c doc = new Document__c();
                            doc.Lead__c = lead.Id;
                            doc.Document_Master__c = documentMasterId;
                            doc.Name__c = eventMaster.Name;
                            doc.Status__c = 'Document Not Uploaded';
                            doc.Is_Customer_Related__c = eventMaster.Document_Master__r.Is_Customer_Related__c;
                            doc.Attachment_Required__c = eventMaster.Attachment_Required__c;
                            doc.Expiry_Date_Required__c = eventMaster.Document_Master__r.Validate_expiry_date__c;
                            doc.Document_Type__c = eventMaster.Document_Master__r.Document_Type__c;
                            doc.Digital_Sign__c = eventMaster.Document_Master__r.Digital_Sign__c;
                            doc.Display_Order__c = eventMaster.Display_Order__c;
                            uniqueDocumentMap.put(leadEventKey, doc);
                        }
                    }
                }
            }
        }

        // Insert Document__c records
        List<Document__c> docsToInsert = new List<Document__c>(uniqueDocumentMap.values());
        if (!docsToInsert.isEmpty()) {
            insert docsToInsert;
            System.debug('Inserted Document__c records: ' + docsToInsert);
        }
    }
}