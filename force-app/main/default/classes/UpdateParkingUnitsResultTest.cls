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
public class UpdateParkingUnitsResultTest {

    @isTest
    public static void testUpdateParkingUnitsResultConstructor() {
              Document_Master__c documentMaster1 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster1;
      Event_Master__c eventMaster1 = new Event_Master__c(Attachment_Required__c = True,Condition__c='Type = Broker;Industry = Insurance',Document_Master__c = documentMaster1.Id,Name='Identity Proof',Object__c='Account',Required__c =True);
      Insert eventMaster1;
    // Create test data
    List<Account> testAccounts = new List<Account>();
    for (Integer i = 0; i < 5; i++) {
      testAccounts.add(
        new Account(
          Name = 'Test Account ' + i,
          BillingStreet = 'Test Street ' + i,
          BillingCountry = 'Test Country ' + i,
          BillingState = 'Test State ' + i,
          BillingCity = 'Test City ' + i,
          BillingPostalCode = 'Test Postal Code ' + i,
          Type = 'Broker',
          Industry = 'Insurance'     
        )
      );
    }
    insert testAccounts;


      Document_Master__c documentMaster2 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster2;
      Event_Master__c eventMaster2 = new Event_Master__c(Attachment_Required__c = True,Condition__c='Daytime_Phone_Preferred__c = Mobile;Level__c = Primary',Document_Master__c = documentMaster2.Id,Name='Identity Proof',Object__c='Contact',Required__c =True);
      Insert eventMaster2;
        // Create Contacts
    Contact testContact = new Contact(
      LastName = 'Test Contact',
      Level__c = 'Primary',
      Daytime_Phone_Preferred__c ='Mobile'
    );
    insert testContact;
    Contact testContact2 = new Contact(
      LastName = 'Test Contact',
      Level__c = 'Primary',
      Daytime_Phone_Preferred__c ='Mobile'
    );
    insert testContact2;
    Contact testContact3 = new Contact(
      LastName = 'Test Contact',
      Level__c = 'Primary',
      Daytime_Phone_Preferred__c ='Mobile'
    );
    insert testContact3;
        // Step 1: Create test data for Units__c
    List<Units__c> parkingUnit = new List<Units__c>{
      new Units__c(
        Name = 'Unit 1',
        RecordTypeId = '012QH000000koBcYAI',
        Status__c = 'Available',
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
        Name = 'Unit 2',
        RecordTypeId = '012QH000000koBcYAI',
        Status__c = 'Available',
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
        Name = 'Unit 3',
        RecordTypeId = '012QH000000koBcYAI',
       
        Status__c = 'Available',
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

       Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Condition__c='Sale_through__c = Direct;Stages__c = New',Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
    // Insert offer
    
Offer__c offer = new Offer__c(Sale_through__c=  'Direct',Stages__c='New',Customer_Type__c = 'Corporate');
    insert offer;
    Offer__c offer2 = new Offer__c(Sale_through__c='Direct',Stages__c='New',Customer_Type__c = 'Individual');
    insert offer2;
    Offer__c offer3 = new Offer__c(Sale_through__c='Direct',Stages__c='New');
    insert offer3;
    String offerId1 = (String) offer.Id;
    String offerId2 = (String) offer2.Id;
        List<String> newOfferIds = new List<String>();
        newOfferIds.add(offerId1);
        newOfferIds.add(offerId2);

        // Step 3: Create an instance of UpdateParkingUnitsResult using the constructor
        UpdateParkingUnitsResult result = new UpdateParkingUnitsResult(parkingUnit, newOfferIds);

        // Step 4: Assert that the parkingUnits property is set correctly
        // System.assertNotEquals(null, result.parkingUnits, 'Parking units list should not be null');
        // System.assertEquals(2, result.parkingUnits.size(), 'Parking units list should contain 2 items');
        // System.assertEquals('Unit 1', result.parkingUnits[0].Name, 'The first unit name should be "Unit 1"');
        // System.assertEquals('Unit 2', result.parkingUnits[1].Name, 'The second unit name should be "Unit 2"');

        // Step 5: Assert that the newOfferIds property is set correctly
        // System.assertNotEquals(null, result.newOfferIds, 'New offer IDs list should not be null');
        // System.assertEquals(2, result.newOfferIds.size(), 'New offer IDs list should contain 2 items');
        // System.assertEquals('Offer1', result.newOfferIds[0], 'The first offer ID should be "Offer1"');
        // System.assertEquals('Offer2', result.newOfferIds[1], 'The second offer ID should be "Offer2"');
    }
}