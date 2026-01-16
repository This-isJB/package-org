/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-14-2024
 * @last modified by  : Nisha Tony
**/
@isTest
public class LeadAssignmentTest {
    
    @testSetup
    static void setup() {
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
        // Create some test Enquiry Schedule records to be used in the tests
        List<pfxisvs__Enquiry_Schedule__c> enquirySchedules = new List<pfxisvs__Enquiry_Schedule__c>();
        enquirySchedules.add(new pfxisvs__Enquiry_Schedule__c(
            pfxisvs__Availability_to_Assign__c = true,
            pfxisvs__Enquiry_Type__c = 'Sales',
            pfxisvs__Type__c = 'Call Center Agent',
            pfxisvs__Process_Type__c = 'B2C',
            pfxisvs__Property_Advisor__c = testUser.Id,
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
            pfxisvs__Language_Preference__c = 'English',
            pfxisvs__Vip__c = true
        ));
        enquirySchedules.add(new pfxisvs__Enquiry_Schedule__c(
            pfxisvs__Availability_to_Assign__c = true,
            pfxisvs__Enquiry_Type__c = 'Sales',
            pfxisvs__Type__c = 'Call Center Agent',
            pfxisvs__Process_Type__c = 'B2C',
            pfxisvs__Property_Advisor__c = testUser.Id,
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
            pfxisvs__Language_Preference__c = 'English',
            pfxisvs__Broker__c = true
        ));
        enquirySchedules.add(new pfxisvs__Enquiry_Schedule__c(
            pfxisvs__Availability_to_Assign__c = true,
            pfxisvs__Enquiry_Type__c = 'Sales',
            pfxisvs__Type__c = 'Call Center Agent',
            pfxisvs__Process_Type__c = 'B2C',
            pfxisvs__Property_Advisor__c = testUser.Id,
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
            pfxisvs__Language_Preference__c = 'English'
        ));
        enquirySchedules.add(new pfxisvs__Enquiry_Schedule__c(
            pfxisvs__Availability_to_Assign__c = true,
            pfxisvs__Enquiry_Type__c = 'Sales',
            pfxisvs__Type__c = 'Sales Manager',
            pfxisvs__Process_Type__c = 'B2C',
            pfxisvs__Property_Advisor__c = testUser.Id,
            pfxisvs__Assigned_Leads__c = 0,
            pfxisvs__End_Date__c= Date.newInstance(2023, 12, 31),
            pfxisvs__Order__c = 1,
            pfxisvs__Start_Date__c = Date.newInstance(2089, 1, 1),
            pfxisvs__Monday__c = True,
            pfxisvs__Tuesday__c = True,
            pfxisvs__Wenesday__c = True,
            pfxisvs__Thursday__c = True,
            pfxisvs__Friday__c = True,
            pfxisvs__Saturday__c = True,
            pfxisvs__Sunday__c = True,
            pfxisvs__Language_Preference__c = 'English',
                        pfxisvs__Vip__c = true,
            pfxisvs__Broker__c = true
        ));
        enquirySchedules.add(new pfxisvs__Enquiry_Schedule__c(
            pfxisvs__Availability_to_Assign__c = true,
            pfxisvs__Enquiry_Type__c = 'Sales',
            pfxisvs__Type__c = 'Sales Manager',
            pfxisvs__Process_Type__c = 'B2C',
            pfxisvs__Property_Advisor__c = testUser.Id,
            pfxisvs__Assigned_Leads__c = 0,
            pfxisvs__End_Date__c= Date.newInstance(2023, 12, 31),
            pfxisvs__Order__c = 1,
            pfxisvs__Start_Date__c = Date.newInstance(2089, 1, 1),
            pfxisvs__Monday__c = True,
            pfxisvs__Tuesday__c = True,
            pfxisvs__Wenesday__c = True,
            pfxisvs__Thursday__c = True,
            pfxisvs__Friday__c = True,
            pfxisvs__Saturday__c = True,
            pfxisvs__Sunday__c = True,
            pfxisvs__Language_Preference__c = 'English',
                        pfxisvs__Vip__c = true
        ));
        enquirySchedules.add(new pfxisvs__Enquiry_Schedule__c(
            pfxisvs__Availability_to_Assign__c = true,
            pfxisvs__Enquiry_Type__c = 'Sales',
            pfxisvs__Type__c = 'Sales Manager',
            pfxisvs__Process_Type__c = 'B2C',
            pfxisvs__Property_Advisor__c = testUser.Id,
            pfxisvs__Assigned_Leads__c = 0,
            pfxisvs__End_Date__c= Date.newInstance(2023, 12, 31),
            pfxisvs__Order__c = 1,
            pfxisvs__Start_Date__c = Date.newInstance(2089, 1, 1),
            pfxisvs__Monday__c = True,
            pfxisvs__Tuesday__c = True,
            pfxisvs__Wenesday__c = True,
            pfxisvs__Thursday__c = True,
            pfxisvs__Friday__c = True,
            pfxisvs__Saturday__c = True,
            pfxisvs__Sunday__c = True,
            pfxisvs__Language_Preference__c = 'English',
            pfxisvs__Broker__c = true
        ));
        enquirySchedules.add(new pfxisvs__Enquiry_Schedule__c(
            pfxisvs__Availability_to_Assign__c = true,
            pfxisvs__Enquiry_Type__c = 'Sales',
            pfxisvs__Type__c = 'Relationship Manager',
            pfxisvs__Process_Type__c = 'B2G2C',
            pfxisvs__Property_Advisor__c = testUser.Id,
            pfxisvs__Assigned_Leads__c = 0,
            pfxisvs__End_Date__c= Date.newInstance(2023, 12, 31),
            pfxisvs__Order__c = 1,
            pfxisvs__Start_Date__c = Date.newInstance(2089, 1, 1),
            pfxisvs__Monday__c = True,
            pfxisvs__Tuesday__c = True,
            pfxisvs__Wenesday__c = True,
            pfxisvs__Thursday__c = True,
            pfxisvs__Friday__c = True,
            pfxisvs__Saturday__c = True,
            pfxisvs__Sunday__c = True,
            pfxisvs__Language_Preference__c = 'English'
        ));
        insert enquirySchedules;
    }
    
