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
public with sharing class BatchHandoverTest {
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
        List<Units__c> unitsToInsert = new List<Units__c>();

        //Insert Batch Unit Handover
        Batch_Unit_Handover__c batchUnitHdOvr = new Batch_Unit_Handover__c (
            Description__c = 'Batch Handover Test',
            Project__c = project.Id,
            Properties__c = properties.Id,
            Approval_Flag__c = false
        );
        insert batchUnitHdOvr;
        
        // Insert units
        for (Integer i = 0; i < 5; i++) {
            Units__c unit = new Units__c(
                Name = 'Test Unit',
                Status__c = 'Reserved',
                Country__c = testCountry.Id,
                Project__c = project.Id,
                Properties__c = properties.Id,
                Batch_Handover_Flag__c = false,
                View__c = 'Palm View',
                Type__c = 'Apartment',
                Current_Selling_Price__c = 123,
                Unit_Price__c = 123,
                UOM__c = 'Sq. Meter',
                Total_Area__c = 123,
                Bedrooms__c = 3,
                Batch_Unit_Handover__c = batchUnitHdOvr.Id
                );
                unitsToInsert.add(unit);
            }
        insert unitsToInsert;

        //Inspection Template
        Inspection_Template__c inspecTemplate = new Inspection_Template__c(
            Name = 'Inspection Template Test',
            Bedrooms__c = 3,
            Template_For__c = 'Unit Handover',
            Unit_Type__c = 'Apartment'
        );
        insert inspecTemplate;

        // Update the Batch_Unit_Handover__c record to set Approval_Flag__c to true
        batchUnitHdOvr.Approval_Flag__c = true;
        update batchUnitHdOvr;

        // Execute the batch class
        Test.startTest();
        Set<Id> batchIds = new Set<Id> { batchUnitHdOvr.Id };
        batchHandover batchJob = new batchHandover(batchIds);
        Database.executeBatch(batchJob);
        Test.stopTest();

        // Assertions to check that Unit_Handover__c records were created
        List<Unit_Handover__c> unitHandovers = [SELECT Id, Batch_Unit_Handover__c, Customer_Contact__c, Project__c, Property__c, Unit__c, Inspection_Template__c FROM Unit_Handover__c WHERE Batch_Unit_Handover__c = :batchUnitHdOvr.Id];
        System.assertEquals(10, unitHandovers.size(), 'There should be 5 Unit Handover records created.');

        

        // Check if Inspection Template is assigned correctly
        for (Unit_Handover__c unitHandover : unitHandovers) {
            System.assertNotEquals(null, unitHandover.Inspection_Template__c, 'Inspection Template should be assigned.');
        }
    }
}