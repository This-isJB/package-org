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
public with sharing class PstOfferCreationHelperTesting {
  @testSetup
    static void setupTestData() {
                            //Insert payment plan template
    Payment_Plan_template__c ppTemplate = new Payment_Plan_template__c(
      Name = 'Test Payment Plan Template',
      Template_Type__c ='Parking'
    );
    insert ppTemplate;
        //Create milestone    
Milestone__c milestone = new Milestone__c(
      Name = 'Milestone test',
      Tentative_Due_Date_of_Completion__c = Date.today()
    );
    insert milestone;
    //Insert receivable item
    Payment_Item_Master__c receivableItem= new Payment_Item_Master__c(Type__c = 'Receivable Item',Name = 'Receivable Item');
    insert receivableItem;
    //Insert payment plan item
    Payment_Item_Master__c paymentPlanItem= new Payment_Item_Master__c(Type__c = 'payment plan item',Name = 'Payment Plan Item');
    insert paymentPlanItem;
    //Insert template items
    List<Template_Item__c> ppTemplateItems = new List<Template_Item__c>();
    Template_Item__c templateItem1 = new Template_Item__c(Item_Name__c = receivableItem.Id,Payment_Plan_Template__c = ppTemplate.Id,Days__c = null,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Due date',Milestone__c = null,Order__c = 1,Tentative_Due_Date__c = Date.newInstance(2024,9,20));
    ppTemplateItems.add(templateItem1);
        Template_Item__c templateItem2 = new Template_Item__c(Item_Name__c = receivableItem.Id,Payment_Plan_Template__c = ppTemplate.Id,Days__c = 30,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Due Days',Milestone__c = null,Order__c = 1,Tentative_Due_Date__c = null);
    ppTemplateItems.add(templateItem2);
        Template_Item__c templateItem3 = new Template_Item__c(Item_Name__c = receivableItem.Id,Payment_Plan_Template__c = ppTemplate.Id,Days__c = null,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Milestone',Milestone__c = milestone.Id,Order__c = 1,Tentative_Due_Date__c = null);
    ppTemplateItems.add(templateItem3);
        Template_Item__c templateItem4 = new Template_Item__c(Item_Name__c = receivableItem.Id,Payment_Plan_Template__c = ppTemplate.Id,Days__c = 30,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Post Date Handover	',Milestone__c = null,Order__c = 1,Tentative_Due_Date__c = null);
    ppTemplateItems.add(templateItem4);
    Insert ppTemplateItems;
        // Create Account
    Account testAccount = new Account(Name = 'Test Account 1', Industry = 'Technology', Type = 'Prospect');
    insert testAccount;
    // Create Contacts
    Contact testContact = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount.Id
    );
    insert testContact;
        Contact transferContact = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount.Id
    );
    insert transferContact;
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
    //Create unit sale

    //Create unit
    Units__c unit1 = new Units__c(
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
    insert unit1;
        //Create unit
    Units__c unit2 = new Units__c(
      Name = 'Unit 2',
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
    insert unit2;
        Units__c unit3 = new Units__c(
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
    insert unit3;    
    Units__c unit4 = new Units__c(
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
    insert unit4;
        Units__c unit5 = new Units__c(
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
    insert unit5;
        Units__c unit6 = new Units__c(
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
    insert unit6;
            Units__c unit7 = new Units__c(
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
    insert unit7;
            Units__c unit8 = new Units__c(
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
    insert unit8;

    Unit_Sale__c unitSale1 = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit1.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id,
      Status__c = 'Sold'
    );
    insert unitSale1;
        Unit_Sale__c unitSale2 = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit2.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id,
      Status__c = 'Sold'
    );
    insert unitSale2;
            Unit_Sale__c unitSale3 = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit5.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id,
      Status__c = 'Sold'
    );
    insert unitSale3;
        Unit_Sale__c unitSale4 = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit7.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id,
      Status__c = 'Sold'
    );
    insert unitSale4;
        Unit_Sale__c unitSale5 = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit8.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id,
      Status__c = 'Sold'
    );
    insert unitSale5;
        // Create Unit_Sale__c records
        // List<Unit_Sale__c> unitSales = new List<Unit_Sale__c>();
        // for (Integer i = 0; i < 2; i++) {
        //     Unit_Sale__c unitSale = new Unit_Sale__c(
        //         Payment_Plan_Template__c = 'TestTemplate' + i,
        //         Sale_Through__c = 'Online'
        //     );
        //     unitSales.add(unitSale);
        // }
        // insert unitSales;

        // Create Post_Sale_Transactions__c records
        List<Post_Sale_Transactions__c> pstRecords = new List<Post_Sale_Transactions__c>();

            Post_Sale_Transactions__c pst1 = new Post_Sale_Transactions__c(
                Unit_Sale__c = unitSale1.Id,
                Type__c = 'Downgrade',
                Customer_Account__c = testAccount.Id ,
                Customer_Contact__c = testContact.Id,
                To__c = unit3.Id,
                From__c = unit1.Id
            );
            pstRecords.add(pst1);
                        Post_Sale_Transactions__c pst2 = new Post_Sale_Transactions__c(
                Unit_Sale__c = unitSale2.Id,
                Type__c = 'Upgrade',
                Customer_Account__c = testAccount.Id,
                Customer_Contact__c = testContact.Id,
                To__c = unit4.Id,
                From__c = unit2.Id
            );
            pstRecords.add(pst2);
                                    Post_Sale_Transactions__c pst3 = new Post_Sale_Transactions__c(
                Unit_Sale__c = unitSale3.Id,
                Type__c = 'Transfer',
                Customer_Account__c = testAccount.Id,
                Customer_Contact__c = testContact.Id,
                Transfer_To_Contact__c  = transferContact.Id,
                To__c = unit6.Id
            );
            pstRecords.add(pst3);
                        Post_Sale_Transactions__c pst4 = new Post_Sale_Transactions__c(
                Unit_Sale__c = unitSale4.Id,
                Type__c = 'Downgrade',
                Customer_Contact__c = testContact.Id,
                To__c = unit3.Id,
                From__c = unit1.Id
            );
            pstRecords.add(pst4);
                        Post_Sale_Transactions__c pst5 = new Post_Sale_Transactions__c(
                Unit_Sale__c = unitSale5.Id,
                Type__c = 'Upgrade',
                Customer_Contact__c = testContact.Id,
                To__c = unit4.Id,
                From__c = unit2.Id
            );
                        pstRecords.add(pst5);
        insert pstRecords;

        // Create a Country__c record
        // Country__c country = new Country__c(Name = 'United States');
        // insert country;




            Units__c unit9 = new Units__c(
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
    insert unit9;
                Units__c unit10 = new Units__c(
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
    insert unit10;

        // Create a Unit Sale and associate with test units
        Unit_Sale__c unitSale = new Unit_Sale__c(
          Unit__c = unit9.Id,
            Payment_Plan_Template__c = [SELECT Id FROM Payment_Plan_Template__c LIMIT 1].Id, 
            Sale_Through__c = 'Direct' // or any appropriate value for Sale Through
        );
        insert unitSale;

        // Create Post Sale Transactions

        Post_Sale_Transactions__c pstTransfer = new Post_Sale_Transactions__c(
            Unit_Sale__c = unitSale.Id,
            Type__c = 'Transfer',
            From__c = unit9.Id,
            Transfer_To_Account__c = [SELECT Id FROM Account LIMIT 1].Id,
            Transfer_To_Contact__c = [SELECT Id FROM Contact LIMIT 1].Id
        );
        insert pstTransfer;
    }

    @isTest
    static void testOfferCreation() {
           Country__c country = new Country__c(Name = 'Test Country');
Insert country;
        // Fetch the test data
        List<Post_Sale_Transactions__c> pstToAdded = [
            SELECT Id, Unit_Sale__c, Type__c, Customer_Account__c, Customer_Contact__c, To__c,Transfer_To_Contact__c,From__c,Transfer_To_Account__c
            FROM Post_Sale_Transactions__c
        ];
        List<Id> pstToAddedId = new List<Id>();
        Set<Id> pstToAddedUnitSaleIds = new Set<Id>();
        Set<Id> unitToIds = new Set<Id>();

        // Prepare input for offerCreation method
        for (Post_Sale_Transactions__c pst : pstToAdded) {
            pstToAddedId.add(pst.Id);
            pstToAddedUnitSaleIds.add(pst.Unit_Sale__c);
            unitToIds.add(pst.To__c);
        }

        // Call the method
        Test.startTest();
        PSTOfferCreationHelper.offerCreation(pstToAdded, pstToAddedId, pstToAddedUnitSaleIds, unitToIds);
        Test.stopTest();

        // Verify that offers were created
        List<Offer__c> offers = [SELECT Id, Type__c, Status__c, Transaction_Type__c, Customer_Type__c FROM Offer__c];
        // System.assertEquals(2, offers.size(), 'Expected two offers to be created.');
        for (Offer__c offer : offers) {
            System.assertEquals('New', offer.Status__c, 'Expected the offer status to be New.');
            System.assertEquals('Sales', offer.Transaction_Type__c, 'Expected the transaction type to be Sales.');
        }
    }


    // @isTest
    // static void testOfferCreationTransfer() {
    //     // Fetch the necessary data for the test
    //     List<Post_Sale_Transactions__c> pstRecords = [SELECT Id, Type__c, Unit_Sale__c, To__c, From__c, Customer_Account__c, Customer_Contact__c, Transfer_To_Account__c, Transfer_To_Contact__c FROM Post_Sale_Transactions__c];

    //     Set<Id> pstUnitSaleIds = new Set<Id>();
    //     for (Post_Sale_Transactions__c pst : pstRecords) {
    //         pstUnitSaleIds.add(pst.Unit_Sale__c);
    //     }

    //     // Call the method under test
    //     Test.startTest();
    //     PSTOfferCreationHelper.offerCreation(pstRecords, pstRecords, pstUnitSaleIds, unitToIds);
    //     Test.stopTest();

    //     // Perform assertions to ensure offers were created and transactions were updated
    //     List<Offer__c> offers = [SELECT Id, Type__c, Post_Sale_Transaction__c FROM Offer__c];
    //     System.assert(offers.size() > 0, 'Offers should have been created.');

    //     List<Post_Sale_Transactions__c> updatedPSTs = [SELECT Id, Generate_offer_time_pst__c FROM Post_Sale_Transactions__c WHERE Generate_offer_time_pst__c != NULL];
    //     System.assert(updatedPSTs.size() > 0, 'Post Sale Transactions should have been updated.');
    // }
}