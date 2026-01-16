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
public class batchCommunicationBulkNotificationTest {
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


        // Create Batch_Communication__c record
        Batch_Communication__c batchComm = new Batch_Communication__c(
            Notice_For__c = 'Payment Reminder',
            Reminder_Type__c = 'Reminder',
            Notification_For__c = 'Payment Plan',
            Notification_Type__c = 'SMS',
            Type__c = 'Bulk Notification'
        );
        insert batchComm;

        // Create Payment_Plan_Item__c record
        Payment_Plan_Item__c ppi = new Payment_Plan_Item__c(
            Actual_Due_Date__c = Date.today(),
            Units__c = unit.Id,
            Contact__c = testContact.Id,
            Customer_Account__c = testAccount.Id,
            Amount__c = 100.0,
            Project__c = project.Id,
            Properties__c = properties.Id,
            Tax_Amount__c = 10.0,
            Total_Amount_Excluding_Tax__c = 90.0,
            Unit_Sale__c = unitSale.Id,
            Batch_Communication__c = batchComm.Id
        );
        insert ppi;
        // Create a set of record IDs for the batch
        Set<Id> recordIds = new Set<Id>{batchComm.Id};
        // Start the test
        Test.startTest();

        // Execute the batch
        batchCommunicationBulkNotification batch = new batchCommunicationBulkNotification(recordIds);
        Database.executeBatch(batch);
 
        // Stop the test
        Test.stopTest();
        // Verify the results
        List<SMS__c> smsList = [SELECT Id, Status__c, Payment_Plan_Item__c, Mobile_Number__c FROM SMS__c WHERE Batch_Communication__c = :batchComm.Id];
        System.assertEquals(1, smsList.size(), 'One SMS record should have been created.');
        System.assertEquals('Open', smsList[0].Status__c, 'The status of the SMS should be Open.');
        System.assertEquals(ppi.Id, smsList[0].Payment_Plan_Item__c, 'The SMS should be linked to the correct Payment Plan Item.');
        System.assertEquals(null, smsList[0].Mobile_Number__c, 'The SMS should have the correct mobile number.');

        // Verify the Batch_Communication__c record was updated
        Batch_Communication__c updatedBatchComm = [SELECT Id, created_sms__c FROM Batch_Communication__c WHERE Id = :batchComm.Id];
        System.assert(updatedBatchComm.created_sms__c, 'The created_sms__c field should be true.');
    }	
}