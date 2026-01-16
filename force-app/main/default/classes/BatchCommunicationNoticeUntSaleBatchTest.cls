/**
 * @module            : Real_Estate_Module
 * @description       : test class for BatchCommunicationNoticeUntSaleBatchTest
 * @namespace         :
 * @author            : Nisha Tony
 * @group             : Batch Communication
 * @last modified on  : 09-02-2024
 * @last modified by  : Nisha Tony
 **/
@isTest
public with sharing class BatchCommunicationNoticeUntSaleBatchTest {
    @isTest
    static void testBatchCommunicationBulkNoticeUS() {
        // Create test data
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Contact testContact = new Contact(
            LastName = 'Test Contact',
            AccountId = testAccount.Id,
            MobilePhone = '1234567890'
        );
        insert testContact;

        Project__c testProject = new Project__c(
            Name = 'Test Project',
            Stage__c = 'Completed',
            Country__c = 'India',
            State__c = 'Kerala',
            City__c = 'Kochi',
            UOM__c = 'Sq. Meter',
            Total_Area__c = 1000.00,
            Broker_Commission__c = 3.00
        );
        insert testProject;

        Properties__c testProperty = new Properties__c(
            Name = 'Test Property',
            Project__c = testProject.Id,
            Stage__c = 'Completed',
            UOM__c = 'Sq. Meter',
            Total_Area__c = 100
        );
        insert testProperty;

        Units__c testUnit = new Units__c(
            Name = 'Test Unit',
            Status__c = 'Sold',
            Project__c = testProject.Id,
            Properties__c = testProperty.Id,
            Current_Selling_Price__c = 123.0,
            Unit_Price__c = 123.0,
            UOM__c = 'Sq. Meter',
            Total_Area__c = 123.0
        );
        insert testUnit;

        Unit_Sale__c testUnitSale = new Unit_Sale__c(
            Unit__c = testUnit.Id,
            Primary_Contact__c = testContact.Id,
            Corporate_customer__c = testAccount.Id,
            Project__c = testProject.Id,
            Property__c = testProperty.Id
        );
        insert testUnitSale;

        Batch_Communication__c testBatchComm = new Batch_Communication__c(
            Notification_For__c = 'Unit Sale',
            Notification_Type__c = 'SMS',
            Type__c = 'Bulk Notice',
            Status__c = 'Approved'
        );
        insert testBatchComm;

        testUnitSale.Batch_Communication__c = testBatchComm.Id;
        update testUnitSale;

        // Create a set of record IDs for the batch
        Set<Id> recordIds = new Set<Id>{testBatchComm.Id};

        // Start the test
        Test.startTest();

        // Execute the batch
        batchCommunicationNoticeUnitSaleBatch batch = new batchCommunicationNoticeUnitSaleBatch(recordIds);
        Database.executeBatch(batch);

        // Stop the test
        Test.stopTest();

        // Perform assertions

        List<Batch_Communication__c> updatedBatchComm = [
            SELECT Id, created_sms__c
            FROM Batch_Communication__c
            WHERE Id = :testBatchComm.Id
        ];
        List<Notice__c> createdNotices = [SELECT Id, Status__c, Type__c, Batch_Communication__c FROM Notice__c WHERE Batch_Communication__c = :testBatchComm.Id];
        System.assertEquals(1, createdNotices.size(), 'Five Notice records should be created.');
    }    	
}