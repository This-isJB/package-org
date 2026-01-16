/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : Nisha Tony
 * @group             : 
 * @last modified on  : 28-01-2025
 * @last modified by  : Nisha Tony
**/
@isTest
public class TestBrokerAgencyAssignment {
    @isTest
    static void testRoundRobinAssignment() {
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
            UserName = 'testuser@example123456789.com',
            pfxisvs__Property_Advisor__c = True
        );
        insert testUser;
        // Create some test Enquiry Schedule records to be used in the tests
        // Create Enquiry Schedules
        List<pfxisvs__Enquiry_Schedule__c> enquirySchedules = new List<pfxisvs__Enquiry_Schedule__c>{
            new pfxisvs__Enquiry_Schedule__c(
                pfxisvs__Availability_to_Assign__c = true,
                pfxisvs__Type__c = 'Broker Agency',
                pfxisvs__Property_Advisor__c = testUser.Id,
                pfxisvs__Assigned_Leads__c = 0,
                pfxisvs__Start_Date__c = Date.newInstance(2025, 1, 1),
                pfxisvs__End_Date__c= Date.newInstance(2029, 12, 31),
                pfxisvs__Order__c = 1,
                pfxisvs__Monday__c = True,
                pfxisvs__Tuesday__c = True,
                pfxisvs__Wenesday__c = True,
                pfxisvs__Thursday__c = True,
                pfxisvs__Friday__c = True,
                pfxisvs__Saturday__c = True,
                pfxisvs__Sunday__c = True,
                pfxisvs__Language_Preference__c = 'English'
                ),
            new pfxisvs__Enquiry_Schedule__c(
                pfxisvs__Availability_to_Assign__c = true,
                pfxisvs__Type__c = 'Broker Agency',
                pfxisvs__Property_Advisor__c = testUser.Id,
                pfxisvs__Start_Date__c = Date.newInstance(2025, 1, 1),
                pfxisvs__End_Date__c= Date.newInstance(2029, 12, 31),
                pfxisvs__Assigned_Leads__c = 0,
                pfxisvs__Order__c = 2,
                pfxisvs__Monday__c = True,
                pfxisvs__Tuesday__c = True,
                pfxisvs__Wenesday__c = True,
                pfxisvs__Thursday__c = True,
                pfxisvs__Friday__c = True,
                pfxisvs__Saturday__c = True,
                pfxisvs__Sunday__c = True,
                pfxisvs__Language_Preference__c = 'English'
            )
        };
        insert enquirySchedules;
    
        // Create Test Accounts
        List<Account> accounts = new List<Account>{
            new Account(Name = 'Broker Account 1', Type = 'Broker'),
            new Account(Name = 'Non-Broker Account', Type = 'Customer'),
            new Account(Name = 'Broker Account 2', Type = 'Broker')
        };

        // Test Round-Robin Assignment
        Test.startTest();
        insert accounts;
        Test.stopTest();

        // Verify Assignments
        List<Account> assignedAccounts = [
            SELECT Id, OwnerId, pfxisvs__Broker_Agency_Assigned__c
            FROM Account
            WHERE Type = 'Broker'
        ];
        System.assertEquals(2, assignedAccounts.size(), 'Only Broker accounts should be assigned');
        for (Account acct : assignedAccounts) {
            System.assertNotEquals(null, acct.OwnerId, 'OwnerId should be set for assigned accounts');
            System.assertEquals('Yes', acct.pfxisvs__Broker_Agency_Assigned__c, 'Broker Agency Assignment flag should be Yes');
        }

        // Verify Enquiry Schedule Updates
        List<pfxisvs__Enquiry_Schedule__c> updatedSchedules = [
            SELECT Id, pfxisvs__Assigned_Leads__c
            FROM pfxisvs__Enquiry_Schedule__c
        ];
        for (pfxisvs__Enquiry_Schedule__c schedule : updatedSchedules) {
            System.assertEquals(1, schedule.pfxisvs__Assigned_Leads__c, 'Each schedule should have one assigned lead');
        }
    }

}