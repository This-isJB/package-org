/**
 * @module            : Real_Estate_Module
 * @description       : test class for GetPpiForBatchInvoiceGeneration
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 06-04-2024
 * @last modified by  : SREERAM.R
 **/
@isTest
public class GetPpiForBatchInvoiceGenerationTest {
  @testSetup
  static void setup() {
    //Account

    Account testAccount = new Account(Name = 'Test Account');
    insert testAccount;
    //Contact

    Contact testContact = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount.Id
    );
    insert testContact;
    //Project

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
    //Property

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

    //Milestone
    Milestone__c milestone = new Milestone__c(Name='Test Property',Properties__c = properties.Id);
    insert milestone;

    // Create unit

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
    // Create test Batch_Invoices__c record

    Batch_Invoices__c batchInvoice = new Batch_Invoices__c(
      Account__c = testAccount.Id,
      Contact__c = testContact.Id,
      Due_Date__c = Date.today() + 6,
      Milestone__c = milestone.Id,
      Project__c = project.Id,
      Properties__c = properties.Id
    );
    insert batchInvoice;
    // Create test data for Payment_Plan_Item__c

    List<Payment_Plan_Item__c> ppiList = new List<Payment_Plan_Item__c>();
    for (Integer i = 0; i < 5; i++) {
      ppiList.add(
        new Payment_Plan_Item__c(
          Payment_Plan_Item_Name__c = 'Test PPI ' + i,
          Properties__c = properties.Id,
          Units__c = unit.Id,
          Milestone__c = milestone.Id,
          Actual_Due_Date__c = Date.today().addDays(i),
          Project__c = project.Id,
          Status__c = 'Not Invoiced',
          Batch_Invoice_Flag__c = false,
          Customer_Account__c = testAccount.Id,
          Contact__c = testContact.Id
        )
      );
    }
    insert ppiList;
  }

  @isTest
  static void testWirePPISWithValidRecordId() {
    // Get the Batch_Invoices__c record created in test setup
    Batch_Invoices__c batchInvoice = [SELECT Id FROM Batch_Invoices__c LIMIT 1];

    // Call the method with the valid recordId
    Test.startTest();
    List<Payment_Plan_Item__c> ppis = GetPpiForBatchInvoiceGeneration.wirePPIS(
      batchInvoice.Id
    );
    Test.stopTest();

    // Assert that the returned list is not empty and contains expected records
    System.assert(!ppis.isEmpty(), 'Expected non-empty list of PPIs');
    System.assertEquals(5, ppis.size(), 'Expected 5 PPIs');
  }
}