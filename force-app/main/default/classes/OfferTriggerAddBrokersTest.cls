/**
 * @module            : Real_Estate_Module
 * @description       : test class for PayableTriggerDefaultValuesTest
 * @author            : Nisha Tony
 * @group             : Offer Trigger
 * @last modified on  : 10-08-2024
 * @last modified by  : Nisha Tony
 **/
@isTest
public with sharing class OfferTriggerAddBrokersTest {
    @testSetup
    static void setup() {
                              Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
        //project
        Project__c project = new Project__c(
            Name = 'Test Project',
            Stage__c = 'Completed',
            Country__c = 'India',
            State__c = 'Kerala',
            City__c = 'Kochi',
            UOM__c = 'Sq. Meter',
            Total_Area__c = 1000.00,
            Broker_Commission__c = 3.00
        );
        insert project;
        //property

        Properties__c properties = new Properties__c(
            Name = 'Test Property',
            Project__c = project.Id,
            Stage__c = 'Completed',
            UOM__c = 'Sq. Meter',
            Total_Area__c = 100
        );
        insert properties;
        Units__c unit = new Units__c(
            Name = 'Unit 1',
            Status__c = 'Sold',
            Project__c = project.Id,
            Properties__c = properties.Id,
            Batch_Handover_Flag__c = false,
            View__c = 'Palm View',
            Type__c = '',
            Current_Selling_Price__c = 123,
            Unit_Price__c = 123,
            UOM__c = 'Sq. Meter',
            Total_Area__c = 123
        );
        insert unit;

        // Tax code
        Tax_Code__c taxCode = new Tax_Code__c(Name = 'Test Tax Code',Tax_Percentage__c = 2.00);
        insert taxCode;

        // Enquiry
        Enquiry__c enq = new Enquiry__c (Units__c = unit.Id);
        insert enq;

        Account testAccount = new Account(Name = 'Test Account', Type = 'Broker');
        insert testAccount;

        //contact

        Contact testContact = new Contact(
            LastName = 'Test Contact',
           // Type__c = 'Broker',
            AccountId = testAccount.Id
        );
        insert testContact;           
        
        // Broker Account
         Account brokerAccount = new Account (
             Name = 'Test Broker Account',
             RecordTypeId = '012QH000000koBVYAY',
             Type = 'Broker',
             Broker_Tax_Code__c = taxCode.Id,
            Enquiry__c = enq.Id,
            Status__c = 'Approved'
        );
        insert brokerAccount;

        // Broker Contaact
        Contact brokerContact = new Contact (
            LastName = 'Test Broker Contact',
            RecordTypeId = '012QH000000koBXYAY',
            Type__c = 'Broker',
            Email = 'testbroker@abcd.com',
            Enquiry__c = enq.Id,
            Status__c = 'Approved'      
        );
        insert brokerContact;
        
        // Create Broker_Accounts__c and Broker_Contact__c records linked to Enquiry
        Broker_Accounts__c brokerAccountRecord = new Broker_Accounts__c(
            Enquiry__c = enq.Id,
           Account__c = brokerAccount.Id
        );
        insert brokerAccountRecord;

        Broker_Contact__c brokerContactRecord = new Broker_Contact__c(
            Enquiry__c = enq.Id,
           Contact__c = brokerContact.Id
        );
        insert brokerContactRecord;

        // Create a test Offer linked to the Enquiry
        Offer__c offer = new Offer__c(Tax_Code__c = taxCode.Id, Enquiry__c = enq.Id);
        insert offer;
    }
    @isTest
    static void testOfferTrigger() {
        // Query the inserted Offer__c record
        Offer__c newOffer = [SELECT Id, Enquiry__c FROM Offer__c LIMIT 1];
        System.assertNotEquals(null, newOffer, 'The Offer record should be inserted.');

        // Query the Enquiry__c record associated with the Offer
        Enquiry__c enquiry = [SELECT Id, Account__c, Contact__c FROM Enquiry__c WHERE Id = :newOffer.Enquiry__c LIMIT 1];
        System.assertNotEquals(null, enquiry, 'The Enquiry record should be present.');

        // Assert Broker Accounts creation
        List<Broker_Accounts__c> brokerAccountRecord = [SELECT Id, Offer__c, Account__c,Enquiry__c FROM Broker_Accounts__c WHERE Enquiry__c = :enquiry.Id];
        System.assertEquals(1, brokerAccountRecord.size(), 'There should be 1 Broker Account record.');
        
        // Assert Broker Contacts creation
        List<Broker_Contact__c> brokerContactRecord = [SELECT Id, Offer__c, Contact__c,Enquiry__c FROM Broker_Contact__c WHERE Enquiry__c = :enquiry.Id];
        System.assertEquals(1, brokerContactRecord.size(), 'There should be 1 Broker Contact record.');
        

        // Assert Offer Sale_through__c field update
        Offer__c updatedOffer = [SELECT Id, Sale_through__c FROM Offer__c WHERE Id = :newOffer.Id];
        System.assertEquals('Agent', updatedOffer.Sale_through__c, 'The Sale_through__c field should be updated to "Agent".');
    }
}