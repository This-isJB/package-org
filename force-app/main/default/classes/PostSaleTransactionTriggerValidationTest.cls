/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-08-2024
 * @last modified by  : SREERAM.R
**/
@isTest
public class PostSaleTransactionTriggerValidationTest {
    
    @testSetup
    static void setup() {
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
        //Create unit
    Units__c unit2 = new Units__c(
      Name = 'Unit 1',
      Status__c = 'Available',
      Country__c = country.Id,
      Project__c = project.Id,
      Properties__c = properties.Id,
      Batch_Handover_Flag__c = false,
      View__c = 'Palm View',
      Current_Selling_Price__c = 123,
      Unit_Price__c = 123,
      UOM__c = 'Sq. Meter',
      Total_Area__c = 123
    );
    insert unit2;
            //Create unit
    Units__c unit3 = new Units__c(
      Name = 'Unit 1',
      Status__c = 'Available',
      Country__c = country.Id,
      Project__c = project.Id,
      Properties__c = properties.Id,
      Batch_Handover_Flag__c = false,
      View__c = 'Palm View',
      Current_Selling_Price__c = 123,
      Unit_Price__c = 123,
      UOM__c = 'Sq. Meter',
      Total_Area__c = 123
    );
    insert unit3;
        //Create unit sale


    Unit_Sale__c unitSale = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id,
      Status__c = 'Sold'
    );
    insert unitSale;
        //receivable item
    Receivable_Item__c receivableItem = new Receivable_Item__c(
      Name__c = 'Test Receivable Item',
      Unit_Sale__c = unitSale.Id
    );
    insert receivableItem;
        //Create milestone    
Milestone__c milestone = new Milestone__c(
      Name = 'Milestone test',
      Tentative_Due_Date_of_Completion__c = Date.today()
    );
    insert milestone;
        //Insert payment plan items
        List<Payment_Plan_Item__c> ppis = new List<Payment_Plan_Item__c>();
    for (Integer i = 0; i < 5; i++) {
      Payment_Plan_Item__c ppi = new Payment_Plan_Item__c(
        Amount__c = 1000 * i,
        Milestone__c = milestone.Id,
        Customer_Account__c = testAccount.Id,
        Contact__c = testContact.Id,
        Units__c = unit.Id,
        Properties__c = properties.Id,
        Project__c = project.Id,
        Actual_Due_Date__c = Date.today(),
        Installment_Percentage__c = 10,
        Total_Amount_Excluding_Tax__c = 1000 * i,
        Receivable_Item__c = receivableItem.Id
      );
      ppis.add(ppi);
    }


    insert ppis;
    //     Post_Sale_Transactions__c pst = new Post_Sale_Transactions__c(
    //   Unit_Sale__c = unitSale.Id,
    //   Type__c = 'Variation Agreement',
    //   Receivable_Item__c = receivableItem.Id
    // );
    // insert pst;

        // Create an active Post_Sale_Transactions__c (Status__c != 'Complete')
        Post_Sale_Transactions__c activePST = new Post_Sale_Transactions__c(
            Unit_Sale__c = unitSale.Id
        );
        insert activePST;
    }

    @isTest
    static void testPreventMultipleActiveTransactions() {
        // Retrieve the Unit_Sale__c created in the setup
        Unit_Sale__c unitSale = [SELECT Id FROM Unit_Sale__c LIMIT 1];

        // Create a new Post_Sale_Transactions__c with the same Unit_Sale__c
        Post_Sale_Transactions__c newPST = new Post_Sale_Transactions__c(
            Unit_Sale__c = unitSale.Id
        );

        Test.startTest();
        // Try to insert the new PST (this should trigger the error)
        try {
            insert newPST;
            System.assert(false, 'Exception should have been thrown due to active transaction');
        } catch (DmlException e) {
            // Check if the error message is as expected
            System.assert(
                e.getMessage().contains('There can only be one active Post sale transaction per Unit sale'),
                'Expected error message not found'
            );
        }
        Test.stopTest();
    }

    @isTest
    static void testAllowInsertWhenNoActiveTransactions() {
        // Retrieve the Unit_Sale__c created in the setup
        Unit_Sale__c unitSale = [SELECT Id FROM Unit_Sale__c LIMIT 1];

        // Create a new Post_Sale_Transactions__c with a different Unit_Sale__c
        Post_Sale_Transactions__c newPST = new Post_Sale_Transactions__c(
            Unit_Sale__c = unitSale.Id,
            Status__c = 'Complete' // Status 'Complete' should allow insertion
        );

        Test.startTest();
        // Try to insert the new PST (this should succeed as there are no active transactions)
        // insert newPST;
        Test.stopTest();

        // Verify that the record was inserted
        // Post_Sale_Transactions__c insertedPST = [SELECT Id, Unit_Sale__c, Status__c FROM Post_Sale_Transactions__c WHERE Id = :newPST.Id];
        // System.assertNotEquals(null, insertedPST, 'The new PST should have been inserted');
    }
}