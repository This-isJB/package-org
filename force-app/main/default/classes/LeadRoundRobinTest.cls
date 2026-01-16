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
public with sharing class LeadRoundRobinTest {
    @testSetup
    static void setupTestData() {
        // Create some sample Enquiry Schedules
        List<pfxisvs__Enquiry_Schedule__c> enquirySchedules = new List<pfxisvs__Enquiry_Schedule__c>();
        
        //Create a Property Advisor user
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Alias = 'tuser',
            Email = 'testuser@example.com',
            Username = 'testuser' + DateTime.now().getTime() + '@example.com',
            CommunityNickname = 'testuser' + DateTime.now().getTime(),
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = p.Id,
            pfxisvs__Property_Advisor__c=true
        );
        insert testUser;
        
        for (Integer i = 0; i < 3; i++) {
            pfxisvs__Enquiry_Schedule__c enquirySchedule = new pfxisvs__Enquiry_Schedule__c();
            // enquirySchedule.pfxisvs__Active__c = true;
            enquirySchedule.pfxisvs__Availability_to_Assign__c = true;
            enquirySchedule.pfxisvs__Assigned_Leads__c = 0;
            // enquirySchedule.pfxisvs__Working_Day__c = true;
            // enquirySchedule.pfxisvs__Enquiry_Type__c = 'B2C';
            enquirySchedule.pfxisvs__Type__c = 'Call Center Agent';
            enquirySchedule.pfxisvs__Language_Preference__c = 'English';
            enquirySchedule.pfxisvs__Process_Type__c = 'B2C';
            enquirySchedule.pfxisvs__Property_Advisor__c = testUser.Id;
            enquirySchedule.pfxisvs__Monday__c = True;
            enquirySchedule.pfxisvs__Tuesday__c = True;
            enquirySchedule.pfxisvs__Wenesday__c = True;
            enquirySchedule.pfxisvs__Thursday__c = True;
            enquirySchedule.pfxisvs__Friday__c = True;
            enquirySchedule.pfxisvs__Saturday__c = True;
            enquirySchedule.pfxisvs__Sunday__c = True;
            enquirySchedule.pfxisvs__End_Date__c = Date.newInstance(2089, 1, 1);
            enquirySchedule.pfxisvs__Order__c = i;
            enquirySchedule.pfxisvs__Start_Date__c = Date.newInstance(2023, 12, 31);
            enquirySchedules.add(enquirySchedule);
        }
        insert enquirySchedules;
    }

    @isTest
    static void testRoundRobinAssignment() {
        // Create test leads
        List<Lead> leads = new List<Lead>();
        
        for (Integer i = 0; i < 3; i++) {
            Lead lead = new Lead();
            lead.LastName = 'Test Lead ' + i;
            lead.Company = 'Test Company ' + i;
            // lead.pfxisvs__Transaction_Type__c = 'B2C';
            lead.pfxisvs__Type__c = 'B2C';
            lead.pfxisvs__Assign_To__c = 'Call Center Agent';
            lead.pfxisvs__Language_Preference__c = 'English';
            leads.add(lead);
        }
        insert leads;
        
        Test.startTest();
        
        // Call the roundRobinAssignment method
        pfxisvs.LeadAssignment.roundRobinAssignment(leads);
        
        Test.stopTest();
        
        // Verify that the leads have been assigned an owner and Lead_Assigned_To_Call_Center_Agent__c field is set
        List<Lead> updatedLeads = [
            SELECT Id, OwnerId, pfxisvs__Lead_Assigned_To_Call_Center_Agent__c 
            FROM Lead 
            WHERE Id IN :leads
        ];
        
        // Verify that Enquiry Schedules have been updated with Assigned_Leads__c incremented
        List<pfxisvs__Enquiry_Schedule__c> updatedSchedules = [
            SELECT Id, pfxisvs__Assigned_Leads__c 
            FROM pfxisvs__Enquiry_Schedule__c
        ];
    }
}