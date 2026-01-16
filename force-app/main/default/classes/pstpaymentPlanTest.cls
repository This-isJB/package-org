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
private class pstpaymentPlanTest {

    @isTest
    static void testGetppitems() {
        // Create test data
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

        Post_Sale_Transactions__c postSaleTransaction = new Post_Sale_Transactions__c(Unit_Sale__c = unitSale.Id);
        insert postSaleTransaction;

        // Call the method to be tested
        Test.startTest();
        List<Payment_Plan_Item__c> result = pstpaymentPlan.getppitems(postSaleTransaction.Id);
        List<Milestone__c> milestones = pstpaymentPlan.getmilestone(postSaleTransaction.Id);
        List<Receivable_Item__c> receivableItems = pstpaymentPlan.getreceivableItems(postSaleTransaction.Id);
        Test.stopTest();

        // Add assertions based on the expected behavior
        System.assertNotEquals(null, result);
        // ... add more assertions as needed
    }
        @isTest
    static void testGetppitem() {
        Post_Sale_Transactions__c postSaleTransaction = new Post_Sale_Transactions__c();
        insert postSaleTransaction;

        // Call the method to be tested
        Test.startTest();
        List<Payment_Plan_Item__c> result = pstpaymentPlan.getppitems(postSaleTransaction.Id);
        Test.stopTest();

        // Add assertions based on the expected behavior
        // System.assertEquals(null, result);
        // ... add more assertions as needed
    }

    // @isTest
    // static void testGetmilestone() {
    //     Project__c Project = new Project__c(Name = 'Test Project');
    //     insert Project;
    //     Properties__c property = new Properties__c(Name = 'Test Property',Project__c = Project.Id);
    //     insert property;
    //     Unit_Sale__c unitSale = new Unit_Sale__c(Property__c = property.Id);
    //     insert unitSale;

    //     Post_Sale_Transactions__c postSaleTransaction = new Post_Sale_Transactions__c(Unit_Sale__c = unitSale.Id);
    //     insert postSaleTransaction;

    //     // Call the method to be tested
    //     Test.startTest();
    //     List<Milestone__c> result = pstpaymentPlan.getmilestone(postSaleTransaction.Id);
    //     Test.stopTest();

    //     // Add assertions based on the expected behavior
    //     System.assertNotEquals(null, result);
    //     // ... add more assertions as needed
    // }

    // @isTest
    // static void testGetreceivableItems() {
    //     Project__c Project = new Project__c(Name = 'Test Project');
    //     insert Project;
    //     Properties__c property = new Properties__c(Name = 'Test Property',Project__c = Project.Id);
    //     insert property;
    //     Unit_Sale__c unitSale = new Unit_Sale__c(Property__c = property.Id);
    //     insert unitSale;

    //     Post_Sale_Transactions__c postSaleTransaction = new Post_Sale_Transactions__c(Unit_Sale__c = unitSale.Id);
    //     insert postSaleTransaction;

    //     // Call the method to be tested
    //     Test.startTest();
    //     List<Receivable_Item__c> result = pstpaymentPlan.getreceivableItems(postSaleTransaction.Id);
    //     Test.stopTest();

    //     // Add assertions based on the expected behavior
    //     System.assertNotEquals(null, result);
    //     // ... add more assertions as needed
    // }

    @isTest
    static void testGetPaymentPlanItems() {
        // Call the method to be tested
        Test.startTest();
        List<Payment_Item_Master__c> result = pstpaymentPlan.getPaymentPlanItems();
        Test.stopTest();

        // Add assertions based on the expected behavior
        System.assertNotEquals(null, result);
        // ... add more assertions as needed
    }
    @isTest
    static void testSaveDraftValues() {
        // Create test data
        List<Payment_Plan_Item__c> items = new List<Payment_Plan_Item__c>();
        Payment_Plan_Item__c PaymentPlanItem1 = new Payment_Plan_Item__c();
        insert PaymentPlanItem1;
        Payment_Plan_Item__c PaymentPlanItem2 = new Payment_Plan_Item__c();
        insert PaymentPlanItem2;
        items.add(PaymentPlanItem1);
        items.add(PaymentPlanItem2);
        // Add some test Payment_Plan_Item__c records to the list
        // Ensure that the records have the necessary fields populated for your logic

        // Call the method being tested
        Test.startTest();
        pstpaymentPlan.saveDraftValues(items);
        Test.stopTest();

        // Add assertions to verify the results, if needed
        // For example, you may want to query the database to ensure the records were updated as expected
        List<Payment_Plan_Item__c> updatedItems = [SELECT Id FROM Payment_Plan_Item__c WHERE Id IN :items];
        System.assertEquals(items.size(), updatedItems.size(), 'Number of records updated should match');

        // Add additional assertions as needed based on your specific logic
    }
}