public with sharing class LeadAssignmentAfterCreate {
    public static void roundRobinAssignment(List<Lead> leadsToProcess) {
        // Create a map for easy updates
        Map<Id, Lead> leadsToUpdate = new Map<Id, Lead>();
        
        // First collect all matching criteria
        Set<String> processTypes = new Set<String>();
        Set<String> assignTos = new Set<String>();
        Set<String> languagePreferences = new Set<String>();
        Set<String> transactionTypes = new Set<String>();
        Set<Boolean> vipFlags = new Set<Boolean>();
        Set<Boolean> brokerFlags = new Set<Boolean>();
        
        for (Lead ld : leadsToProcess) {
            processTypes.add(ld.pfxisvs__Type__c);
            assignTos.add(ld.pfxisvs__Assign_To__c);
            languagePreferences.add(ld.pfxisvs__Language_Preference__c);
            transactionTypes.add(ld.pfxisvs__Transaction_Type__c);
            vipFlags.add(ld.pfxisvs__Customer_Type__c == 'VIP Customers');
            brokerFlags.add(ld.pfxisvs__Customer_Type__c == 'Broker Leads');
        }
        
        // Query schedules once
        List<pfxisvs__Enquiry_Schedule__c> schedules = [
            SELECT Id, pfxisvs__Process_Type__c, pfxisvs__Type__c, 
                   pfxisvs__Language_Preference__c, pfxisvs__Enquiry_Type__c,
                   pfxisvs__Vip__c, pfxisvs__Broker__c, pfxisvs__Property_Advisor__c,
                   pfxisvs__Enquiry_Assigned_Now__c, pfxisvs__Assigned_Leads__c
            FROM pfxisvs__Enquiry_Schedule__c
            WHERE pfxisvs__Active__c = TRUE
              AND pfxisvs__Availability_to_Assign__c = TRUE
              AND pfxisvs__Working_Day__c = TRUE
              AND pfxisvs__Process_Type__c IN :processTypes
              AND pfxisvs__Type__c IN :assignTos
              AND pfxisvs__Language_Preference__c IN :languagePreferences
            ORDER BY pfxisvs__Enquiry_Assigned_Now__c ASC
        ];
        
        // Organize schedules by their criteria
        Map<String, List<pfxisvs__Enquiry_Schedule__c>> scheduleMap = new Map<String, List<pfxisvs__Enquiry_Schedule__c>>();
        for (pfxisvs__Enquiry_Schedule__c s : schedules) {
            String key = s.pfxisvs__Process_Type__c + '|' + s.pfxisvs__Type__c + '|' + 
                         s.pfxisvs__Language_Preference__c + '|' + s.pfxisvs__Enquiry_Type__c + '|' + 
                         s.pfxisvs__Vip__c + '|' + s.pfxisvs__Broker__c;
            
            if (!scheduleMap.containsKey(key)) {
                scheduleMap.put(key, new List<pfxisvs__Enquiry_Schedule__c>());
            }
            scheduleMap.get(key).add(s);
        }
        
        // Track schedule increments
        Map<Id, Integer> scheduleIncrements = new Map<Id, Integer>();
        
        // Process each lead
        for (Lead ld : leadsToProcess) {
            String key = ld.pfxisvs__Type__c + '|' + ld.pfxisvs__Assign_To__c + '|' + 
                          ld.pfxisvs__Language_Preference__c + '|' + ld.pfxisvs__Transaction_Type__c + '|' + 
                          (ld.pfxisvs__Customer_Type__c == 'VIP Customers') + '|' + 
                          (ld.pfxisvs__Customer_Type__c == 'Broker Leads');
            
            if (scheduleMap.containsKey(key) && !scheduleMap.get(key).isEmpty()) {
                // Get the next schedule in round-robin order
                pfxisvs__Enquiry_Schedule__c schedule = scheduleMap.get(key).remove(0);
                scheduleMap.get(key).add(schedule); // Put it back at the end
                
                // Prepare lead update
                leadsToUpdate.put(ld.Id, new Lead(
                    Id = ld.Id,
                    OwnerId = schedule.pfxisvs__Property_Advisor__c
                ));
                
                // Set assignment flags
                if (ld.pfxisvs__Assign_To__c == 'Call Center Agent') {
                    leadsToUpdate.get(ld.Id).pfxisvs__Lead_Assigned_To_Call_Center_Agent__c = 'Yes';
                } else if (ld.pfxisvs__Assign_To__c == 'Sales Manager') {
                    leadsToUpdate.get(ld.Id).pfxisvs__Lead_Assigned_To_Sales_Manager__c = 'Yes';
                } else {
                    leadsToUpdate.get(ld.Id).pfxisvs__Lead_Assigned_To_Relationship_Manager__c = 'Yes';
                }
                
                // Track schedule increments
                if (!scheduleIncrements.containsKey(schedule.Id)) {
                    scheduleIncrements.put(schedule.Id, 0);
                }
                scheduleIncrements.put(schedule.Id, scheduleIncrements.get(schedule.Id) + 1);
            }
        }
        
        // Update leads
        if (!leadsToUpdate.isEmpty()) {
            update leadsToUpdate.values();
        }
        
        // Update schedules with proper increments
        if (!scheduleIncrements.isEmpty()) {
            updateEnquirySchedules(scheduleIncrements);
        }
    }
    
    private static void updateEnquirySchedules(Map<Id, Integer> scheduleIncrements) {
        List<pfxisvs__Enquiry_Schedule__c> schedulesToUpdate = new List<pfxisvs__Enquiry_Schedule__c>();
        
        for (pfxisvs__Enquiry_Schedule__c s : [
            SELECT Id, pfxisvs__Assigned_Leads__c 
            FROM pfxisvs__Enquiry_Schedule__c 
            WHERE Id IN :scheduleIncrements.keySet()
        ]) {
            schedulesToUpdate.add(new pfxisvs__Enquiry_Schedule__c(
                Id = s.Id,
                pfxisvs__Enquiry_Assigned_Now__c = System.now(),
                pfxisvs__Assigned_Leads__c = s.pfxisvs__Assigned_Leads__c + scheduleIncrements.get(s.Id)
            ));
        }
        
        if (!schedulesToUpdate.isEmpty()) {
            update schedulesToUpdate;
        }
    }
}