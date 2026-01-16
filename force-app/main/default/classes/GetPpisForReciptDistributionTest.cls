/**
 * @module            : Real_Estate_Module
 * @description       : test class for GetPpisForReciptDistribution
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : Receipt Distribution
 * @last modified on  : 10-08-2024
 * @last modified by  : SREERAM.R
 **/
@isTest
public class GetPpisForReciptDistributionTest {
  @testSetup
  static void setup() {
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
    //unit

    Units__c unit = new Units__c(
      Name = 'Unit 1',
      Status__c = 'Sold',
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
    //account

    Account testAccount = new Account(Name = 'Test Account');
    insert testAccount;

    //contact

    Contact testContact = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount.Id
    );
    insert testContact;
    //unit sale

    Unit_Sale__c unitSale = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit.Id, // Ensure this field is populated with a valid Units__c ID
      Primary_Contact__c = testContact.Id, // Replace with a valid contact ID
      Corporate_customer__c = testAccount.Id // Replace with a valid corporate customer ID
    );
    insert unitSale;
    // Create test data for Receipt__c

    Receipt__c receipt = new Receipt__c(
      Unit_Sale__c = unitSale.Id,
      Contact__c = testContact.Id,
      Distribute_for_contact__c = 'yes',
      Amount__c = 1000,
      Distributed_Amount__c = 500,
      Cheque_Distributed_Amount__c = 300,
      Account__c = testAccount.Id,
      Mode__c = 'Cash'
    );
    insert receipt;

    // insert ppiList;
    List<Payment_Plan_Item__c> ppiList = new List<Payment_Plan_Item__c>();
    for (Integer i = 0; i < 5; i++) {
      ppiList.add(
        new Payment_Plan_Item__c(
          Unit_Sale__c = unitSale.Id,
          Payment_Completed__c = 'No',
          Amount__c = 1000.00,
          Payment_Plan_Item_Name__c = 'Test PPI ' + i,
          Properties__c = properties.Id,
          Units__c = unit.Id,
          Actual_Due_Date__c = Date.today() - i,
          Project__c = project.Id,
          Customer_Account__c = testAccount.Id,
          Contact__c = testContact.Id,
          Late_Payment_Generation_Flag__c = false,
          Status__c = 'Invoiced'
        )
      );
    }
    insert ppiList;
  }

  @isTest
  static void testMethodNameWithDistributeForContactYes() {
    // Get the Receipt__c record created in test setup
    Receipt__c receipt = [SELECT Id FROM Receipt__c LIMIT 1];

    // Call the method with the valid recordId
    Test.startTest();
    List<Payment_Plan_Item__c> ppis = GetPpisForReciptDistribution.methodName(
      receipt.Id
    );
    Test.stopTest();

    // Assert that the returned list is not empty and contains expected records
    System.assert(!ppis.isEmpty(), 'Expected non-empty list of PPIs');
    System.assertEquals(5, ppis.size(), 'Expected 5 PPIs');
  }

  @isTest
  static void testMethodNameWithDistributeForContactNo() {
    // Update the Receipt__c record to set Distribute_for_contact__c to 'no'
    Receipt__c receipt = [
      SELECT Id, Distribute_for_contact__c
      FROM Receipt__c
      LIMIT 1
    ];
    receipt.Distribute_for_contact__c = 'no';
    update receipt;

    // Call the method with the valid recordId
    Test.startTest();
    List<Payment_Plan_Item__c> ppis = GetPpisForReciptDistribution.methodName(
      receipt.Id
    );
    Test.stopTest();

    // Assert that the returned list is not empty and contains expected records
    System.assert(!ppis.isEmpty(), 'Expected non-empty list of PPIs');
    System.assertEquals(5, ppis.size(), 'Expected 5 PPIs');
  }

  @isTest
  static void testGetReciptAmount() {
    // Get the Receipt__c record created in test setup
    Receipt__c receipt = [SELECT Id,Amount__c,Distributed_Amount__c,Cheque_Distributed_Amount__c FROM Receipt__c LIMIT 1];

    // Call the getReciptAmount method with the valid recordId
    Test.startTest();
    Receipt__c result = GetPpisForReciptDistribution.getReciptAmount(
      receipt.Id
    );
    Test.stopTest();

    // Assert that the returned receipt is not null and contains expected values
    System.assert(result != null, 'Expected non-null receipt');
    System.assertEquals(
      receipt.Amount__c,
      result.Amount__c,
      'Expected Amount__c to match'
    );
    System.assertEquals(
      receipt.Distributed_Amount__c,
      result.Distributed_Amount__c,
      'Expected Distributed_Amount__c to match'
    );
    System.assertEquals(
      receipt.Cheque_Distributed_Amount__c,
      result.Cheque_Distributed_Amount__c,
      'Expected Cheque_Distributed_Amount__c to match'
    );
  }

  @isTest
  static void testMethodNameWithInvalidRecordId() {
    // Call the method with an invalid recordId
    Test.startTest();
    List<Payment_Plan_Item__c> ppis = GetPpisForReciptDistribution.methodName(
      'InvalidId'
    );
    Test.stopTest();

    // Assert that the returned list is empty
    System.assert(ppis.isEmpty(), 'Expected empty list of PPIs');
  }

  @isTest
  static void testMethodNameWithNullRecordId() {
    // Call the method with a null recordId
    Test.startTest();
    List<Payment_Plan_Item__c> ppis = GetPpisForReciptDistribution.methodName(
      null
    );
    Test.stopTest();

    // Assert that the returned list is empty
    System.assert(ppis.isEmpty(), 'Expected empty list of PPIs');
  }
}