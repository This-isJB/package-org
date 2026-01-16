/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : Nisha Tony
 * @group             :
 * @last modified on  : 06-05-2024
 * @last modified by  : Nisha Tony
 **/
@isTest
public with sharing class GetBeforeImagesSnagReportTest {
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
      Name ='Milestone test',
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

    Inspection_Detail__c testInspectionDetail = new Inspection_Detail__c(
        Inspection__c = testInspection.Id,
        Group__c = testGroup.Id,
        Display_Order__c = 1  
    );
    insert testInspectionDetail;

    //Create snag detail

    Snag_Detail__c testSnagDetail = new Snag_Detail__c(
        Inspection__c = testInspection.Id,
        Inspection_Detail__c = testInspectionDetail.Id
    );
    insert testSnagDetail;

    ContentVersion contentVersion = new ContentVersion(
        Title          = 'a picture',
        PathOnClient   = 'Pic.jpg',
        VersionData    = Blob.valueOf('Test Content'),
        IsMajorVersion = true
    );
    insert contentVersion;

    List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];
    //create ContentDocumentLink  record
    ContentDocumentLink cdl = new ContentDocumentLink();
    cdl.LinkedEntityId = testInspectionDetail.Id;
    cdl.ContentDocumentId = documents[0].Id;
    cdl.ShareType = 'V';
    cdl.Visibility = 'AllUsers';
    insert cdl;

    }

    @isTest
    static void testRelatedProblems() {
        // Retrieve the test Inspection Detail record ID
        Inspection_Detail__c inspectionDetail = [SELECT Id FROM Inspection_Detail__c LIMIT 1];
        
        // Call the method to test
        Test.startTest();
        List<ContentDocument> images = GetBeforeImagesSnagReport.relatedProblems(inspectionDetail.Id);
        Test.stopTest();
    }    
                   
}