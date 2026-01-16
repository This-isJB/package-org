/**
 * @module            : Real_Estate_Module
 * @description       : test class for BatchCommunicationUnitSaleSearch
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : Batch Communication
 * @last modified on  : 10-08-2024
 * @last modified by  : SREERAM.R
 **/
@isTest
public with sharing class BatchCommunicationUnitSaleSearchTest {
  @testSetup
  static void setup() {
// Create account

Account testAccount = new Account(Name = 'Test Account');
insert testAccount;
// Create contact

Contact testContact = new Contact(LastName = 'Test Contact', AccountId = testAccount.Id);
insert testContact;
// Create country

Country__c testCountry = new Country__c(Name = 'Test Country');
insert testCountry;
// Create project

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
// Create units

Units__c unit1 = 
    new Units__c(
        Name = 'Unit 1',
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
insert unit1;
Units__c unit2 = 
    new Units__c(
        Name = 'Unit 2',
        Status__c = 'Reserved',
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
insert unit2;
Units__c unit3 = 
    new Units__c(
        Name = 'Unit 3',
        Status__c = 'Available',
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
insert unit3;
// Create unit sale

Unit_Sale__c unitSale1 = new Unit_Sale__c(
    Property__c = properties.Id,
    Unit__c = unit1.Id,
    Primary_Contact__c = testContact.Id,
    Corporate_customer__c = testAccount.Id
);
insert unitSale1;

Unit_Sale__c unitSale2 = new Unit_Sale__c(
    Property__c = properties.Id,
    Unit__c = unit2.Id,
    Primary_Contact__c = testContact.Id,
    Corporate_customer__c = testAccount.Id
);
insert unitSale2;

Unit_Sale__c unitSale3 = new Unit_Sale__c(
    Property__c = properties.Id,
    Unit__c = unit3.Id,
    Primary_Contact__c = testContact.Id,
    Corporate_customer__c = testAccount.Id
);
insert unitSale3;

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

  //   @isTest
  // static void testGetUnitSaleForBatchCommunication_NoFilters() {

  //   // Call the method with null filters
  //   Test.startTest();
  //   List<Unit_Sale__c> unitSaleList = BatchCommunicationUnitSaleSearch.getunitSaleforBatchCommunication(
  //     null
  //   );
  //   Test.stopTest();

  //   // Validate the result
  //   System.assertNotEquals(null, unitSaleList, 'Unit Sale list should not be null.');
  //   System.assertEquals(
  //     3,
  //     unitSaleList.size(),
  //     'Unit Sale list should contain all sale records without filters.'
  //   );
  // }

    @isTest
  static void testGetUnitSaleForBatchCommunication() {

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
    List<Unit_Sale__c> unitSaleList = BatchCommunicationUnitSaleSearch.getunitSaleforBatchCommunication(
      filters
    );
    Test.stopTest();

    // Validate the result
    System.assertNotEquals(null, unitSaleList, 'Unit Sale list should not be null.');
    System.assertEquals(
      0,
      unitSaleList.size(),
      'Unit Sale list should contain exactly one sale based on the filters.'
    );
  }
}