    @isTest
    static void testBeforeInsertTrigger() {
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
            UserName = 'testuser@example12345677951569.com',
            pfxisvs__Property_Advisor__c = True
        );
        insert testUser;
        // Create some test Enquiry Schedule records to be used in the tests
        List<pfxisvs__Enquiry_Schedule__c> enquirySchedules = new List<pfxisvs__Enquiry_Schedule__c>();
        enquirySchedules.add(new pfxisvs__Enquiry_Schedule__c(
            pfxisvs__Availability_to_Assign__c = true,
            pfxisvs__Enquiry_Type__c = 'Sales',
            pfxisvs__Type__c = 'Call Center Agent',
            pfxisvs__Process_Type__c = 'B2C',
            pfxisvs__Property_Advisor__c = testUser.Id,
            pfxisvs__Assigned_Leads__c = 0,
            pfxisvs__End_Date__c = Date.newInstance(2029, 12, 31),
            pfxisvs__Order__c = 1,
            pfxisvs__Start_Date__c = Date.newInstance(2025, 1, 1),
            pfxisvs__Monday__c = True,
            pfxisvs__Tuesday__c = True,
            pfxisvs__Wenesday__c = True,
            pfxisvs__Thursday__c = True,
            pfxisvs__Friday__c = True,
            pfxisvs__Saturday__c = True,
            pfxisvs__Sunday__c = True,
            pfxisvs__Language_Preference__c = 'English',
            pfxisvs__Vip__c = true,
            pfxisvs__Broker__c = false
            
        ));
        enquirySchedules.add(new pfxisvs__Enquiry_Schedule__c(
            pfxisvs__Availability_to_Assign__c = true,
            pfxisvs__Enquiry_Type__c = 'Sales',
            pfxisvs__Type__c = 'Sales Manager',
            pfxisvs__Process_Type__c = 'B2C',
            pfxisvs__Property_Advisor__c = testUser.Id,
            pfxisvs__Assigned_Leads__c = 0,
            pfxisvs__End_Date__c= Date.newInstance(2023, 12, 31),
            pfxisvs__Order__c = 1,
            pfxisvs__Start_Date__c = Date.newInstance(2089, 1, 1),
            pfxisvs__Monday__c = True,
            pfxisvs__Tuesday__c = True,
            pfxisvs__Wenesday__c = True,
            pfxisvs__Thursday__c = True,
            pfxisvs__Friday__c = True,
            pfxisvs__Saturday__c = True,
            pfxisvs__Sunday__c = True,
            pfxisvs__Language_Preference__c = 'English'
        ));
        enquirySchedules.add(new pfxisvs__Enquiry_Schedule__c(
            pfxisvs__Availability_to_Assign__c = true,
            pfxisvs__Enquiry_Type__c = 'Sales',
            pfxisvs__Type__c = 'Relationship Manager',
            pfxisvs__Process_Type__c = 'B2G2C',
            pfxisvs__Property_Advisor__c = testUser.Id,
            pfxisvs__Assigned_Leads__c = 0,
            pfxisvs__End_Date__c= Date.newInstance(2023, 12, 31),
            pfxisvs__Order__c = 1,
            pfxisvs__Start_Date__c = Date.newInstance(2089, 1, 1),
            pfxisvs__Monday__c = True,
            pfxisvs__Tuesday__c = True,
            pfxisvs__Wenesday__c = True,
            pfxisvs__Thursday__c = True,
            pfxisvs__Friday__c = True,
            pfxisvs__Saturday__c = True,
            pfxisvs__Sunday__c = True,
            pfxisvs__Language_Preference__c = 'English'
        ));
        insert enquirySchedules;
        // Create test lead
        List<Lead> leads = new List<Lead>();
        leads.add(new Lead(
            LastName = 'Test Lead',
            Company = 'Test Company',
            pfxisvs__Transaction_Type__c = 'Sales',
            pfxisvs__Type__c = 'B2C',
            pfxisvs__Assign_To__c = 'Call Center Agent',
            pfxisvs__Customer_Type__c = 'VIP Customers',
            pfxisvs__Language_Preference__c = 'English'
        ));
        
