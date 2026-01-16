public with sharing class LeadAssignmentCallCenterAfterInsert implements TriggerAction.AfterInsert {
    public void afterInsert(List<Lead> newLeads) {
        List<Lead> leadsToProcess = new List<Lead>();
        List<Lead> duplicateLeads = new List<Lead>();
        
        // Collect mobile numbers and emails from the leads
        Set<String> leadMobileNumbers = new Set<String>();
        Set<String> leadEmails = new Set<String>();
        
        for (Lead ld : newLeads) {
            if (ld.MobilePhone != null) {
                leadMobileNumbers.add(ld.MobilePhone);
            }
            if (ld.Email != null) {
                leadEmails.add(ld.Email);
            }
        }

        // Find matching contacts
        Map<String, Contact> contactMapByMobile = new Map<String, Contact>();
        Map<String, Contact> contactMapByEmail = new Map<String, Contact>();
        
        if (!leadMobileNumbers.isEmpty() || !leadEmails.isEmpty()) {
            for (Contact con : [
                SELECT Id, MobilePhone, Email, OwnerId
                FROM Contact 
                WHERE MobilePhone IN :leadMobileNumbers 
                   OR Email IN :leadEmails
            ]) {
                if (con.MobilePhone != null) {
                    contactMapByMobile.put(con.MobilePhone, con);
                }
                if (con.Email != null) {
                    contactMapByEmail.put(con.Email, con);
                }
            }
        }
        
        // Identify duplicates and B2C leads
        Map<Id, Lead> leadsToUpdate = new Map<Id, Lead>();
        
        for (Lead ld : newLeads) {
            Boolean isDuplicate = false;
            
            if (ld.MobilePhone != null && contactMapByMobile.containsKey(ld.MobilePhone)) {
                isDuplicate = true;
                leadsToUpdate.put(ld.Id, new Lead(
                    Id = ld.Id,
                    OwnerId = contactMapByMobile.get(ld.MobilePhone).OwnerId,
					Lead_Assigned_To_Sales_Manager__c = 'Yes'
                ));
            }
            if (ld.Email != null && contactMapByEmail.containsKey(ld.Email)) {
                isDuplicate = true;
                leadsToUpdate.put(ld.Id, new Lead(
                    Id = ld.Id,
                    OwnerId = contactMapByEmail.get(ld.Email).OwnerId,
					Lead_Assigned_To_Sales_Manager__c = 'Yes'
                ));
            }
            
            if (!isDuplicate && ld.pfxisvs__Type__c == 'B2C') {
                leadsToProcess.add(ld);
            }
        }
        
        // Update duplicate leads immediately
        if (!leadsToUpdate.isEmpty()) {
            update leadsToUpdate.values();
        }
        
        // Process B2C leads through round-robin
        if (!leadsToProcess.isEmpty()) {
            LeadAssignmentAfterCreate.roundRobinAssignment(leadsToProcess);
        }
    }
}