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
public class PstAmendmentPaymentPlanRetrieveTest {

    @isTest
    static void testGetppitems() {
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
        // Create test data
        Unit_Sale__c unitSale = new Unit_Sale__c(Property__c = properties.Id,Unit__c = unit.Id);
        insert unitSale;

            Receivable_Item__c receivableItem = new Receivable_Item__c(
      Name__c = 'Test Receivable Item',
      Unit_Sale__c = unitSale.Id
    );
    insert receivableItem;
        Payment_Plan_Item__c paymentPlanItem1 = new Payment_Plan_Item__c(
            Unit_Sale__c = unitSale.Id,
            Status__c = 'Not Invoiced',
            Receivable_Item__c = receivableItem.Id,
            Payment_Plan_Item_Name__c = 'Test Item 1'
        );
        
        Payment_Plan_Item__c paymentPlanItem2 = new Payment_Plan_Item__c(
            Unit_Sale__c = unitSale.Id,
            Status__c = 'Pending Verification',
            Receivable_Item__c = receivableItem.Id,
            Payment_Plan_Item_Name__c = 'Test Item 2'
        );
        
        insert new List<Payment_Plan_Item__c>{paymentPlanItem1, paymentPlanItem2};

        Post_Sale_Transactions__c pstRecord = new Post_Sale_Transactions__c(
            Unit_Sale__c = unitSale.Id,
            Receivable_Item__c = receivableItem.Id
        );
        insert pstRecord;

        Test.startTest();
        // Call the method to test
        List<Payment_Plan_Item__c> result = PstAmendmentPaymentPlanRetrieve.getppitems(pstRecord.Id);
        Test.stopTest();

        // Verify the results
        System.assertEquals(2, result.size(), 'Expected 2 payment plan items to be returned.');
    }

    @isTest
    static void testGetppitemsInvoiced() {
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




        // Create test data
        Unit_Sale__c unitSale = new Unit_Sale__c(Property__c = properties.Id, unit__c= unit.Id);
        insert unitSale;

                        Receivable_Item__c receivableItem = new Receivable_Item__c(
      Name__c = 'Test Receivable Item',
      Unit_Sale__c = unitSale.Id
    );
        insert receivableItem;

        Payment_Plan_Item__c paymentPlanItemInvoiced = new Payment_Plan_Item__c(
            Unit_Sale__c = unitSale.Id,
            Status__c = 'Invoiced',
            Receivable_Item__c = receivableItem.Id,
            Payment_Plan_Item_Name__c = 'Test Item Invoiced'
        );
        
        insert paymentPlanItemInvoiced;

        Post_Sale_Transactions__c pstRecord = new Post_Sale_Transactions__c(
            Unit_Sale__c = unitSale.Id,
            Receivable_Item__c = receivableItem.Id
        );
        insert pstRecord;

        Test.startTest();
        // Call the method to test
        List<Payment_Plan_Item__c> result = PstAmendmentPaymentPlanRetrieve.getppitemsInvoiced(pstRecord.Id);
        Test.stopTest();

        // Verify the results
        System.assertEquals(1, result.size(), 'Expected 1 invoiced payment plan item to be returned.');
    }

    @isTest
    static void testGetmilestone() {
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




        // Create test data
        Unit_Sale__c unitSale = new Unit_Sale__c( Property__c = properties.Id , Unit__c = unit.Id);
        insert unitSale;
            Receivable_Item__c receivableItem = new Receivable_Item__c(
      Unit_Sale__c = unitSale.Id
    );
    insert receivableItem;
        Post_Sale_Transactions__c pstRecord = new Post_Sale_Transactions__c(
            Unit_Sale__c = unitSale.Id
        );
        insert pstRecord;

        Milestone__c milestone = new Milestone__c(
            Name = 'Test Milestone',
            Properties__c = unitSale.Property__c
        );
        insert milestone;

        Test.startTest();
        // Call the method to test
        List<Milestone__c> result = PstAmendmentPaymentPlanRetrieve.getmilestone(pstRecord.Id);
        Test.stopTest();

        // Verify the results
        System.assertEquals(1, result.size(), 'Expected 1 milestone to be returned.');
    }

    @isTest
    static void testGetreceivableItems() {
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
        // Create test data
        Unit_Sale__c unitSale = new Unit_Sale__c(Property__c = properties.Id,Unit__c = unit.Id);
        insert unitSale;

            Receivable_Item__c receivableItem = new Receivable_Item__c(
      Name__c = 'Test Receivable Item',
      Unit_Sale__c = unitSale.Id
    );
    insert receivableItem;
        // Create test data
        Post_Sale_Transactions__c pstRecord = new Post_Sale_Transactions__c(
            Unit_Sale__c = unitSale.Id,
            Receivable_Item__c = receivableItem.Id
        );
        insert pstRecord;

        Test.startTest();
        // Call the method to test
        List<Receivable_Item__c> result = PstAmendmentPaymentPlanRetrieve.getreceivableItems(pstRecord.Id);
        Test.stopTest();

        // Verify the results
        System.assertEquals(1, result.size(), 'Expected 1 receivable item to be returned.');
    }

    @isTest
    static void testGetPaymentPlanItems() {
        // Create test data
        Payment_Item_Master__c paymentItemMaster = new Payment_Item_Master__c(
            Name = 'Test Payment Item',
            Display_Order__c = 1,
            Validation_Order__c = 1,
            Type__c = 'Payment Plan Item'
        );
        insert paymentItemMaster;

        Test.startTest();
        // Call the method to test
        List<Payment_Item_Master__c> result = PstAmendmentPaymentPlanRetrieve.getPaymentPlanItems(String.valueOf(paymentItemMaster.Display_Order__c));
        Test.stopTest();

        // Verify the results
        System.assertEquals(1, result.size(), 'Expected 1 payment item master to be returned.');
    }

    @isTest
    static void testUpdatePendingAmountZeroFlag() {
        // Create test data
        Post_Sale_Transactions__c pstRecord = new Post_Sale_Transactions__c(
            PendingAmountZero_Flag__c = false
        );
        insert pstRecord;

        Test.startTest();
        // Call the method to test
        PstAmendmentPaymentPlanRetrieve.updatePendingAmountZeroFlag(pstRecord.Id, true);
        Test.stopTest();

        // Reload the record and verify the flag was updated
        pstRecord = [SELECT PendingAmountZero_Flag__c FROM Post_Sale_Transactions__c WHERE Id = :pstRecord.Id];
        System.assertEquals(true, pstRecord.PendingAmountZero_Flag__c, 'Expected PendingAmountZero_Flag__c to be true.');
    }

    @isTest
    static void testSaveDraftValues() {
        // Create test data
        Payment_Plan_Item__c paymentPlanItem = new Payment_Plan_Item__c(
            Status__c = 'Not Invoiced'
        );
        insert paymentPlanItem;

        // Prepare data for saving
        List<Payment_Plan_Item__c> itemsToSave = new List<Payment_Plan_Item__c>{paymentPlanItem};
        
        Test.startTest();
        // Call the method to test
        PstAmendmentPaymentPlanRetrieve.saveDraftValues(itemsToSave);
        Test.stopTest();

        // Verify that the item was updated
        Payment_Plan_Item__c updatedItem = [SELECT Status__c FROM Payment_Plan_Item__c WHERE Id = :paymentPlanItem.Id];
        System.assertEquals('Not Invoiced', updatedItem.Status__c, 'Expected status to remain unchanged.');
    }
}