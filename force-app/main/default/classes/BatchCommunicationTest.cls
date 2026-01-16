/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : Nisha Tony
 * @group             :
 * @last modified on  : 10-08-2024
 * @last modified by  : Nisha Tony
 **/
@isTest
public with sharing class BatchCommunicationTest {
    @testSetup
  static void setupTestData() {
    // Create Accounts
    Account testAccount = new Account(Name = 'Test Account');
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

    //property

    Properties__c properties = new Properties__c(
      Name = 'Test Property',
      Project__c = project.Id,
      Stage__c = 'Completed',
      UOM__c = 'Sq. Meter',
      Total_Area__c = 100
    );
    insert properties;
     //country

     Country__c country = new Country__c(Name = 'Test Country');

    //unit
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

    //unit sale

    Unit_Sale__c unitSale = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id,
      Status__c = 'Sold'
    );
    insert unitSale;

    Milestone__c milestone = new Milestone__c(
      Name = 'Milestone test',
      Tentative_Due_Date_of_Completion__c = Date.today()
    );
    insert milestone;

    //receivable item
    Receivable_Item__c receivableItem = new Receivable_Item__c(
      Name__c = 'Test Receivable Item',
      Unit_Sale__c = unitSale.Id
    );
    insert receivableItem;

    Payment_Plan_Item__c ppi = new Payment_Plan_Item__c(
      Unit_Sale__c = unitSale.Id,
      Receivable_Item__c = receivableItem.Id,
      Amount__c = 1000,
      Received_Amount__c = 250
    );
    insert ppi;

    // Create Batch Communication
    Batch_Communication__c batchComm = new Batch_Communication__c(Project__c =project.Id );
    insert batchComm;
  }

  @isTest
  static void testGetProjects() {
    Test.startTest();
    List<Project__c> projects = BatchCommunication.getprojects();
    Test.stopTest();
    System.assertNotEquals(null, projects);
    System.assertEquals(1, projects.size());
  }

  @isTest
  static void testGetUnits() {
    Test.startTest();
    List<Units__c> units = BatchCommunication.getunits();
    Test.stopTest();
    System.assertNotEquals(null, units);
    System.assertEquals(1, units.size());
  }

  @isTest
  static void testGetContacts() {
    Test.startTest();
    List<Contact> contacts = BatchCommunication.getcontacts();
    Test.stopTest();
    System.assertNotEquals(null, contacts);
    System.assertEquals(1, contacts.size());
  }

  @isTest
  static void testGetAccounts() {
    Test.startTest();
    List<Account> accounts = BatchCommunication.getaccounts();
    Test.stopTest();
    System.assertNotEquals(null, accounts);
    System.assertEquals(1, accounts.size());
  }

  @isTest
  static void testGetMilestones() {
    Test.startTest();
    List<Milestone__c> milestones = BatchCommunication.getmilestones();
    Test.stopTest();
    System.assertNotEquals(null, milestones);
    System.assertEquals(1, milestones.size());
  }

  @isTest
  static void testUpdatePaymentPlanRecords() {
    Batch_Communication__c batchComm = [SELECT Id FROM Batch_Communication__c LIMIT 1];
    List<Id> paymentPlanIds = new List<Id>{
      [SELECT Id FROM Payment_Plan_Item__c LIMIT 1].Id
    };
    Test.startTest();
    BatchCommunication.updatePaymentPlanRecords(batchComm.Id, paymentPlanIds);
    Test.stopTest();
    Payment_Plan_Item__c updatedPpi = [SELECT Batch_Communication__c FROM Payment_Plan_Item__c WHERE Id = :paymentPlanIds[0]];
    System.assertEquals(batchComm.Id, updatedPpi.Batch_Communication__c);
  }

  @isTest
  static void testUpdateUnitSaleRecords() {
    Batch_Communication__c batchComm = [SELECT Id FROM Batch_Communication__c LIMIT 1];
    List<Id> unitSaleIds = new List<Id>{
      [SELECT Id FROM Unit_Sale__c LIMIT 1].Id
    };
    Test.startTest();
    BatchCommunication.updateUnitSaleRecords(batchComm.Id, unitSaleIds);
    Test.stopTest();
    Unit_Sale__c updatedUnitSale = [SELECT Batch_Communication__c FROM Unit_Sale__c WHERE Id = :unitSaleIds[0]];
    System.assertEquals(batchComm.Id, updatedUnitSale.Batch_Communication__c);
  }

  @isTest
  static void testUpdateAddedItemsCheckbox() {
    Batch_Communication__c batchComm = [SELECT Id FROM Batch_Communication__c LIMIT 1];
    Test.startTest();
    BatchCommunication.updateAddedItemsCheckbox(batchComm.Id);
    Test.stopTest();
    Batch_Communication__c updatedBatchComm = [SELECT Added_Items__c FROM Batch_Communication__c WHERE Id = :batchComm.Id];
    System.assertEquals(true, updatedBatchComm.Added_Items__c);
  }
    
}