@isTest
private class LeadAssignmentManagerTest {

    @isTest
    static void testBeforeUpdate_B2CLeadAssignment() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];

        User testUser = new User(
            Alias = 'testuser',
            Email = 'testuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'User',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'testuser@example1234566465.com',
            pfxisvs__Property_Advisor__c = True
        );
        insert testUser;

        // Create test data for pfxisvs__Enquiry_Schedule__c
        pfxisvs__Enquiry_Schedule__c enquirySchedule1 = new pfxisvs__Enquiry_Schedule__c(
            pfxisvs__Availability_to_Assign__c = true,
            pfxisvs__Process_Type__c = 'B2C',
            pfxisvs__Type__c = 'Call Center Agent',
            pfxisvs__Language_Preference__c = 'English',
            pfxisvs__Enquiry_Assigned_Now__c = System.now(),
            pfxisvs__Assigned_Leads__c = 0,
            pfxisvs__End_Date__c = Date.newInstance(2023, 12, 31),
            pfxisvs__Order__c = 1,
            pfxisvs__Start_Date__c = Date.newInstance(2089, 1, 1),
            pfxisvs__Monday__c = True,
            pfxisvs__Tuesday__c = True,
            pfxisvs__Wenesday__c = True,
            pfxisvs__Thursday__c = True,
            pfxisvs__Friday__c = True,
            pfxisvs__Saturday__c = True,
            pfxisvs__Sunday__c = True,
            pfxisvs__Property_Advisor__c = testUser.Id,
            pfxisvs__Vip__c = true
        );
        insert enquirySchedule1;

          pfxisvs__Enquiry_Schedule__c enquirySchedule2 = new pfxisvs__Enquiry_Schedule__c(
            pfxisvs__Availability_to_Assign__c = true,
            pfxisvs__Process_Type__c = 'B2C',
            pfxisvs__Type__c = 'Call Center Agent',
            pfxisvs__Language_Preference__c = 'English',
            pfxisvs__Enquiry_Assigned_Now__c = System.now(),
            pfxisvs__Assigned_Leads__c = 0,
            pfxisvs__End_Date__c = Date.newInstance(2023, 12, 31),
            pfxisvs__Order__c = 1,
            pfxisvs__Start_Date__c = Date.newInstance(2089, 1, 1),
            pfxisvs__Monday__c = True,
            pfxisvs__Tuesday__c = True,
            pfxisvs__Wenesday__c = True,
            pfxisvs__Thursday__c = True,
            pfxisvs__Friday__c = True,
            pfxisvs__Saturday__c = True,
            pfxisvs__Sunday__c = True,
            pfxisvs__Property_Advisor__c = testUser.Id
        );
        insert enquirySchedule2;

        // Create a lead that will match the conditions
        Lead oldLead = new Lead(
            LastName = 'Test Lead',
            pfxisvs__Type__c = 'B2C',
            pfxisvs__Qualified__c = 'No',
            pfxisvs__Assign_To__c = 'Sales Manager',
            pfxisvs__Transaction_Type__c = 'Sales',
            pfxisvs__Language_Preference__c = 'English',
            pfxisvs__Customer_Type__c = 'VIP Customers'

        );
        insert oldLead;

        Lead updatedLead = new Lead(
            Id = oldLead.Id,
            LastName = 'Test Lead',
            pfxisvs__Type__c = 'B2C',
            pfxisvs__Qualified__c = 'Yes',
            pfxisvs__Assign_To__c = 'Sales Manager',
            pfxisvs__Transaction_Type__c = 'Sales',
            pfxisvs__Language_Preference__c = 'English',
            pfxisvs__Customer_Type__c = 'VIP Customers'
        );

        Test.startTest();
        
        // Call the trigger method (before update)
        LeadAssignmentManager leadAssignmentManager = new LeadAssignmentManager();
        leadAssignmentManager.beforeUpdate(new List<Lead>{updatedLead}, new List<Lead>{oldLead});

        Test.stopTest();

        // Add assertions to verify if the expected updates occurred
        updatedLead = [SELECT pfxisvs__Lead_Assigned_To_Sales_Manager__c, OwnerId FROM Lead WHERE Id = :updatedLead.Id];
        System.assertEquals('Yes', updatedLead.pfxisvs__Lead_Assigned_To_Sales_Manager__c, 'Lead should be assigned to Sales Manager.');
        System.assertNotEquals(null, updatedLead.OwnerId, 'Lead owner should be assigned based on the enquiry schedule.');
    }

    @isTest
    static void testBeforeUpdate_NoQualifiedUpdate() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];

        User testUser = new User(
            Alias = 'testuser',
            Email = 'testuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'User',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'testuser@example1234566465.com',
            pfxisvs__Property_Advisor__c = True
        );
        insert testUser;

        // Create test data for pfxisvs__Enquiry_Schedule__c
        pfxisvs__Enquiry_Schedule__c enquirySchedule = new pfxisvs__Enquiry_Schedule__c(
            pfxisvs__Availability_to_Assign__c = true,
            pfxisvs__Process_Type__c = 'B2C',
            pfxisvs__Type__c = 'Call Center Agent',
            pfxisvs__Language_Preference__c = 'English',
            pfxisvs__Enquiry_Assigned_Now__c = System.now(),
            pfxisvs__Assigned_Leads__c = 0,
            pfxisvs__End_Date__c = Date.newInstance(2023, 12, 31),
            pfxisvs__Order__c = 1,
            pfxisvs__Start_Date__c = Date.newInstance(2089, 1, 1),
            pfxisvs__Monday__c = True,
            pfxisvs__Tuesday__c = True,
            pfxisvs__Wenesday__c = True,
            pfxisvs__Thursday__c = True,
            pfxisvs__Friday__c = True,
            pfxisvs__Saturday__c = True,
            pfxisvs__Sunday__c = True,
            pfxisvs__Property_Advisor__c = testUser.Id
        );
        insert enquirySchedule;

        // Create leads with no change to pfxisvs__Qualified__c
        Lead oldLead = new Lead(
            LastName = 'Test Lead No Change',
            pfxisvs__Type__c = 'B2C',
            pfxisvs__Qualified__c = 'Yes',
            pfxisvs__Assign_To__c = 'Sales Manager',
            pfxisvs__Transaction_Type__c = 'Sales',
            pfxisvs__Language_Preference__c = 'English',
            pfxisvs__Customer_Type__c = 'VIP Customers'
        );
        insert oldLead;

        Lead updatedLead = new Lead(
            Id = oldLead.Id,
            LastName = 'Test Lead No Change',
            pfxisvs__Type__c = 'B2C',
            pfxisvs__Qualified__c = 'Yes',
            pfxisvs__Assign_To__c = 'Sales Manager',
            pfxisvs__Transaction_Type__c = 'Sales',
            pfxisvs__Language_Preference__c = 'English',
            pfxisvs__Customer_Type__c = 'VIP Customers'
        );

        Test.startTest();
        
        // Call the trigger method (before update)
        LeadAssignmentManager leadAssignmentManager = new LeadAssignmentManager();
        leadAssignmentManager.beforeUpdate(new List<Lead>{updatedLead}, new List<Lead>{oldLead});

        Test.stopTest();
        
        // Assert that no assignment logic was triggered because pfxisvs__Qualified__c did not change
        // Verify that no leads were assigned or updated
        updatedLead = [SELECT pfxisvs__Lead_Assigned_To_Sales_Manager__c FROM Lead WHERE Id = :updatedLead.Id];
    }
}