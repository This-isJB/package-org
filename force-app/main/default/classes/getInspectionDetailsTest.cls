/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 09-09-2024
 * @last modified by  : SREERAM.R
**/
@IsTest
public with sharing class getInspectionDetailsTest {
@TestSetup
static void makeData(){
    // Create Account
    Account testAccount = new Account(Name = 'Test Account 1', Industry = 'Technology', Type = 'Prospect');
    insert testAccount;
    // Create Contacts
    Contact testContact = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount.Id
    );
    insert testContact;
        // Create Projects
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
        //Create property


    Properties__c properties = new Properties__c(
      Name = 'Test Property',
      Project__c = project.Id,
      Stage__c = 'Completed',
      UOM__c = 'Sq. Meter',
      Total_Area__c = 100
    );
    insert properties;
         //Create country


     Country__c country = new Country__c(Name = 'Test Country');
Insert country;
    //Create unit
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
        //Insert unit handover


    Unit_Handover__c testUnitHandover = new Unit_Handover__c(
      Corporate_customer__c = testAccount.Id,
      Customer_Contact__c = testContact.Id,
      Project__c = project.Id,
      Property__c = properties.Id,
      Unit__c = unit.Id
    );
    insert testUnitHandover;
        //Insert inspection


    Inspection__c testInspection = new Inspection__c(
      Unit__c = unit.Id,
      Unit_Handover__c = testUnitHandover.Id
    );
    insert testInspection;
        //Insert group


    Group__c testGroup = new Group__c(
      Name = 'test group',
      Display_Order__c = 1,
      Language__c = 'English'
    );
    insert testGroup;
        //Insert inspection detail


    Inspection_Detail__c testInspectionDetail = new Inspection_Detail__c(
        Inspection__c = testInspection.Id,
        Group__c = testGroup.Id,
        Display_Order__c = 1  
    );
    insert testInspectionDetail;
            // Create related Inspection Template record
        Inspection_Template__c testInspectionTemplate = new Inspection_Template__c(Name = 'Test Template');
        insert testInspectionTemplate;
        // Insert problem


    List<Problem__c> testProblems = new List<Problem__c>{
      new Problem__c(
        Name = 'Test problem',
        Inspection_Template__c = testInspectionTemplate.Id
      ),
      new Problem__c(
        Name = 'Test problem',
        Inspection_Template__c = testInspectionTemplate.Id
      ),
      new Problem__c(
        Name = 'Test problem',
        Inspection_Template__c = testInspectionTemplate.Id
      )
    };
    insert testProblems;
}
    @isTest
    static void testGetInspectionDetails() {
        // Retrieve the Inspection record
        Inspection__c inspection = [SELECT Id FROM Inspection__c LIMIT 1];
        
        // Test the method
        Test.startTest();
        List<Inspection_Detail__c> result = getInspectionDetails.getInspectionDetails(inspection.Id);
        Test.stopTest();
    }
}