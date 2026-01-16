@isTest
public class LeadAssignmentCallCenterAfterUpdateTest {
    
    @testSetup
    static void setupData() {
        // Create a Contact with matching email/mobile for duplicate test
        Contact con = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Email = 'test@example.com',
            MobilePhone = '1234567890'
        );
        insert con;
    }

    @isTest
    static void testDuplicateLeadAssignment() {
        // Create a Lead that will match the contact by email
        Lead lead = new Lead(
            LastName = 'Test Lead',
            Company = 'Test Company',
            Email = 'test@example.com',  // Matching email
            MobilePhone = '1234567890',  // Matching mobile
            pfxisvs__Type__c = 'B2C',
            DPG_Lead_Reassignment__c = false
        );
        insert lead;

        // Capture old values
        Lead oldLead = lead.clone(false, true, false, false);
        oldLead.DPG_Lead_Reassignment__c = false;

        // Update DPG_Lead_Reassignment__c to true
        lead.DPG_Lead_Reassignment__c = true;
        Test.startTest();
        update lead;
        Test.stopTest();

        // Re-fetch the lead and check updated values
        Lead updatedLead = [SELECT Id, OwnerId, Lead_Assigned_To_Sales_Manager__c FROM Lead WHERE Id = :lead.Id];
        System.assertEquals('Yes', updatedLead.Lead_Assigned_To_Sales_Manager__c, 'Lead should be marked as assigned to sales manager');
        System.assertNotEquals(UserInfo.getUserId(), updatedLead.OwnerId, 'Lead owner should have changed (matched contact owner)');
    }

    @isTest
    static void testRoundRobinAssignment() {
        // Mock LeadAssignmentAfterCreate if needed, or just test basic flow

        // Create a B2C Lead that does NOT match any contact
        Lead lead = new Lead(
            LastName = 'RoundRobin Lead',
            Company = 'Another Company',
            Email = 'unique_email@example.com',
            MobilePhone = '9999999999',
            pfxisvs__Type__c = 'B2C',
            DPG_Lead_Reassignment__c = false
        );
        insert lead;

        // Update DPG_Lead_Reassignment__c to true
        lead.DPG_Lead_Reassignment__c = true;

        Test.startTest();
        update lead;
        Test.stopTest();

        // Can't assert owner directly unless roundRobinAssignment sets known owner,
        // but can check that Lead_Assigned_To_Sales_Manager__c was not set (since it's not a duplicate)
        Lead updatedLead = [SELECT Id, Lead_Assigned_To_Sales_Manager__c FROM Lead WHERE Id = :lead.Id];
        System.assertEquals(null, updatedLead.Lead_Assigned_To_Sales_Manager__c, 'Lead should not be marked as duplicate');
    }
}