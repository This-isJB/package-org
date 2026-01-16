/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-08-2024
 * @last modified by  : SREERAM.R
**/
@IsTest
public with sharing class OfferPSTTest {
@IsTest
static void testMethodName() {
          Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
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
    //Create unit sale


    Unit_Sale__c unitSale = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id,
      Status__c = 'Sold'
    );
    insert unitSale;
    //Create milestone   

      Milestone__c milestone = new Milestone__c(
      Name = 'Milestone test',
      Tentative_Due_Date_of_Completion__c = Date.today()
    );
    insert milestone;
            // Tax code
        Tax_Code__c taxCode = new Tax_Code__c(Name = 'Test Tax Code',Tax_Percentage__c = 2.00);
        insert taxCode;
            // Broker Account
         Account brokerAccount = new Account (
             Name = 'Test Broker Account',
             RecordTypeId = '012QH000000koBVYAY',
             Type = 'Broker',
             Broker_Tax_Code__c = taxCode.Id,
            Status__c = 'Approved'
        );
        insert brokerAccount;

        // Broker Contaact
        Contact brokerContact = new Contact (
            LastName = 'Test Broker Contact',
            RecordTypeId = '012QH000000koBXYAY',
            Type__c = 'Broker',
            Email = 'testbroker@abcd.com',
            Status__c = 'Approved'      
        );
        insert brokerContact;
            // Insert Account records
        Broker_Accounts__c brokerAccount1 = new Broker_Accounts__c(Unit_Sale__c = unitSale.Id,Account__c = brokerAccount.Id);
        Broker_Accounts__c brokerAccount2 = new Broker_Accounts__c(Unit_Sale__c = unitSale.Id,Account__c = brokerAccount.Id);
        Broker_Accounts__c brokerAccount3 = new Broker_Accounts__c(Unit_Sale__c = unitSale.Id,Account__c = brokerAccount.Id);
        insert new List<Broker_Accounts__c> {brokerAccount1, brokerAccount2, brokerAccount3};
        //Insert Contact records
        Broker_Contact__c brokerContact1 = new Broker_Contact__c(Unit_Sale__c = unitSale.Id,Contact__c = brokerContact.Id);
        Broker_Contact__c brokerContact2 = new Broker_Contact__c(Unit_Sale__c = unitSale.Id,Contact__c = brokerContact.Id);
        Broker_Contact__c brokerContact3 = new Broker_Contact__c(Unit_Sale__c = unitSale.Id,Contact__c = brokerContact.Id);
        insert new List<Broker_Contact__c> {brokerContact1, brokerContact2, brokerContact3};
                //Insert joint owner
            Joint_Owner__c jointOwner = new Joint_Owner__c(Unit_Sale__c = unitSale.Id);
insert jointOwner;
    Post_Sale_Transactions__c pst = new Post_Sale_Transactions__c(
      Unit_Sale__c = unitSale.Id,
      Type__c = 'Upgrade'
    );
    insert pst;
    //Insert offer
    
Offer__c offer = new Offer__c(Post_Sale_Transaction__c = pst.Id);
insert offer;
}
}