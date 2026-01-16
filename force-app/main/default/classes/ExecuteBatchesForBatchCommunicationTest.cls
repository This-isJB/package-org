@isTest
public with sharing class ExecuteBatchesForBatchCommunicationTest {
    @isTest
    static void testBatchExecution1() {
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
        ExecuteBatchesForBatchCommunication.executeBatchJobs(recordIds,null,null,null,null);
        Test.stopTest();
    }
    @isTest
    static void testBatchExecution2() {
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
        ExecuteBatchesForBatchCommunication.executeBatchJobs(null,recordIds,null,null,null);
        Test.stopTest();
    }

}