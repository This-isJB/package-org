/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-07-2024
 * @last modified by  : SREERAM.R
**/
@IsTest
public with sharing class OfferPaymentPlanItemTest {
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
    );
    insert unit;
    //Insert payment item master
    Payment_Item_Master__c paymentItemMaster = new Payment_Item_Master__c();
//Insert offer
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
// Offer__c offer = new Offer__c();
//     insert offer;
    //Insert offer item
    Offer_Item__c offerItem = new Offer_Item__c(
      Offer__c = offer.Id,
      Amount__c = 10000,
      Amount_Excluding_Tax__c = 10000);
    //Insert offer payment plan item
    insert offerItem;
Offer_Payment_Plan_Item__c offerPPI1 = new Offer_Payment_Plan_Item__c(
      Offer__c = offer.Id,
      Name__c = 'Item 1',
      validation__c = false,
      Offer_Item__c = offerItem.Id,
      Amount__c = 5000
    );
    Offer_Payment_Plan_Item__c offerPPI2 = new Offer_Payment_Plan_Item__c(
      Offer__c = offer.Id,
      Name__c = 'Item 2',
      validation__c = false,
      Offer_Item__c = offerItem.Id,
      Amount__c = 4000
    );
    insert new List<Offer_Payment_Plan_Item__c>{ offerPPI1, offerPPI2 };
    Offer_Payment_Plan_Item__c offerPPI4 = new Offer_Payment_Plan_Item__c(
      Offer__c = offer.Id,
      Name__c = 'Item 2',
      validation__c = false,
      Offer_Item__c = offerItem.Id,
      Amount__c = 100
    );
    insert offerPPI4;
    delete offerPPI4;
}
   @isTest
    static void testAddErrorCondition() {
      Offer__c offer = [SELECT Id FROM Offer__c LIMIT 1];
    Offer_Item__c offerItem = [SELECT Id,Offer__c,Amount__c,Amount_Excluding_Tax__c FROM Offer_Item__c LIMIT 1];
    Offer_Payment_Plan_Item__c offerPPI3 = new Offer_Payment_Plan_Item__c(
      Offer__c = offer.Id,
      Name__c = 'Item 2',
      validation__c = false,
      Offer_Item__c = offerItem.Id,
      Amount__c = 4000
    );
    
            try {
            insert offerPPI3;
            System.assert(false, 'Expected an error due to total percentage exceeding 100%, but no error was thrown.');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('Custom Error Message: Amount is not valid.'),
                          'Unexpected error message: ' + e.getMessage());
        }
            
    }
}