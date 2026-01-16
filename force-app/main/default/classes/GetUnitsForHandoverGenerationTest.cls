/**
 * @module            : Real_Estate_Module
 * @description       : test class for GetUnitsForHandoverGeneration
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : Unit Handover
 * @last modified on  : 06-04-2024
 * @last modified by  : SREERAM.R
 **/
@isTest
public class GetUnitsForHandoverGenerationTest {
  @testSetup
  static void setupTestData() {
    // Create a country
    Country__c country = new Country__c(Name = 'Test Country');
    insert country;

    // Create a project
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

    // Create properties
    Properties__c properties = new Properties__c(
      Name = 'Test Property',
      Project__c = project.Id,
      Stage__c = 'Completed',
      UOM__c = 'Sq. Meter',
      Total_Area__c = 100
    );
    insert properties;

    // Create a batch unit handover record
    Batch_Unit_Handover__c batchUnitHandover = new Batch_Unit_Handover__c(
      Description__c = 'batch handover',
      Country__c = country.Id,
      Project__c = project.Id,
      Properties__c = properties.Id
    );
    insert batchUnitHandover;

    // Create units
    List<Units__c> units = new List<Units__c>{
      new Units__c(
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
      ),
      new Units__c(
        Name = 'Unit 2',
        Status__c = 'Reserved',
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
      ),
      new Units__c(
        Name = 'Unit 3',
        Status__c = 'Available',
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
      )
    };
    insert units;
  }

  @isTest
  static void testGetUnits() {
    // Retrieve the batch unit handover record
    Batch_Unit_Handover__c batchUnitHandover = [
      SELECT Id
      FROM Batch_Unit_Handover__c
      LIMIT 1
    ];

    // Call the method and verify the results
    Test.startTest();
    List<Units__c> result = GetUnitsForHandoverGeneration.getUnits(
      batchUnitHandover.Id
    );
    Test.stopTest();

    // Assert that only the sold and reserved units are returned
    System.assertEquals(
      2,
      result.size(),
      'Only 2 units are expected to be returned'
    );
    for (Units__c unit : result) {
      System.assert(
        unit.Status__c == 'Sold' || unit.Status__c == 'Reserved',
        'Expected Sold or Reserved status'
      );
    }
  }
}