/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : Nisha Tony
 * @group              : 
 * @last modified on   : 11-07-2024
 * @last modified by   : Nisha Tony
 * @last modification  : 
**/
@isTest
public class batchCommunicationBulkNotificationUSTest {
@isTest
    static void testBatchCommunicationBulkNotificationUS() {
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
            Type__c = 'Bulk Notification',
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
        batchCommunicationBulkNotificationUS batch = new batchCommunicationBulkNotificationUS(recordIds);
        Database.executeBatch(batch);

        // Stop the test
        Test.stopTest();

        // Perform assertions
        List<SMS__c> smsRecords = [
            SELECT Id, Batch_Communication__c, Status__c, Unit_Sale__c, Mobile_Number__c
            FROM SMS__c
        ];
        System.assertEquals(1, smsRecords.size(), 'Expected 1 SMS record to be created.');
        System.assertEquals(testBatchComm.Id, smsRecords[0].Batch_Communication__c, 'Batch Communication Id does not match.');
        System.assertEquals(testUnitSale.Id, smsRecords[0].Unit_Sale__c, 'Unit Sale Id does not match.');
        System.assertEquals('1234567890', smsRecords[0].Mobile_Number__c, 'Mobile number does not match.');

        List<Batch_Communication__c> updatedBatchComm = [
            SELECT Id, created_sms__c
            FROM Batch_Communication__c
            WHERE Id = :testBatchComm.Id
        ];
        System.assertEquals(true, updatedBatchComm[0].created_sms__c, 'created_sms__c should be true.');
    }    	
}