/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-06-2024
 * @last modified by  : SREERAM.R
**/
@isTest
public class offerCancellationScheduleTest {

    @testSetup
    static void setupTestData() {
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
    Units__c testUnit = new Units__c(
      Name = 'Test Unit',
      Status__c = 'Under Offer',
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
    insert testUnit;
              Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Condition__c='Sale_through__c = Direct;Stages__c = New',Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
//     // Insert offer
    
// Offer__c offer = new Offer__c(Sale_through__c=  'Direct',Stages__c='New',Customer_Type__c = 'Corporate');
//     insert offer;
        // Create an offer linked to the unit
        Offer__c testOffer = new Offer__c(
            Unit__c = testUnit.Id,
            Valid_to__c = Date.today(),  // Valid to today
            Convert_to_Unit_Sale__c = 'No',
            Status__c = 'New',
            Sale_through__c=  'Direct',Stages__c='New',Customer_Type__c = 'Corporate'
        );
        insert testOffer;
    }

    @isTest
    static void testOfferCancellationSchedule() {
        // Retrieve the test data
        Offer__c testOffer = [SELECT Id, Status__c, Unit__c FROM Offer__c LIMIT 1];
        Units__c testUnit = [SELECT Id, Status__c FROM Units__c LIMIT 1];

        // Verify initial status
        System.assertEquals('New', testOffer.Status__c, 'Offer should initially be active.');
        System.assertEquals('Reserved', testUnit.Status__c, 'Unit should initially be offered.');

        // Execute the scheduler
        Test.startTest();
        offerCancellationSchedule scheduler = new offerCancellationSchedule();
        String jobId = System.schedule('TestOfferCancellationJob', '0 0 0 * * ?', scheduler);
        Test.stopTest();

        // Verify offer status has been updated to 'Inactive'
        testOffer = [SELECT Id, Status__c FROM Offer__c WHERE Id = :testOffer.Id];
        System.assertEquals('Inactive', testOffer.Status__c, 'Offer should be deactivated.');

        // Verify unit status has been updated to 'Available'
        testUnit = [SELECT Id, Status__c FROM Units__c WHERE Id = :testUnit.Id];
        System.assertEquals('Available', testUnit.Status__c, 'Unit should be available.');
    }
}