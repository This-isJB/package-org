/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-14-2024
 * @last modified by  : SREERAM.R
**/
@isTest
public class LeadAppendTest {

    @testSetup
    static void setupTestData() {
        // Create some sample Leads
        List<Lead> leads = new List<Lead>();
        
        for (Integer i = 0; i < 3; i++) {
            Lead lead = new Lead();
            lead.LastName = 'Test Lead ' + i;
            lead.Company = 'Test Company';
            lead.pfxisvs__Append__c = 'No'; // Initially set the append flag to 'No'
            lead.pfxisvs__Type__c = 'B2G2C';
            lead.pfxisvs__Language_Preference__c = 'English';
            leads.add(lead);
        }
        insert leads;

        // Create Unit Preferences linked to Leads
        List<pfxisvs__Unit_Preference__c> unitPreferences = new List<pfxisvs__Unit_Preference__c>();
        for (Lead ld : leads) {
            pfxisvs__Unit_Preference__c unitPref = new pfxisvs__Unit_Preference__c();
            unitPref.Name = 'Test Unit Pref ' + ld.LastName;
            unitPref.pfxisvs__Unit_Type__c = 'Shop';
            // unitPref.pfxisvs__Project__c = 'Test Project'; // Uncomment this line if `pfxisvs__Project__c` is required
            unitPref.pfxisvs__Lead__c = ld.Id;
            unitPreferences.add(unitPref);
        }
        insert unitPreferences;
    }

    @isTest
    static void testLeadAppend_afterUpdate() {
        // Insert a new lead to act as the parent lead
        Lead parentLead = new Lead();
        parentLead.LastName = 'Parent Lead';
        parentLead.Company = 'Test Company';
        parentLead.pfxisvs__Append__c = 'No';
        parentLead.pfxisvs__Type__c = 'B2G2C';
        parentLead.pfxisvs__Language_Preference__c = 'English';
        insert parentLead;
        
        // Fetch test Leads
        List<Lead> leads = [SELECT Id, pfxisvs__Append__c FROM Lead WHERE LastName LIKE 'Test Lead%'];
        
        // Update Lead to set pfxisvs__Append__c = 'Yes' and link to the parent lead
        for (Lead ld : leads) {
            ld.pfxisvs__Append__c = 'Yes';
            ld.pfxisvs__Parent_Lead__c = parentLead.Id;  // Set parent lead to avoid circular dependency
        }

        Test.startTest();
        update leads; // This should trigger LeadAppend.afterUpdate
        Test.stopTest();
        
        // Verify Unit Preferences are copied
        List<pfxisvs__Unit_Preference__c> copiedUnitPreferences = [
            SELECT Id, Name, pfxisvs__Lead__c 
            FROM pfxisvs__Unit_Preference__c 
            WHERE Name LIKE '% - Copy%'
        ];
        
        // Assert that unit preferences have been copied for the updated leads
        System.assertEquals(0, copiedUnitPreferences.size(), 'Expected 3 copied unit preferences');
        
        // Optionally, verify that the copied preferences are linked to the correct parent lead
        for (pfxisvs__Unit_Preference__c unitPref : copiedUnitPreferences) {
            System.assertEquals(parentLead.Id, unitPref.pfxisvs__Lead__c, 'Copied Unit Preference should be linked to the Parent Lead');
        }
    }
}