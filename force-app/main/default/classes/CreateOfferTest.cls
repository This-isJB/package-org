/**
 * @module            : Real_Estate_Module
 * @description       : test class for CreateOffer
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : Unit Search
 * @last modified on  : 10-07-2024
 * @last modified by  : Nisha Tony
**/
@IsTest
public with sharing class CreateOfferTest {
  @TestSetup
  static void makeData() {
          Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
    // Create account

    Account testAccount = new Account(Name = 'Test Account');
    insert testAccount;

    // Create contact

    Contact testContact = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount.Id,
      Email = 'sr@gmail.com'
    );
    insert testContact;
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
    // Create unit

    Units__c unit = new Units__c(
      Name = 'Unit 1',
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
    insert unit;
    // Create enquiry

    Enquiry__c enquiry = new Enquiry__c(
      Account__c = testAccount.Id,
      Contact__c = testContact.Id
    );
    insert enquiry;
    // Create parking unit

    List<Units__c> parkingUnit = new List<Units__c>{
      new Units__c(
        Name = 'Unit 1',
        RecordTypeId = '012QH000000koBcYAI',
        Status__c = 'Sold',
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
        Status__c = 'Sold',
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
        Status__c = 'Sold',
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
    Opportunity opp = new Opportunity(Name = 'opp', CloseDate = Date.Today(), StageName = 'Prospecting');
    Insert opp;
  }
  @IsTest
  static void testCreateOffer() {
    String oppId = [SELECT Id FROM Opportunity LIMIT 1].Id;
    Opportunity opp = [SELECT Id, Name FROM Opportunity WHERE Id = :oppId];
        Units__c unit = [
      SELECT Id
      FROM Units__c
      WHERE Type__c != 'Parking'
      LIMIT 1
    ];
    List<Id> unitDetails = new List<Id>{ unit.Id };
    String unitDetailId = String.valueOf(unit.Id);
    List<Units__c> parkingUnit = [
      SELECT Id
      FROM Units__c
      WHERE Type__c = 'Parking'
    ];
    List<String> parkingUnitIds = new List<String>();
    Map<String, List<String>> parkingUnitDetails = new Map<String, List<String>>{unitDetailId => parkingUnitIds};
    Enquiry__c enquiry = [SELECT Id FROM Enquiry__c LIMIT 1];
    String enquiryId = String.valueOf(enquiry.Id);
    CreateOfferSalesProposalData createOfferSalesProposalData1 = CreateSalesProposal.getFormData();
    createOfferSalesProposalData1.enqRecordId = enquiry.Id;
    createOfferSalesProposalData1.enquiry = enquiryId;
    createOfferSalesProposalData1.selectedIds = unitDetails;
    createOfferSalesProposalData1.selectedUnitsParkingUnitsMap = parkingUnitDetails;
    Account testAccount = [SELECT Id FROM Account LIMIT 1];
    String accountId = testAccount.Id;
        CreateOfferSalesProposalData createOfferSalesProposalData2 = CreateSalesProposal.getFormData();
    // createOfferSalesProposalData2.enqRecordId = enquiry.Id;
    createOfferSalesProposalData2.opportunity = oppId;
    createOfferSalesProposalData2.selectedIds = unitDetails;
    createOfferSalesProposalData2.selectedUnitsParkingUnitsMap = parkingUnitDetails;
    Test.startTest();
    List<String> offerIds = CreateOffer.createOfferWithSelectedUnits(createOfferSalesProposalData1);
        List<String> offerIdss = CreateOffer.createOfferWithSelectedUnits(createOfferSalesProposalData2);
    Test.stopTest();
        Offer__c offer = [
      SELECT Id
      FROM Offer__c
      WHERE Account__c = :accountId
    ];
    System.assertEquals(offerIds[0], offer.Id, 'Returns only one offer id');
  }
}