/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : Nisha Tony
 * @group             : 
 * @last modified on  : 09-03-2024
 * @last modified by  : Nisha Tony
**/
@isTest

public with sharing class BatchInvoiceTest {

    @isTest
    static void testBatchExecution() {

        // Create test data
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Contact testContact = new Contact(
        LastName = 'Test Contact',
        AccountId = testAccount.Id,
        Email = 'sr@gmail.com'
        );
        insert testContact;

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

        // Create property

        Properties__c properties = new Properties__c(
        Name = 'Test Property',
        Project__c = project.Id,
        Stage__c = 'Completed',
        UOM__c = 'Sq. Meter',
        Total_Area__c = 100
        );
        insert properties;
        // Create country

        Country__c testCountry = new Country__c(Name = 'Test Country');
        insert testCountry;
        // Create unit

        Units__c unit = new Units__c(
        Name = 'Test Unit',
        Status__c = 'Sold',
        Country__c = testCountry.Id,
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
        insert unit ;

        Unit_Sale__c unitSale = new Unit_Sale__c(
            Unit__c = unit.Id
        );
        insert unitSale;

        //milestone
        Milestone__c milestone = new Milestone__c(
        Name = 'Milestone test',
        Tentative_Due_Date_of_Completion__c = Date.today()
        );
        insert milestone;

        Batch_Invoices__c batchInv = new Batch_Invoices__c(
            Account__c = testAccount.Id,
            Contact__c = testContact.Id, 
            Properties__c = properties.Id,
            Invoice_Generation_Date__c = Date.today(),
            Payment_Plan_Type__c = 'Due Date',
            Due_Date__c = Date.today() + 365
        );
        insert batchInv;
        //payment plan item
        List<Payment_Plan_Item__c> ppis = new List<Payment_Plan_Item__c>();
        
        for (Integer i = 0; i < 5; i++) {
            Payment_Plan_Item__c ppi = new Payment_Plan_Item__c(
            Amount__c = 1000 * i,
            Milestone__c = milestone.Id,
            Customer_Account__c = testAccount.Id,
            Contact__c = testContact.Id,
            Units__c = unit.Id,
            Properties__c = properties.Id,
            Project__c = project.Id,
            Status__c = 'Not Invoiced',
            Batch_Invoices__c = batchInv.Id,
            Actual_Due_Date__c = Date.today()-10
            );
            ppis.add(ppi);
        }
    
        insert ppis;

        // Start the test
        Test.startTest();

        // Execute the batch job
        Set<Id> batchIds = new Set<Id> { batchInv.Id };
        batchInvoice bi = new batchInvoice(batchIds);
        Database.executeBatch(bi);

        Test.stopTest();

        // Verify that invoices are created
        List<Invoice__c> createdInvoices = [SELECT Id, Status__c, Payment_Plan_Item__c FROM Invoice__c];
        System.assertEquals(5, createdInvoices.size(), 'Five Invoice records should have been created.');

        // Verify the status of created invoices
        for (Invoice__c invoice : createdInvoices) {
            System.assertEquals('Active', invoice.Status__c, 'Invoice status should be "Active".');
            System.assert(invoice.Payment_Plan_Item__c != null, 'Invoice should be related to a Payment Plan Item.');
        }

        // Verify that payment plan items have been updated
        List<Payment_Plan_Item__c> updatedPpis = [SELECT Id, Status__c, Batch_Invoiced_Date__c FROM Payment_Plan_Item__c];
        for (Payment_Plan_Item__c ppi : updatedPpis) {
            System.assertEquals('Invoiced', ppi.Status__c, 'Payment Plan Item status should be "Invoiced".');
            System.assertEquals(Date.today(), ppi.Batch_Invoiced_Date__c, 'Batch Invoiced Date should be set to today.');
        }

        // Verify that the batch invoice record is marked as complete
        Batch_Invoices__c updatedBatchInv = [SELECT Id, batchProcessCompleteFlag__c FROM Batch_Invoices__c WHERE Id = :batchInv.Id];
        System.assertEquals(true, updatedBatchInv.batchProcessCompleteFlag__c, 'Batch process complete flag should be set to true.');
    }
}