/**
 * @module            : Real_Estate_Module
 * @description       : test class for BatchCommunicationPpiSearch
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : Batch Communication
 * @last modified on  : 10-08-2024
 * @last modified by  : SREERAM.R
 **/
@isTest
public class BatchCommunicationPpiSearchTest {
  // Helper method to create test data
  private static void createTestData() {
    //account

    Account testAccount = new Account(Name = 'Test Account');
    insert testAccount;
    //contact

    Contact testContact = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount.Id
    );
    insert testContact;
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
    //milestone

    Milestone__c milestone = new Milestone__c(
      Name = 'Milestone test',
      Tentative_Due_Date_of_Completion__c = Date.today()
    );
    insert milestone;
    List<Payment_Plan_Item__c> ppis = new List<Payment_Plan_Item__c>();
    //country

    Country__c country = new Country__c(Name = 'Test Country');
    //unit
    Units__c unit = new Units__c(
      Name = 'Unit 1',
      Status__c = 'Sold',
      Country__c = country.Id,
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
    //payment plan item
    for (Integer i = 0; i < 5; i++) {
      Payment_Plan_Item__c ppi = new Payment_Plan_Item__c(
        Amount__c = 1000 * i,
        Milestone__c = milestone.Id,
        Customer_Account__c = testAccount.Id,
        Contact__c = testContact.Id,
        Units__c = unit.Id,
        Properties__c = properties.Id,
        Project__c = project.Id,
        Status__c = 'Invoiced',
        Actual_Due_Date__c = Date.today()
      );
      ppis.add(ppi);
    }

    insert ppis;
  }

  @isTest
  static void testGetFilterValues() {
    // Call the method
    Test.startTest();
    BatchCommunicationFilters filters = BatchCommunicationPpiSearch.getFilterValues();
    Test.stopTest();

    // Validate the result
    System.assertNotEquals(null, filters, 'Filter values should be null.');
  }

  @isTest
  static void testGetPpiForBatchCommunication() {
    // Create test data
    createTestData();

    // Create a filter
    BatchCommunicationFilters filters = new BatchCommunicationFilters();
    filters.projectName = 'Test Project';
    filters.unitName = 'Unit 1';
    filters.contactName = 'Test Contact';
    filters.accountName = 'Test Account';
    filters.milestoneName = 'Milestone test';
    filters.dueFromDate = Date.today().addDays(-1);
    filters.dueToDate = Date.today().addDays(2);

    // Call the method
    Test.startTest();
    List<Payment_Plan_Item__c> ppiList = BatchCommunicationPpiSearch.getppiforBatchCommunication(
      filters
    );
    Test.stopTest();

    // Validate the result
    System.assertNotEquals(null, ppiList, 'PPI list should not be null.');
    System.assertEquals(
      4,
      ppiList.size(),
      'PPI list should contain exactly one item based on the filters.'
    );
  }

  // @isTest
  // static void testGetPpiForBatchCommunication_NoFilters() {
  //   // Create test data
  //   createTestData();

  //   // Call the method with null filters
  //   Test.startTest();
  //   List<Payment_Plan_Item__c> ppiList = BatchCommunicationPpiSearch.getppiforBatchCommunication(
  //     null
  //   );
  //   Test.stopTest();

  //   // Validate the result
  //   System.assertNotEquals(null, ppiList, 'PPI list should not be null.');
  //   System.assertEquals(
  //     5,
  //     ppiList.size(),
  //     'PPI list should contain all items without filters.'
  //   );
  // }

  @isTest
  static void testGetPpiForBatchCommunication_InvalidFilters() {
    // Create test data
    createTestData();

    // Create a filter that will not match any records
    BatchCommunicationFilters filters = new BatchCommunicationFilters();
    filters.projectName = 'NonExistentProject';

    // Call the method
    Test.startTest();
    List<Payment_Plan_Item__c> ppiList = BatchCommunicationPpiSearch.getppiforBatchCommunication(
      filters
    );
    Test.stopTest();

    // Validate the result
    System.assertNotEquals(null, ppiList, 'PPI list should not be null.');
    System.assertEquals(
      0,
      ppiList.size(),
      'PPI list should be empty for non-matching filters.'
    );
  }

  // @isTest
  // static void testGetPpiForBatchCommunication_NullFilters() {
  //   // Create test data
  //   createTestData();

  //   // Call the method with null filters
  //   Test.startTest();
  //   List<Payment_Plan_Item__c> ppiList = BatchCommunicationPpiSearch.getppiforBatchCommunication(
  //     null
  //   );
  //   Test.stopTest();

  //   // Validate the result
  //   System.assertNotEquals(null, ppiList, 'PPI list should not be null.');
  //   System.assertEquals(
  //     5,
  //     ppiList.size(),
  //     'PPI list should contain all items without filters.'
  //   );
  // }
}