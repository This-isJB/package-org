/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : InspectionTemplate
 * @last modified on  : 06-07-2024
 * @last modified by  : SREERAM.R
 **/
@IsTest
public with sharing class GetInspectionDetailsInspecTempTest {
  @TestSetup
  static void makeData() {
    // Create account

    Account testAccount = new Account(Name = 'Test Account');
    insert testAccount;

    // Create contact

    Contact testContact = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount.Id
    );
    insert testContact;
    // Create country

    Country__c testCountry = new Country__c(Name = 'Test Country');
    insert testCountry;
    // Create milestone

    Milestone__c milestone = new Milestone__c(
      Name = 'Milestone test',
      Tentative_Due_Date_of_Completion__c = Date.today()
    );
    insert milestone;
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
    // Create Unit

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
    //Create group

    Group__c testGroup = new Group__c(
      Name = 'test group',
      Display_Order__c = 1,
      Language__c = 'English'
    );
    insert testGroup;
    //Create unit handover

    Unit_Handover__c testUnitHandover = new Unit_Handover__c(
      Corporate_customer__c = testAccount.Id,
      Customer_Contact__c = testContact.Id,
      Project__c = project.Id,
      Property__c = properties.Id,
      Unit__c = unit.Id
    );
    insert testUnitHandover;
    //Create inspection

    Inspection__c testInspection = new Inspection__c(
      Unit__c = unit.Id,
      Unit_Handover__c = testUnitHandover.Id
    );
    insert testInspection;
    //Create inspection detail

    List<Inspection_Detail__c> testInspectionDetail = new List<Inspection_Detail__c>{
        new Inspection_Detail__c(Inspection__c=testInspection.Id,Group__c=testGroup.Id,Display_Order__c=1),
        new Inspection_Detail__c(Inspection__c=testInspection.Id,Group__c=testGroup.Id,Display_Order__c=2),
        new Inspection_Detail__c(Inspection__c=testInspection.Id,Group__c=testGroup.Id,Display_Order__c=3)
  };
    insert testInspectionDetail;
  }

  @IsTest
  static void testGetInspectionDeatils() {
        Inspection__c testInspection = [SELECT Id FROM Inspection__c LIMIT 1];
        
    Test.startTest();
    List<Inspection_Detail__c> testInspectionDetail = GetInspectionDetailsInspectionTemplate.getInspectionDetails(testInspection.Id);
    Test.stopTest();

    // Assert that only the sold and reserved units are returned
    System.assertEquals(
      3,
      testInspectionDetail.size(),
      'Only 3 inspection details are expected to be returned'
    );
  }
}