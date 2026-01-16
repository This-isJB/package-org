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
public with sharing class InspectionTriggerGenerateSnagsTest {
@IsTest
static void testMethodName() {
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
      Type__c = 'Shop',
      Current_Selling_Price__c = 123,
      Unit_Price__c = 123,
      UOM__c = 'Sq. Meter',
      Total_Area__c = 123,
      Bedrooms__c = 2
    );
    insert unit;
        //Create unit sale


    Unit_Sale__c unitSale = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id,
      Status__c = 'Sold'
    );
    insert unitSale;
    //Insert batch handover
    Batch_Unit_Handover__c batchHandover = new Batch_Unit_Handover__c(Country__c=country.Id,Project__c=project.Id,Properties__c=properties.Id);
    insert batchHandover;
                // Insert an Inspection Template
        Inspection_Template__c inspectionTemplate = new Inspection_Template__c(
            Bedrooms__c = 2,
            Status__c = 'Active',
            Unit_Type__c = 'Shop',
            Template_For__c ='Unit Handover'
        );
        insert inspectionTemplate;

            //Insert unit handover


    Unit_Handover__c testUnitHandover = new Unit_Handover__c(
      Corporate_customer__c = testAccount.Id,
      Customer_Contact__c = testContact.Id,
      Project__c = project.Id,
      Property__c = properties.Id,
      Unit__c = unit.Id,
      Batch_Unit_Handover__c = batchHandover.Id,
      Unit_Sale__c = unitSale.Id,
      Inspection_Template__c = inspectionTemplate.Id
    );
    insert testUnitHandover;
        //Insert inspection


    Inspection__c testInspection = new Inspection__c(
      Unit__c = unit.Id,
      Unit_Handover__c = testUnitHandover.Id,
      Inspection_Template__c = inspectionTemplate.Id,
      Inspection_Complete_Trigger_Flag__c = False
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

    Inspection_Detail__c testInspectiondetail = new Inspection_Detail__c(
      Inspection__c = testInspection.Id,
      Group__c = testGroup.Id,
      Inspection_Detail_Updated_Flag__c = False,
      Inspection_Details_Type__c = 'Internal',
Inspection_Template__c = inspectionTemplate.Id,
Type__c = 'Rating',
Priority__c = 'Minor',
Multi_Option__c='' ,
Problem_Detected_Flag__c = True,
// Problems_Selected__c = testProblems[0].Id+';'+testProblems[1].Id+';'+testProblems[2].Id+';',
Item__c = 'wall',
Display_Order__c = 1,
Condition__c = 'Good'
    );
        insert testInspectiondetail;
                    // Insert problem


    List<Problem__c> testProblems = new List<Problem__c>{
      new Problem__c(
        Name = 'Test problem1',
        Inspection_Template__c = inspectionTemplate.Id,
        Selected__c = true,
        Inspection_Detail__c = testInspectiondetail.Id
      ),
      new Problem__c(
        Name = 'Test problem2',
        Inspection_Template__c = inspectionTemplate.Id,
        Selected__c = true,
        Inspection_Detail__c = testInspectiondetail.Id
      ),
      new Problem__c(
        Name = 'Test problem3',
        Inspection_Template__c = inspectionTemplate.Id,
        Selected__c = true,
        Inspection_Detail__c = testInspectiondetail.Id
      )
    };
    insert testProblems;




        testInspectiondetail.Problems_Selected__c = testProblems[0].Id+';'+testProblems[1].Id+';'+testProblems[2].Id+';';
    update testInspectiondetail;
      testInspectiondetail.Inspection_Detail_Updated_Flag__c= True;
      update testInspectiondetail;
      testInspection.Inspection_Complete_Trigger_Flag__c = True;
      update testInspection;
}
}