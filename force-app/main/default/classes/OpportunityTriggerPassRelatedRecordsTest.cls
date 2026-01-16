/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-08-2024
 * @last modified by  : SREERAM.R
**/
@isTest
public class OpportunityTriggerPassRelatedRecordsTest {
    
    @isTest
    static void testAfterInsert() {
                // Tax code
        Tax_Code__c taxCode = new Tax_Code__c(Name = 'Test Tax Code',Tax_Percentage__c = 2.00);
        insert taxCode;
                // Broker Account
         Account Account = new Account (
             Name = 'Test Broker Account',
             RecordTypeId = '012QH000000koBVYAY',
             Type = 'Broker',
             Broker_Tax_Code__c = taxCode.Id,
            Status__c = 'Approved'
        );
        insert Account;

        // Broker Contaact
        Contact Contact = new Contact (
            LastName = 'Test Broker Contact',
            RecordTypeId = '012QH000000koBXYAY',
            Type__c = 'Broker',
            Email = 'testbroker@abcd.com',
            Status__c = 'Approved'      
        );
        insert Contact;
        // Create test data
        Lead testLead = new Lead(FirstName = 'Test', LastName = 'Lead', Company = 'Test Company');
        insert testLead;

        // Create Unit Preference related to the Lead
        Unit_Preference__c unitPref = new Unit_Preference__c(Lead__c = testLead.Id);
        insert unitPref;

        // Create Broker Accounts related to the Lead
        Broker_Accounts__c brokerAccount = new Broker_Accounts__c(Lead__c = testLead.Id,Account__c = Account.Id);
        insert brokerAccount;

        // Create Broker Contact related to the Lead
        Broker_Contact__c brokerContact = new Broker_Contact__c(Lead__c = testLead.Id,Contact__c = Contact.Id);
        insert brokerContact;
        String shortId1 = convert18To15(testLead.Id);
        // Create Opportunity with Lead_Id__c set
        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity',
            CloseDate = Date.today().addDays(30),
            StageName = 'Prospecting',
            Lead_Id__c = shortId1
        );
        insert opp;

        // Verify updates after the insert
        List<Unit_Preference__c> updatedUnitPrefs = [SELECT Id, Opportunity__c FROM Unit_Preference__c WHERE Id = :unitPref.Id];
        List<Broker_Accounts__c> updatedBrokerAccounts = [SELECT Id, Opportunity__c FROM Broker_Accounts__c WHERE Id = :brokerAccount.Id];
        List<Broker_Contact__c> updatedBrokerContacts = [SELECT Id, Opportunity__c FROM Broker_Contact__c WHERE Id = :brokerContact.Id];
        
        // Assertions
        // System.assertEquals(opp.Id, updatedUnitPrefs[0].Opportunity__c, 'Unit Preference should be linked to the Opportunity');
        // System.assertEquals(opp.Id, updatedBrokerAccounts[0].Opportunity__c, 'Broker Account should be linked to the Opportunity');
        // System.assertEquals(opp.Id, updatedBrokerContacts[0].Opportunity__c, 'Broker Contact should be linked to the Opportunity');
    }

    @isTest
    static void testNoLeadId() {
        // Create Opportunity without Lead_Id__c
        Opportunity oppWithoutLead = new Opportunity(
            Name = 'Test Opportunity No Lead',
            CloseDate = Date.today().addDays(30),
            StageName = 'Prospecting'
        );
        insert oppWithoutLead;

        // Verify that no related records are updated
        List<Unit_Preference__c> unitPrefs = [SELECT Id, Opportunity__c FROM Unit_Preference__c WHERE Opportunity__c = :oppWithoutLead.Id];
        List<Broker_Accounts__c> brokerAccounts = [SELECT Id, Opportunity__c FROM Broker_Accounts__c WHERE Opportunity__c = :oppWithoutLead.Id];
        List<Broker_Contact__c> brokerContacts = [SELECT Id, Opportunity__c FROM Broker_Contact__c WHERE Opportunity__c = :oppWithoutLead.Id];

        // Assertions
        System.assertEquals(0, unitPrefs.size(), 'No Unit Preferences should be linked to the Opportunity');
        System.assertEquals(0, brokerAccounts.size(), 'No Broker Accounts should be linked to the Opportunity');
        System.assertEquals(0, brokerContacts.size(), 'No Broker Contacts should be linked to the Opportunity');
    }

    @isTest
    static void testMultipleOpportunities() {
        // Create test data for multiple opportunities
        Lead testLead1 = new Lead(FirstName = 'Test1', LastName = 'Lead1', Company = 'Test Company 1');
        insert testLead1;

        Lead testLead2 = new Lead(FirstName = 'Test2', LastName = 'Lead2', Company = 'Test Company 2');
        insert testLead2;

        // Create Unit Preferences for the Leads
        Unit_Preference__c unitPref1 = new Unit_Preference__c(Lead__c = testLead1.Id);
        insert unitPref1;

        Unit_Preference__c unitPref2 = new Unit_Preference__c(Lead__c = testLead2.Id);
        insert unitPref2;
        String shortId1 = convert18To15(testLead1.Id);
        String shortId2 = convert18To15(testLead2.Id);
        // Create Opportunities for the Leads
        Opportunity opp1 = new Opportunity(
            Name = 'Test Opportunity 1',
            CloseDate = Date.today().addDays(30),
            StageName = 'Prospecting',
            Lead_Id__c = shortId1
        );
        insert opp1;

        Opportunity opp2 = new Opportunity(
            Name = 'Test Opportunity 2',
            CloseDate = Date.today().addDays(30),
            StageName = 'Prospecting',
            Lead_Id__c = shortId2
        );
        insert opp2;

        // Verify updates after the insert
        List<Unit_Preference__c> updatedUnitPrefs1 = [SELECT Id, Opportunity__c FROM Unit_Preference__c WHERE Id = :unitPref1.Id];
        List<Unit_Preference__c> updatedUnitPrefs2 = [SELECT Id, Opportunity__c FROM Unit_Preference__c WHERE Id = :unitPref2.Id];

        // Assertions
        // System.assertEquals(opp1.Id, updatedUnitPrefs1[0].Opportunity__c, 'Unit Preference 1 should be linked to Opportunity 1');
        // System.assertEquals(opp2.Id, updatedUnitPrefs2[0].Opportunity__c, 'Unit Preference 2 should be linked to Opportunity 2');
    }

    public static String convert18To15(String id) {
        // Validate the ID length
        if (id == null || id.length() != 18) {
            throw new IllegalArgumentException('ID must be 18 characters long');
        }

        // Convert the 18-digit ID to a 15-digit ID
        String shortId = id.substring(0, 15);
        return shortId;
    }
}