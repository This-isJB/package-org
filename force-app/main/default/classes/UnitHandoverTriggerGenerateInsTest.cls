/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 09-03-2024
 * @last modified by  : SREERAM.R
**/
@isTest
public with sharing class UnitHandoverTriggerGenerateInsTest {

    @TestSetup
    static void makeData(){
        // Create Accounts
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


    Unit_Handover__c testUnitHandover1 = new Unit_Handover__c(
      Corporate_customer__c = testAccount.Id,
      Customer_Contact__c = testContact.Id,
      Project__c = project.Id,
      Property__c = properties.Id,
      Unit__c = unit.Id,
      Current_Stage__c = 'Internal Inspection'
    );
    insert testUnitHandover1;

    Unit_Handover__c testUnitHandover2 = new Unit_Handover__c(
      Corporate_customer__c = testAccount.Id,
      Customer_Contact__c = testContact.Id,
      Project__c = project.Id,
      Property__c = properties.Id,
      Unit__c = unit.Id,
      Current_Stage__c = 'Customer Interaction'
    );
    insert testUnitHandover2;
testUnitHandover1.Generate_Inspection_Flag__c = True;
update testUnitHandover1;
testUnitHandover2.Generate_Inspection_Flag__c = True;
update testUnitHandover2;
    }
    @IsTest
    static void testMethodName() {
        List<Inspection__c> inspection = [SELECT Id from Inspection__c];
        System.assertEquals(2, inspection.size(), 'inspection created two');
    }
}