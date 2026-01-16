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
public class TestLeadAssignmentCallCentre {
	@isTest
    static void testProcessLeadAssignCallCenter() {
        // Create a dummy project
        pfxisvs__Project__c testProject = new pfxisvs__Project__c(
            pfxisvs__Name__c = 'Test Project',
            pfxisvs__Stage__c = 'Completed',
            pfxisvs__Country__c = 'India',
            pfxisvs__State__c = 'Kerala',
            pfxisvs__City__c = 'Kochi',
            pfxisvs__UOM__c = 'Sq. Meter',
            pfxisvs__Total_Area__c = 1000.00,
            pfxisvs__Expected_Complete__c = Date.newInstance(2025, 11, 28),
            pfxisvs__Expected_Start__c = Date.newInstance(2024, 11, 28)
        );
        insert testProject;

        // Create test Account and Contact
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Contact testExistingContact = new Contact(
            FirstName = 'Test',
            LastName = 'Lead Contact',
            AccountId = testAccount.Id,
            MobilePhone = '+1234567890',
            Email = 'test123@abcd.com'
        );
        insert testExistingContact;

        // Create leads
        List<Lead> leads = new List<Lead>();
        Lead testLead1 = new Lead(
            FirstName = 'Test',
            LastName = 'Lead',
            Company = 'Test Company',
            MobilePhone = '+1234567890',
            Email = 'test123@abcd.com',
            pfxisvs__Interested_In_Project__c = testProject.Id,
            pfxisvs__Type__c = 'B2C'
        );
        leads.add(testLead1);

        Lead testLead2 = new Lead(
            FirstName = 'New',
            LastName = 'Lead',
            Company = 'New Company',
            MobilePhone = '+9876543210',
            Email = 'new.lead@example.com',
            pfxisvs__Interested_In_Project__c = testProject.Id,
            pfxisvs__Type__c = 'B2C'
        );
        leads.add(testLead2);

        Test.startTest();

        // Insert leads to trigger logic
        insert leads;

        Test.stopTest();

        // Verify logic
        // TestLead1: Duplicate by MobilePhone/Email
        System.assertEquals(testExistingContact.OwnerId, testLead1.OwnerId,
            'TestLead1 should be assigned to the existing contact owner.');
 
    }
}