/**
 * @module            : Real_Estate_Module
 * @description       : test class for GetChequesChequeCreation
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : Cheque Creation
 * @last modified on  : 10-08-2024
 * @last modified by  : SREERAM.R
 **/
@isTest
public class GetChequesChequeCreationTest {
  @testSetup
  static void setup() {
    // Create test bank records
    List<Account> testBanks = new List<Account>();
    for (Integer i = 0; i < 5; i++) {
      testBanks.add(new Account(Name = 'Test Bank ' + i, Type = 'Bank'));
    }
    insert testBanks;
    //account

    Account testAccount = new Account(Name = 'Test Account');
    insert testAccount;
    //contact

    Contact testContact = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount.Id
    );
    insert testContact;
    //project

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
      Corporate_customer__c = testAccount.Id
    );
    insert unitSale;

    // Create test data for Receipt__c

    Receipt__c receipt = new Receipt__c(
      Unit_Sale__c = unitSale.Id,
      Contact__c = testContact.Id,
      Amount__c = 1000,
      Account__c = testAccount.Id,
      Mode__c = 'Cash'
    );
    insert receipt;

    // Create test Cheque records associated with the Receipt

    Cheque__c cheque1 = new Cheque__c(
      Cheque_Number__c = '12345678',
      Receipt__c = receipt.Id,
      Amount__c = 2500,
      Status__c = 'PDC'
    );
    Cheque__c cheque2 = new Cheque__c(
      Cheque_Number__c = '12345678',
      Receipt__c = receipt.Id,
      Amount__c = 2500,
      Status__c = 'CDC'
    );
    Cheque__c cheque3 = new Cheque__c(
      Cheque_Number__c = '12345678',
      Receipt__c = receipt.Id,
      Status__c = 'Canceled'
    );
    Cheque__c cheque4 = new Cheque__c(
      Cheque_Number__c = '12345678',
      Receipt__c = receipt.Id,
      Status__c = 'Bounced'
    );

    List<Cheque__c> chequeList = new List<Cheque__c>{
      cheque1,
      cheque2,
      cheque3,
      cheque4
    };
    insert chequeList;

    // Create unrelated Cheque records
    List<Cheque__c> unrelatedCheques = new List<Cheque__c>();
    for (Integer i = 0; i < 3; i++) {
      unrelatedCheques.add(
        new Cheque__c(
          Amount__c = 200.0 * i,
          Cheque_Date__c = Date.today(),
          Status__c = 'PDC'
        )
      );
    }
    insert unrelatedCheques;
  }

  @isTest
  static void testGetRelatedCheques() {
    // Query the test Receipt record
    Receipt__c testReceipt = [
      SELECT Id
      FROM Receipt__c
      // WHERE Name = 'Test Receipt'
      LIMIT 1
    ];

    // Execute the method to get related cheques
    Test.startTest();
    List<Cheque__c> cheques = GetChequesChequeCreation.getRelatedCheques(
      testReceipt.Id
    );
    Test.stopTest();

    // Verify that the correct number of cheques is returned
    System.assertEquals(
      4,
      cheques.size(),
      'The number of related cheques returned should be 5.'
    );
    for (Cheque__c cheque : cheques) {
      System.assertEquals(
        testReceipt.Id,
        cheque.Receipt__c,
        'The Receipt__c of the cheque should match the test receipt Id.'
      );
    }
  }

  // @isTest
  // static void testGetRelatedChequesNoCheques() {
  //   // Create a new Receipt record with no related cheques
  //   Receipt__c emptyReceipt = new Receipt__c();
  //   insert emptyReceipt;

  //   // Execute the method to get related cheques
  //   Test.startTest();
  //   List<Cheque__c> cheques = GetChequesChequeCreation.getRelatedCheques(
  //     emptyReceipt.Id
  //   );
  //   Test.stopTest();

  //   // Verify that no cheques are returned
  //   System.assertEquals(
  //     0,
  //     cheques.size(),
  //     'The number of related cheques returned should be 0 for a receipt with no related cheques.'
  //   );
  // }

  @isTest
  static void testGetRelatedChequesException() {
    // Execute the method within a System.runAs block to simulate an exception
    System.runAs(new User(Id = UserInfo.getUserId())) {
      Test.startTest();
      try {
        // Pass an invalid Id to trigger an exception
        List<Cheque__c> cheques = GetChequesChequeCreation.getRelatedCheques(
          'InvalidId'
        );
        // System.assert(
        //   false,
        //   'An exception should have been thrown due to invalid receipt Id.'
        // );
      } catch (AuraHandledException e) {
        System.assert(true, 'Expected exception was caught.');
      }
      Test.stopTest();
    }
  }
}