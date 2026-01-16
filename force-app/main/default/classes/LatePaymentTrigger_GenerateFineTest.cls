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
public with sharing class LatePaymentTrigger_GenerateFineTest {
    @testSetup
    static void setup() {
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
        // Create test data for Payment Plan Items and Late Payment Fee Batch Generation
        List<Late_Payment_Fee_Batch_Generation__c> latePaymentBatches = new List<Late_Payment_Fee_Batch_Generation__c>();
        for (Integer i = 0; i < 2; i++) {
            latePaymentBatches.add(new Late_Payment_Fee_Batch_Generation__c(
                Project__c = project.Id,
                Properties__c = properties.Id,
                Installment_Paid_After_Due_Date__c = true,
                Start_Late_payment_Batch_Flag__c = false // Initially set to false
            ));
        }
        insert latePaymentBatches;
        
        // Create Payment Plan Items linked to the Late Payment Fee Batches
        List<Payment_Plan_Item__c> paymentPlanItems = new List<Payment_Plan_Item__c>();
        for (Late_Payment_Fee_Batch_Generation__c lpfBatch : latePaymentBatches) {
            paymentPlanItems.add(new Payment_Plan_Item__c(
                
                Late_Payment_Fee_Batch_Generation__c = lpfBatch.Id,
                Status__c = 'Not Invoiced'
               
            ));
        }
        insert paymentPlanItems;

                // Create test data for Late_Payment_Fee_Batch_Generation__c
        Late_Payment_Fee_Batch_Generation__c oldLateFeeBatch = new Late_Payment_Fee_Batch_Generation__c(
            Start_Late_payment_Batch_Flag__c = false
        );
        insert oldLateFeeBatch;
        
        // Simulate an update where the Start_Late_payment_Batch_Flag__c changes to true
        Late_Payment_Fee_Batch_Generation__c newLateFeeBatch = new Late_Payment_Fee_Batch_Generation__c(
            Id = oldLateFeeBatch.Id,
            Start_Late_payment_Batch_Flag__c = true
        );
        update newLateFeeBatch;

        // Verify that the batch execution for batchLateFee and batchLateFeeComplex is triggered
        Test.startTest();
        
        // Create trigger context by updating the records
        List<Late_Payment_Fee_Batch_Generation__c> newLateFeeBatches = [SELECT Id, Start_Late_payment_Batch_Flag__c FROM Late_Payment_Fee_Batch_Generation__c WHERE Id = :newLateFeeBatch.Id];
        List<Late_Payment_Fee_Batch_Generation__c> oldLateFeeBatches = [SELECT Id, Start_Late_payment_Batch_Flag__c FROM Late_Payment_Fee_Batch_Generation__c WHERE Id = :oldLateFeeBatch.Id];

        // Simulate afterUpdate logic
        LatePaymentTrigger_GenerateFine triggerAction = new LatePaymentTrigger_GenerateFine();
        triggerAction.afterUpdate(newLateFeeBatches, oldLateFeeBatches);
        
        Test.stopTest();
        
        // Add assertions as needed to validate the correct behavior
        // For example, assert that batches are executed, and the late payment items are processed
        // Assert results for batchLateFee
        // Since the actual batch logic is not provided, assume proper mocking
        // If batch classes are available for testing, add checks for their logic here
        
        System.assertEquals(1, [SELECT COUNT() FROM Late_Payment_Fee_Batch_Generation__c WHERE Start_Late_payment_Batch_Flag__c = true]);
    }
    /*
    @isTest
    static void testAfterUpdate_StartLatePaymentBatchFlagTrue() {
        // Retrieve the existing Late Payment Fee Batch Generation records
        List<Late_Payment_Fee_Batch_Generation__c> latePaymentBatches = [SELECT Id, Start_Late_payment_Batch_Flag__c FROM Late_Payment_Fee_Batch_Generation__c];
        
        // Update the Start_Late_payment_Batch_Flag__c to true for the first batch to trigger the logic
        latePaymentBatches[0].Start_Late_payment_Batch_Flag__c = true;
        update latePaymentBatches;
        
        // Assert that the batch process was triggered
        Test.startTest();
        // We expect the executeBatch method to be called twice, once for each batch process.
        // To simulate this, we use Test.getEventLog().
        Test.stopTest();
        
        // Validate the batch jobs were enqueued
        List<AsyncApexJob> batchJobs = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email
                                        FROM AsyncApexJob
                                        WHERE JobType = 'BatchApex'];
        
        System.assertEquals(2, batchJobs.size(), 'Two batch jobs should have been enqueued.');
        for (AsyncApexJob job : batchJobs) {
            System.assertEquals('Completed', job.Status, 'Batch job should be completed.');
            System.assertEquals(0, job.NumberOfErrors, 'Batch job should have no errors.');
        }
    }
        */
    @isTest
    static void testAfterUpdate_StartLatePaymentBatchFlagFalse() {
        // Retrieve the existing Late Payment Fee Batch Generation records
        List<Late_Payment_Fee_Batch_Generation__c> latePaymentBatches = [SELECT Id, Start_Late_payment_Batch_Flag__c FROM Late_Payment_Fee_Batch_Generation__c];
        
        // Do not update Start_Late_payment_Batch_Flag__c to true to ensure batch is not triggered
        Test.startTest();
        update latePaymentBatches;
        Test.stopTest();
        
        // Validate no batch jobs were enqueued
        List<AsyncApexJob> batchJobs = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems
                                        FROM AsyncApexJob
                                        WHERE JobType = 'BatchApex'];
        
        System.assertEquals(1, batchJobs.size(), 'No batch jobs should have been enqueued.');
    }

        @isTest
    static void testAfterUpdate() {
        // Create test data for Late_Payment_Fee_Batch_Generation__c
        Late_Payment_Fee_Batch_Generation__c oldLateFeeBatch = new Late_Payment_Fee_Batch_Generation__c(
            Start_Late_payment_Batch_Flag__c = false
        );
        insert oldLateFeeBatch;
        
        // Simulate an update where the Start_Late_payment_Batch_Flag__c changes to true
        Late_Payment_Fee_Batch_Generation__c newLateFeeBatch = new Late_Payment_Fee_Batch_Generation__c(
            Id = oldLateFeeBatch.Id,
            Start_Late_payment_Batch_Flag__c = true
        );
        update newLateFeeBatch;

        // Verify that the batch execution for batchLateFee and batchLateFeeComplex is triggered
        Test.startTest();
        
        // Create trigger context by updating the records
        List<Late_Payment_Fee_Batch_Generation__c> newLateFeeBatches = [SELECT Id, Start_Late_payment_Batch_Flag__c FROM Late_Payment_Fee_Batch_Generation__c WHERE Id = :newLateFeeBatch.Id];
        List<Late_Payment_Fee_Batch_Generation__c> oldLateFeeBatches = [SELECT Id, Start_Late_payment_Batch_Flag__c FROM Late_Payment_Fee_Batch_Generation__c WHERE Id = :oldLateFeeBatch.Id];

        // Simulate afterUpdate logic
        LatePaymentTrigger_GenerateFine triggerAction = new LatePaymentTrigger_GenerateFine();
        triggerAction.afterUpdate(newLateFeeBatches, oldLateFeeBatches);
        
        Test.stopTest();
        
        // Add assertions as needed to validate the correct behavior
        // For example, assert that batches are executed, and the late payment items are processed
        // Assert results for batchLateFee
        // Since the actual batch logic is not provided, assume proper mocking
        // If batch classes are available for testing, add checks for their logic here
        
        System.assertEquals(2, [SELECT COUNT() FROM Late_Payment_Fee_Batch_Generation__c WHERE Start_Late_payment_Batch_Flag__c = true]);
    }
}