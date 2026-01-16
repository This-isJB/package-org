/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-11-2024
 * @last modified by  : SREERAM.R
**/
//public with sharing class LeadAssignmentCallCenter implements TriggerAction.BeforeInsert{
//    public void beforeInsert(List<Lead> newLeads){
//        List<Lead> B2C = new List<Lead>();
//        for(Lead ld : newLeads){
//            if(ld.pfxisvs__Type__c == 'B2C'){
//                B2C.add(ld);
//            }        
//        }
//        if(B2C.size() > 0 && B2C != null){
//            pfxisvs.LeadAssignment.roundRobinAssignment(B2C);
//        }
//    }
//}
public with sharing class LeadAssignmentCallCenter implements TriggerAction.BeforeInsert {
    public void beforeInsert(List<Lead> newLeads) {
        List<Lead> B2C = new List<Lead>();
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

        Map<String, Contact> contactMapByMobile = new Map<String, Contact>();
        Map<String, Contact> contactMapByEmail = new Map<String, Contact>();
        
        if (!leadMobileNumbers.isEmpty() || !leadEmails.isEmpty()) {
            List<Contact> existingContacts = [
                SELECT Id, MobilePhone, Email , OwnerId
                FROM Contact 
                WHERE MobilePhone IN :leadMobileNumbers 
                   OR Email IN :leadEmails
            ];
            
            for (Contact con : existingContacts) {
                if (con.MobilePhone != null) {
                    contactMapByMobile.put(con.MobilePhone, con);
                }
                if (con.Email != null) {
                    contactMapByEmail.put(con.Email, con);
                }
            }
        }
        
        // Iterate through leads and check if they match any existing contact
        for (Lead ld : newLeads) {
            Boolean isDuplicate = false;
            
            if (ld.MobilePhone != null && contactMapByMobile.containsKey(ld.MobilePhone)) {
                isDuplicate = true;
               	ld.OwnerId = contactMapByMobile.get(ld.MobilePhone).OwnerId;
            }
            if (ld.Email != null && contactMapByEmail.containsKey(ld.Email)) {
                isDuplicate = true;
                ld.OwnerId = contactMapByEmail.get(ld.Email).OwnerId;
            }
            
            // Skip processing if it's a duplicate
            if (isDuplicate == false && ld.pfxisvs__Type__c == 'B2C') {
                B2C.add(ld);
            }
        }
        
        // Perform round-robin assignment if there are valid B2C leads
        if (B2C.size() > 0) {
            pfxisvs.LeadAssignment.roundRobinAssignment(B2C);
        }
    }
}