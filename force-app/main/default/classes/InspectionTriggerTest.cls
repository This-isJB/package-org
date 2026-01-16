/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-08-2024
 * @last modified by  : SREERAM.R
**/
@isTest
public with sharing class InspectionTriggerTest {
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
      Inspection_Template__c = inspectionTemplate.Id
    );
    insert testInspection;
        //Insert group

            Group__c testGroup = new Group__c(
      Name = 'test group',
      Display_Order__c = 1,
      Language__c = 'English'
    );
    insert testGroup;
        // Insert problem


    List<Problem__c> testProblems = new List<Problem__c>{
      new Problem__c(
        Name = 'Test problem1',
        Inspection_Template__c = inspectionTemplate.Id
      ),
      new Problem__c(
        Name = 'Test problem2',
        Inspection_Template__c = inspectionTemplate.Id
      ),
      new Problem__c(
        Name = 'Test problem3',
        Inspection_Template__c = inspectionTemplate.Id
      )
    };
    insert testProblems;
    //Insert question


    List<Questions__c> testQuestion = new List<Questions__c>{
      new Questions__c(
        Inspection_Template__c = inspectionTemplate.Id,
        Display_Order__c =1,
        Group__c = testGroup.Id,
        Problems__c =testProblems[0].id,
        Question__c ='wall',
        Type__c ='Rating',
        Priority__c = 'Minor',
        Language__c = 'English'
      ),
      new Questions__c(
        Inspection_Template__c = inspectionTemplate.Id,
        Display_Order__c =2,
        Group__c = testGroup.Id,
        Problems__c =testProblems[1].id+';'+testProblems[2].id+';',
        Question__c ='floor',
        Type__c ='Rating',
        Priority__c = 'Minor',
        Language__c = 'English'
      ),
      new Questions__c(
        Inspection_Template__c = inspectionTemplate.Id,
        Display_Order__c =3,
        Group__c = testGroup.Id,
        Problems__c =testProblems[2].id,
        Question__c ='roof',
        Type__c ='Rating',
        Priority__c = 'Minor',
        Language__c = 'English'
      )
    };
    insert testQuestion;
    testInspection.Generate_Inspection_Flag__c = True;
    update testInspection;
    testInspection.Generate_External_Inspection_Flag__c = True;
    update testInspection;
    List<Inspection_Detail__c> inspectionDetails = [SELECT Id FROM Inspection_Detail__c];
    List<Inspection_Detail__c> inspectionDetailsUpdate = new List<Inspection_Detail__c>();
        for(Inspection_Detail__c inspectionDetail : inspectionDetails){
      Inspection_Detail__c inspecDetail = new Inspection_Detail__c();
      inspecDetail.Id = inspectionDetail.Id;
      inspecDetail.Inspection_Detail_Updated_Flag__c= True;
      inspectionDetailsUpdate.add(inspecDetail);
    }
    // update inspectionDetailsUpdate;
    for(Inspection_Detail__c inspectionDetail : inspectionDetails){
      Inspection_Detail__c inspecDetail = new Inspection_Detail__c();
      inspecDetail.Id = inspectionDetail.Id;
      inspecDetail.Problem_Detected_Flag__c= True;
      inspectionDetailsUpdate.add(inspecDetail);
    }
    // update inspectionDetailsUpdate;
    List<Problem__c> problems = [SELECT Id FROM Problem__c];
        List<Problem__c> problemUpdate = new List<Problem__c>();
    for(Problem__c problem : problems){
      Problem__c prob = new Problem__c();
      prob.Id= problem.Id;
      prob.Selected__c = True;
      problemUpdate.add(prob);
    }
    update problemUpdate;
    testInspection.Inspection_Complete_Trigger_Flag__c = True;
    update testInspection;
system.debug(problems);
  }
}