/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-06-2024
 * @last modified by  : SREERAM.R
**/
@IsTest
public with sharing class UnitSearchFieldListPreferenceSearchTest {
    @TestSetup
    static void makeData() {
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
    // Create country

    Country__c testCountry = new Country__c(Name = 'Test Country');
    insert testCountry;
    
    
    Unit_Preference__c unitPref = new Unit_Preference__c (
        Name = '2 bhk',
        Project__c = project.Id,
        Properties__c = properties.Id
        );
        insert unitPref;

    // Create unit

    Units__c unit = new Units__c(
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
    insert unit;
    // Create parking unit

    List<Units__c> parkingUnit = new List<Units__c>{
      new Units__c(
        Name = 'Unit 1',
        RecordTypeId = '012QH000000koBcYAI',
        Status__c = 'Available',
        Country__c = testCountry.Id,
        Project__c = project.Id,
        Properties__c = properties.Id,
        Batch_Handover_Flag__c = false,
        View__c = 'Palm View',
        Type__c = 'Parking',
        Parking_Type__c = 'Open Parking',
        Parking_Area__c = 123,
        Current_Selling_Price__c = 123,
        Unit_Price__c = 123,
        UOM__c = 'Sq. Meter',
        Total_Area__c = 123
      ),
      new Units__c(
        Name = 'Unit 1',
        RecordTypeId = '012QH000000koBcYAI',
        Status__c = 'Available',
        Country__c = testCountry.Id,
        Project__c = project.Id,
        Properties__c = properties.Id,
        Batch_Handover_Flag__c = false,
        View__c = 'Palm View',
        Type__c = 'Parking',
        Parking_Type__c = 'Open Parking',
        Parking_Area__c = 123,
        Current_Selling_Price__c = 123,
        Unit_Price__c = 123,
        UOM__c = 'Sq. Meter',
        Total_Area__c = 123
      ),
      new Units__c(
        Name = 'Unit 1',
        RecordTypeId = '012QH000000koBcYAI',
       
        Status__c = 'Available',
        Country__c = testCountry.Id,
        Project__c = project.Id,
        Properties__c = properties.Id,
        Batch_Handover_Flag__c = false,
        View__c = 'Palm View',
        Type__c = 'Parking',
        Parking_Type__c = 'Open Parking',
        Parking_Area__c = 123,
        Current_Selling_Price__c = 123,
        Unit_Price__c = 123,
        UOM__c = 'Sq. Meter',
        Total_Area__c = 123
      )
    };
    insert parkingUnit;

    
    } 
    @IsTest
    static void testMethodName() {
      Unit_Preference__c unitPref = [
      SELECT Id,Name
      FROM Unit_Preference__c
      LIMIT 1
    ];
      // Debug the retrieved record to ensure it's being fetched correctly
    System.debug('Unit_Preference__c record: ' + unitPref);
      String sObjectName = 'Units__c'; 
      String fieldSetName = 'Unit_Search'; 
      Id unitprefId = unitPref.Id;

        Test.startTest();
        String fieldList = UnitSearchFieldListPreferenceSearch.getFieldSet(
        sObjectName,fieldSetName
        );
        Test.stopTest();

       // Debug the returned field set JSON
    System.debug('Field Set JSON: ' + fieldList);
    
    // Additional debug to see if the retrieved JSON is empty
    if (fieldList == '[]') {
        System.debug('The field set JSON is empty. Please check the field set configuration.');
    } else {
        System.debug('The field set JSON contains data.');
    }
    
    // Assert to ensure that the JSON is not empty
    System.assertNotEquals('[]', fieldList, 'The field set JSON should not be empty.');

        
        }      
    }