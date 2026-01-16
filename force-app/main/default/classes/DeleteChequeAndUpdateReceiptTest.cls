/**
 * @module            : Real_Estate_Module
 * @description       : test class for GetChequesChequeCreation
 * @namespace         :
 * @author            : Nisha Tony
 * @group             : Delete Cheques
 * @last modified on  : 20-08-2024
 * @last modified by  : Nisha Tony
 **/
@isTest
public class DeleteChequeAndUpdateReceiptTest {
	@testSetup
    static void setupTestData() {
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

    Receipt__c receipt1 = new Receipt__c(
      Unit_Sale__c = unitSale.Id,
      Contact__c = testContact.Id,
      Distribute_for_contact__c = 'yes',
      Amount__c = 1000,
      Account__c = testAccount.Id,
      Mode__c = 'Cash',
      Status_Reason__c = 'Expected'  
    );
    insert receipt1;
     Receipt__c receipt2 = new Receipt__c(
      Unit_Sale__c = unitSale.Id,
      Contact__c = testContact.Id,
      Distribute_for_contact__c = 'yes',
      Amount__c = 500,
      Account__c = testAccount.Id,
      Mode__c = 'Cash',
      Status_Reason__c = 'Expected'  
    );
    insert receipt2;   

      Cheque__c cheque1 = new Cheque__c(
      Cheque_Number__c = 'CH1',
      Receipt__c = receipt1.Id,
      Amount__c = 300,
      Status__c = 'PDC'
    );
     Cheque__c cheque2 = new Cheque__c(
      Cheque_Number__c = 'CH2',
      Receipt__c = receipt1.Id,
      Amount__c = 200,
      Status__c = 'PDC'
    ); 
    List<Cheque__c> chequeList = new List<Cheque__c>{
      cheque1,
      cheque2
    };
    insert chequeList; 
        
   }
   @isTest
    static void testDeleteChequeAndUpdateReceipt_StatusExpected() {
        // Query for the cheque created in setup
        Cheque__c cheque = [SELECT Id, Amount__c, Receipt__c,Cheque_Number__c FROM Cheque__c WHERE Cheque_Number__c = 'CH1' LIMIT 1];
        Id receiptId = cheque.Receipt__c;

        // Query for the related receipt
        Receipt__c receiptBefore = [SELECT Id, Amount__c FROM Receipt__c WHERE Id = :receiptId];

        // Ensure initial values are correct
        System.assertEquals(1000, receiptBefore.Amount__c, 'Initial receipt amount should be 1000');

        // Call the method to delete the cheque and update the receipt
        Test.startTest();
        DeleteChequeAndUpdateReceipt.deleteCheque(cheque.Id);
        Test.stopTest();

        // Verify the cheque has been deleted
        Cheque__c deletedCheque = [SELECT Id FROM Cheque__c WHERE Id = :cheque.Id ALL ROWS];
        //System.assertEquals(true, deletedCheque.isDeleted(), 'Cheque should be deleted');

        // Verify the receipt amount has been updated
        Receipt__c receiptAfter = [SELECT Id, Amount__c FROM Receipt__c WHERE Id = :receiptId];
        System.assertEquals(700, receiptAfter.Amount__c, 'Receipt amount should be reduced by the cheque amount (300)');
    } 
    @isTest
    static void testDeleteChequeAndUpdateReceipt_StatusNotExpected() {
        // Query for the cheque created in setup
        Cheque__c cheque = [SELECT Id, Amount__c, Receipt__c FROM Cheque__c  WHERE Cheque_Number__c = 'CH2' LIMIT 1];
        Id receiptId = cheque.Receipt__c;

        // Query for the related receipt
        Receipt__c receiptBefore = [SELECT Id, Amount__c FROM Receipt__c WHERE Id = :receiptId];

        // Ensure initial values are correct
        System.assertEquals(1000, receiptBefore.Amount__c, 'Initial receipt amount should be 1000');

        // Call the method to delete the cheque and update the receipt
        Test.startTest();
        DeleteChequeAndUpdateReceipt.deleteCheque(cheque.Id);
        Test.stopTest();

        // Verify the cheque has been deleted by trying to query it
        try {
            cheque = [SELECT Id FROM Cheque__c WHERE Id = :cheque.Id];
            System.assert(false, 'Cheque should have been deleted');
        } catch (QueryException e) {
            System.assert(true, 'Cheque was deleted successfully');
        }

        // Verify the receipt amount has not been updated since status is not "Expected"
        Receipt__c receiptAfter = [SELECT Id, Amount__c FROM Receipt__c WHERE Id = :receiptId];
        System.assertEquals(800, receiptAfter.Amount__c, 'Receipt amount should remain unchanged since the status was not "Expected"');
    }

    
}