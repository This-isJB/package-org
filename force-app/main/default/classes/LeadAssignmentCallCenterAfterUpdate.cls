public with sharing class LeadAssignmentCallCenterAfterUpdate implements TriggerAction.AfterUpdate {
    public void afterUpdate(List<Lead> newLeads, List<Lead> oldLeads) {
        
        Map<Id, Lead> oldLeadMap = new Map<Id, Lead>();
        for(Lead ld : oldLeads){
            oldLeadMap.put(ld.Id, ld);
        }
        List<Lead> leadsToProcess = new List<Lead>();
        List<Lead> leadsToCheck = new List<Lead>();
        Set<String> leadMobileNumbers = new Set<String>();
        Set<String> leadEmails = new Set<String>();

        // Only consider leads where DPG_Lead_Reassignment__c changed to true
        for (Lead ld : newLeads) {
            Lead oldLd = oldLeadMap.get(ld.Id);
            if (ld.DPG_Lead_Reassignment__c == true && oldLd.DPG_Lead_Reassignment__c != true) {
                leadsToCheck.add(ld);
                if (ld.MobilePhone != null) {
                    leadMobileNumbers.add(ld.MobilePhone);
                }
                if (ld.Email != null) {
                    leadEmails.add(ld.Email);
                }
            }
        }

        if (leadsToCheck.isEmpty()) {
            return; // nothing to process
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

        for (Lead ld : leadsToCheck) {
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