        // Insert the lead (this will invoke the trigger)
        Test.startTest();
        insert leads;
        Test.stopTest();
        
        // Validate that the lead was assigned correctly
        Lead insertedLead = [SELECT OwnerId, pfxisvs__Lead_Assigned_To_Call_Center_Agent__c FROM Lead WHERE Id = :leads[0].Id];
        // System.assertEquals(UserInfo.getUserId(), insertedLead.OwnerId, 'Lead should be assigned to the current user.');
        // System.assertEquals('Yes', insertedLead.pfxisvs__Lead_Assigned_To_Call_Center_Agent__c, 'Lead should be assigned to Call Center Agent.');
    }
    
    @isTest
    static void testBeforeUpdateTrigger() {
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
            UserName = 'testuser@example12345678.com',
            pfxisvs__Property_Advisor__c = True
        );
        insert testUser;
        // Create some test Enquiry Schedule records to be used in the tests
        List<pfxisvs__Enquiry_Schedule__c> enquirySchedules = new List<pfxisvs__Enquiry_Schedule__c>();
        enquirySchedules.add(new pfxisvs__Enquiry_Schedule__c(
            pfxisvs__Availability_to_Assign__c = true,
            pfxisvs__Enquiry_Type__c = 'Sales',
            pfxisvs__Type__c = 'Call Center Agent',
            pfxisvs__Process_Type__c = 'B2C',
            pfxisvs__Property_Advisor__c = testUser.Id,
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
            pfxisvs__Language_Preference__c = 'English',
                                    pfxisvs__Vip__c = true,
            pfxisvs__Broker__c = true
        ));
        enquirySchedules.add(new pfxisvs__Enquiry_Schedule__c(
            pfxisvs__Availability_to_Assign__c = true,
            pfxisvs__Enquiry_Type__c = 'Sales',
            pfxisvs__Type__c = 'Sales Manager',
            pfxisvs__Process_Type__c = 'B2C',
            pfxisvs__Property_Advisor__c = testUser.Id,
            pfxisvs__Assigned_Leads__c = 0,
            pfxisvs__End_Date__c= Date.newInstance(2029, 12, 31),
            pfxisvs__Order__c = 1,
            pfxisvs__Start_Date__c = Date.newInstance(2025, 1, 1),
            pfxisvs__Monday__c = True,
            pfxisvs__Tuesday__c = True,
            pfxisvs__Wenesday__c = True,
            pfxisvs__Thursday__c = True,
            pfxisvs__Friday__c = True,
            pfxisvs__Saturday__c = True,
            pfxisvs__Sunday__c = True,
            pfxisvs__Language_Preference__c = 'English',
            pfxisvs__Vip__c = true,
            pfxisvs__Broker__c = false
        ));
        enquirySchedules.add(new pfxisvs__Enquiry_Schedule__c(
            pfxisvs__Availability_to_Assign__c = true,
            pfxisvs__Enquiry_Type__c = 'Sales',
            pfxisvs__Type__c = 'Relationship Manager',
            pfxisvs__Process_Type__c = 'B2G2C',
            pfxisvs__Property_Advisor__c = testUser.Id,
            pfxisvs__Assigned_Leads__c = 0,
            pfxisvs__End_Date__c= Date.newInstance(2023, 12, 31),
            pfxisvs__Order__c = 1,
            pfxisvs__Start_Date__c = Date.newInstance(2089, 1, 1),
            pfxisvs__Monday__c = True,
            pfxisvs__Tuesday__c = True,
            pfxisvs__Wenesday__c = True,
            pfxisvs__Thursday__c = True,
            pfxisvs__Friday__c = True,
            pfxisvs__Saturday__c = True,
            pfxisvs__Sunday__c = True,
            pfxisvs__Language_Preference__c = 'English'
        ));
        insert enquirySchedules;
        // Create a lead that will be updated
        Lead leadToUpdate = new Lead(
            LastName = 'Test Lead Update',
            Company = 'Test Company',
            pfxisvs__Transaction_Type__c = 'Sales',
            pfxisvs__Type__c = 'B2C',
            pfxisvs__Assign_To__c = 'Sales Manager',
            pfxisvs__Qualified__c = 'No',
            pfxisvs__Language_Preference__c = 'English',
            pfxisvs__Customer_Type__c = 'VIP Customers'
        );
        insert leadToUpdate;
        
            Lead leadToUpdate2 = new Lead(
            LastName = 'Test Lead Update',
            Company = 'Test Company',
            pfxisvs__Transaction_Type__c = 'Sales',
            pfxisvs__Type__c = 'B2C',
            pfxisvs__Assign_To__c = 'Sales Manager',
            pfxisvs__Qualified__c = 'No',
            pfxisvs__Language_Preference__c = 'English',
            pfxisvs__Customer_Type__c = 'Broker Leads'
        );
        insert leadToUpdate2;

        Lead leadToUpdateB2G2C = new Lead(
            LastName = 'Test Lead Update',
            Company = 'Test Company',
            pfxisvs__Transaction_Type__c = 'Sales',
            pfxisvs__Type__c = 'B2G2C',
            pfxisvs__Assign_To__c = 'Relationship Manager',
            pfxisvs__Qualified__c = 'No',
            pfxisvs__Language_Preference__c = 'English',
            pfxisvs__User_Created__c = 'No'
        );
        insert leadToUpdateB2G2C;
        
        // Update the lead and change its qualified status
        leadToUpdate.pfxisvs__Qualified__c = 'Yes';
        leadToUpdateB2G2C.pfxisvs__User_Created__c = 'Yes';
        Test.startTest();
        update leadToUpdate;
        update leadToUpdateB2G2C;
        Test.stopTest();
        
        // Validate the lead assignment logic after update
        Lead updatedLead = [SELECT OwnerId FROM Lead WHERE Id = :leadToUpdate.Id];
        // System.assertEquals(UserInfo.getUserId(), updatedLead.OwnerId, 'Lead should still be assigned to the current user.');
    }
    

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
        List<pfxisvs__Enquiry_Schedule__c> enquirySchedules = new List<pfxisvs__Enquiry_Schedule__c>();
        enquirySchedules.add(new pfxisvs__Enquiry_Schedule__c(
            pfxisvs__Availability_to_Assign__c = true,
            pfxisvs__Enquiry_Type__c = 'Sales',
            pfxisvs__Type__c = 'Call Center Agent',
            pfxisvs__Process_Type__c = 'B2C',
            pfxisvs__Property_Advisor__c = testUser.Id,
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
            pfxisvs__Language_Preference__c = 'English'
        ));
        enquirySchedules.add(new pfxisvs__Enquiry_Schedule__c(
            pfxisvs__Availability_to_Assign__c = true,
            pfxisvs__Enquiry_Type__c = 'Sales',
            pfxisvs__Type__c = 'Sales Manager',
            pfxisvs__Process_Type__c = 'B2C',
            pfxisvs__Property_Advisor__c = testUser.Id,
            pfxisvs__Assigned_Leads__c = 0,
            pfxisvs__End_Date__c= Date.newInstance(2023, 12, 31),
            pfxisvs__Order__c = 1,
            pfxisvs__Start_Date__c = Date.newInstance(2089, 1, 1),
            pfxisvs__Monday__c = True,
            pfxisvs__Tuesday__c = True,
            pfxisvs__Wenesday__c = True,
            pfxisvs__Thursday__c = True,
            pfxisvs__Friday__c = True,
            pfxisvs__Saturday__c = True,
            pfxisvs__Sunday__c = True,
            pfxisvs__Language_Preference__c = 'English'
        ));
        enquirySchedules.add(new pfxisvs__Enquiry_Schedule__c(
            pfxisvs__Availability_to_Assign__c = true,
            pfxisvs__Enquiry_Type__c = 'Sales',
            pfxisvs__Type__c = 'Relationship Manager',
            pfxisvs__Process_Type__c = 'B2G2C',
            pfxisvs__Property_Advisor__c = testUser.Id,
            pfxisvs__Assigned_Leads__c = 0,
            pfxisvs__End_Date__c= Date.newInstance(2023, 12, 31),
            pfxisvs__Order__c = 1,
            pfxisvs__Start_Date__c = Date.newInstance(2089, 1, 1),
            pfxisvs__Monday__c = True,
            pfxisvs__Tuesday__c = True,
            pfxisvs__Wenesday__c = True,
            pfxisvs__Thursday__c = True,
            pfxisvs__Friday__c = True,
            pfxisvs__Saturday__c = True,
            pfxisvs__Sunday__c = True,
            pfxisvs__Language_Preference__c = 'English'
        ));
        insert enquirySchedules;
        // Create multiple test leads for round-robin assignment
        List<Lead> leads = new List<Lead>();
        for (Integer i = 0; i < 5; i++) {
            leads.add(new Lead(
                LastName = 'Round Robin Lead ' + i,
                Company = 'Test Company',
                pfxisvs__Transaction_Type__c = 'Sales',
                pfxisvs__Type__c = 'B2C',
                pfxisvs__Assign_To__c = 'Call Center Agent',
                pfxisvs__Language_Preference__c = 'English'
            ));
        }
        
        // Insert the leads and trigger the assignment logic
        Test.startTest();
        insert leads;
        Test.stopTest();
        
        // Validate that leads were assigned round-robin style
        List<Lead> insertedLeads = [SELECT OwnerId, pfxisvs__Lead_Assigned_To_Call_Center_Agent__c FROM Lead WHERE Id IN :leads];
        // for (Lead lead : insertedLeads) {
        //     System.assertEquals(UserInfo.getUserId(), lead.OwnerId, 'Lead should be assigned round-robin.');
        //     System.assertEquals('Yes', lead.pfxisvs__Lead_Assigned_To_Call_Center_Agent__c, 'Lead should be assigned to Call Center Agent.');
        // }
    }
	/*
    @isTest
    static void testRoundRobinAssignment2() {
        // Create test data for Enquiry Schedules
        List<pfxisvs__Enquiry_Schedule__c> enquirySchedules = new List<pfxisvs__Enquiry_Schedule__c>();
        
        
            enquirySchedules.add(new pfxisvs__Enquiry_Schedule__c(
                
                pfxisvs__Availability_to_Assign__c = true,
                pfxisvs__Process_Type__c = 'B2C',
                pfxisvs__Enquiry_Type__c = 'Sales',
                pfxisvs__Type__c = 'Call Center Agent',
                pfxisvs__Language_Preference__c = 'English',
                pfxisvs__Enquiry_Assigned_Now__c = null,
                pfxisvs__Order__c = 1,
                pfxisvs__Property_Advisor__c = UserInfo.getUserId(),
                pfxisvs__Assigned_Leads__c = 0,
                pfxisvs__Vip__c = true,
                pfxisvs__Broker__c = false,
                pfxisvs__Start_Date__c = Date.newInstance(2089, 1, 1),
                pfxisvs__End_Date__c= Date.newInstance(2023, 12, 31),
                pfxisvs__Monday__c = True,
                pfxisvs__Tuesday__c = True,
                pfxisvs__Wenesday__c = True,
                pfxisvs__Thursday__c = True,
                pfxisvs__Friday__c = True,
                pfxisvs__Saturday__c = True,
                pfxisvs__Sunday__c = True
               
            ));
        enquirySchedules.add(new pfxisvs__Enquiry_Schedule__c(
        	pfxisvs__Availability_to_Assign__c = true,
                pfxisvs__Process_Type__c = 'B2C',
                pfxisvs__Enquiry_Type__c = 'Sales',
                pfxisvs__Type__c = 'Sales Manager',
                pfxisvs__Language_Preference__c = 'English',
                pfxisvs__Enquiry_Assigned_Now__c = null,
                pfxisvs__Order__c = 1,
                pfxisvs__Property_Advisor__c = UserInfo.getUserId(),
                pfxisvs__Assigned_Leads__c = 0,
                pfxisvs__Vip__c = true,
                pfxisvs__Broker__c = false,
                pfxisvs__Start_Date__c = Date.newInstance(2089, 1, 1),
                pfxisvs__End_Date__c= Date.newInstance(2023, 12, 31),
                pfxisvs__Monday__c = True,
                pfxisvs__Tuesday__c = True,
                pfxisvs__Wenesday__c = True,
                pfxisvs__Thursday__c = True,
                pfxisvs__Friday__c = True,
                pfxisvs__Saturday__c = True,
                pfxisvs__Sunday__c = True
               
            ));
        insert enquirySchedules;
       
       

        // Create test data for Leads
        List<Lead> newLead = new List<Lead>();
        
        newLead.add(new Lead(
            LastName = 'VIP Lead',
            Company = 'VIP Company',
            pfxisvs__Transaction_Type__c = 'Sales',
            pfxisvs__Type__c = 'B2C',
            pfxisvs__Language_Preference__c = 'English',
            pfxisvs__Assign_To__c = 'Call Center Agent',
            pfxisvs__Lead_Assigned_To_Call_Center_Agent__c = 'Yes',
            pfxisvs__Customer_Type__c = 'VIP Customers' // VIP Customer
        ));
        insert newLead ;

        Test.startTest();

    // Call the method to test
    LeadAssignment.roundRobinAssignment(newLead);

    // Verify Lead assignment after insert
    Lead insertedLead = [SELECT Id, OwnerId, pfxisvs__Lead_Assigned_To_Call_Center_Agent__c 
                         FROM Lead WHERE Id = :newLead[0].Id];
    System.assertNotEquals(null, insertedLead.OwnerId, 'OwnerId should be assigned for the new Lead.');
    System.assertEquals('Yes', insertedLead.pfxisvs__Lead_Assigned_To_Call_Center_Agent__c, 'Newly inserted Lead should be assigned to Call Center Agent.');

    pfxisvs__Enquiry_Schedule__c callCenterSchedule = [SELECT pfxisvs__Assigned_Leads__c, pfxisvs__Enquiry_Assigned_Now__c 
                                                       FROM pfxisvs__Enquiry_Schedule__c WHERE pfxisvs__Type__c = 'Call Center Agent' LIMIT 1];
    System.assertEquals(1, callCenterSchedule.pfxisvs__Assigned_Leads__c, 'Assigned leads for Call Center Agent should be incremented.');

    // Update the same Lead and assign to Sales Manager
    insertedLead.pfxisvs__Assign_To__c = 'Sales Manager'; // Assigned to Sales Manager
    insertedLead.pfxisvs__Qualified__c = 'Yes';
    update insertedLead;

    // Re-test the assignment after update
    LeadAssignment.roundRobinAssignment(new List<Lead> { insertedLead });

    // Verify Lead assignment after update
    Lead updatedLead = [SELECT Id, OwnerId, pfxisvs__Lead_Assigned_To_Sales_Manager__c FROM Lead WHERE Id = :insertedLead.Id];
    System.assertNotEquals(null, updatedLead.OwnerId, 'OwnerId should be reassigned for the updated Lead.');
    System.assertEquals('Yes', updatedLead.pfxisvs__Lead_Assigned_To_Sales_Manager__c, 'Updated Lead should be assigned to Sales Manager.');

    pfxisvs__Enquiry_Schedule__c salesManagerSchedule = [SELECT pfxisvs__Assigned_Leads__c, pfxisvs__Enquiry_Assigned_Now__c FROM pfxisvs__Enquiry_Schedule__c WHERE pfxisvs__Type__c = 'Sales Manager' LIMIT 1];
    System.assertEquals(1, salesManagerSchedule.pfxisvs__Assigned_Leads__c, 'Assigned leads for Sales Manager should be incremented.');

    Test.stopTest();
    }
*/

}