/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-14-2024
 * @last modified by  : SREERAM.R
**/
// public with sharing class AppendLeadHandler {
//     public static void copyUnitPreferences(List<Lead> leadsToProcess) {
//         List<pfxisvs__Unit_Preference__c> unitPreferencesToInsert = new List<pfxisvs__Unit_Preference__c>();

//         // Collect the Lead IDs
//         Set<Id> leadIds = new Set<Id>();
//         for (Lead ld : leadsToProcess) {
//             leadIds.add(ld.Id);
//         }

//         List<Opportunity> opportunities = [
//     SELECT Opportunity.Id, Opportunity.Name, Opportunity.StageName 
//     FROM OpportunityContactRole 
//     WHERE ContactId = :contactId
// ];

//         // Query existing Unit Preferences linked to the Leads
//         List<pfxisvs__Unit_Preference__c> existingUnitPreferences = [
//             SELECT Id, Name,pfxisvs__Unit_Type__c,pfxisvs__Project__c, pfxisvs__Lead__c
//             FROM pfxisvs__Unit_Preference__c
//             WHERE pfxisvs__Lead__c IN :leadIds
//         ];

//         // Loop through Leads and copy Unit Preferences
//         for (Lead lead : leadsToProcess) {
//             for (pfxisvs__Unit_Preference__c unitPref : existingUnitPreferences) {
//                 if (unitPref.pfxisvs__Lead__c == lead.Id) {
//                     // Create a new Unit Preference record
//                     pfxisvs__Unit_Preference__c newUnitPreference = new pfxisvs__Unit_Preference__c();
//                     newUnitPreference.Name = unitPref.Name + ' - Copy';
//                     newUnitPreference.pfxisvs__Unit_Type__c = unitPref.pfxisvs__Unit_Type__c;
//                     newUnitPreference.pfxisvs__Project__c = unitPref.pfxisvs__Project__c;
//                     // Set the pfxisvs__Parent_Lead__c lookup field to the current lead
//                     newUnitPreference.pfxisvs__Lead__c = lead.pfxisvs__Parent_Lead__c;

//                     unitPreferencesToInsert.add(newUnitPreference);
//                 }
//             }
//         }

//         // Insert new Unit Preferences
//         if (!unitPreferencesToInsert.isEmpty()) {
//             try {
//                 insert unitPreferencesToInsert;
//                 System.debug('Unit Preferences copied successfully.');
//             } catch (DmlException e) {
//                 System.debug('Error copying Unit Preferences: ' + e.getMessage());
//             }
//         }
//     }
// }
public with sharing class AppendLeadHandler {
    public static void copyUnitPreferences(List<Lead> leadsToProcess) {
        List<pfxisvs__Unit_Preference__c> unitPreferencesToInsert = new List<pfxisvs__Unit_Preference__c>();

        // Collect the Lead IDs
        Set<Id> leadIds = new Set<Id>();
        for (Lead ld : leadsToProcess) {
            leadIds.add(ld.Id);
        }

        // Query existing Unit Preferences linked to the Leads
        List<pfxisvs__Unit_Preference__c> existingUnitPreferences = [
            SELECT Id, Name, pfxisvs__Unit_Type__c, pfxisvs__Project__c, pfxisvs__Lead__c
            FROM pfxisvs__Unit_Preference__c
            WHERE pfxisvs__Lead__c IN :leadIds
        ];

        // Loop through Leads and copy Unit Preferences
        for (Lead lead : leadsToProcess) {
            for (pfxisvs__Unit_Preference__c unitPref : existingUnitPreferences) {
                if (unitPref.pfxisvs__Lead__c == lead.Id) {
                    // Create a new Unit Preference record
                    pfxisvs__Unit_Preference__c newUnitPreference = new pfxisvs__Unit_Preference__c();
                    newUnitPreference.Name = unitPref.Name + ' - Copy';
                    newUnitPreference.pfxisvs__Unit_Type__c = unitPref.pfxisvs__Unit_Type__c;
                    newUnitPreference.pfxisvs__Project__c = unitPref.pfxisvs__Project__c;
                    
                    // Check if the Parent Lead exists
                    if (lead.pfxisvs__Parent_Lead__c != null) {
                        // Set the pfxisvs__Parent_Lead__c lookup field to the current lead's parent lead
                        newUnitPreference.pfxisvs__Lead__c = lead.pfxisvs__Parent_Lead__c;
                        System.debug('Linked Unit Preference to Parent Lead: ' + lead.pfxisvs__Parent_Lead__c);
                    }
                    // If Parent Lead is null, check if Parent Opportunity is populated
                    else if (lead.pfxisvs__Parent_Opportunity__c != null) {
                        // Link to the opportunity
                        newUnitPreference.pfxisvs__Opportunity__c = lead.pfxisvs__Parent_Opportunity__c;
                        System.debug('Linked Unit Preference to Parent Opportunity: ' + lead.pfxisvs__Parent_Opportunity__c);
                    } else {
                        System.debug('No Parent Lead or Opportunity found for Lead: ' + lead.Id);
                    }

                    unitPreferencesToInsert.add(newUnitPreference);
                }
            }
        }

        // Insert new Unit Preferences
        if (!unitPreferencesToInsert.isEmpty()) {
            try {
                insert unitPreferencesToInsert;
                System.debug('Unit Preferences copied successfully.');
            } catch (DmlException e) {
                System.debug('Error copying Unit Preferences: ' + e.getMessage());
            }
        }
    }
}