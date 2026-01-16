/**
 * @module            : Real_Estate_Module
 * @description       : test class for PayableTriggerDefaultValuesTest
 * @author            : Nisha Tony
 * @group             : PayableTrigger
 * @last modified on  : 10-06-2024
 * @last modified by  : Nisha Tony
 **/
@isTest
public with sharing class PayableTriggerDefaultValuesTest {
    @TestSetup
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

        // Create a test Tax Code (Assuming it's a custom object related to Offer)
        Tax_Code__c taxCode = new Tax_Code__c(Name = 'Test Tax Code');
        insert taxCode;
      Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Condition__c='Sale_through__c = Direct;Stages__c = New',Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
    // Insert offer
    

    Offer__c offer2 = new Offer__c(Sale_through__c='Direct',Stages__c='New',Customer_Type__c = 'Individual');
    insert offer2;
    Offer__c offer3 = new Offer__c(Sale_through__c='Direct',Stages__c='New');
    insert offer3;
        // Create a test Offer
        Offer__c offer = new Offer__c(Tax_Code__c = taxCode.Id,Sale_through__c=  'Direct',Stages__c='New',Customer_Type__c = 'Corporate');
        insert offer;
    }

    @IsTest
    static void testBeforeInsert() {
        // Retrieve the test Unit_Sale record
        Unit_Sale__c unitSale = [SELECT Id, Corporate_customer__c, Primary_Contact__c, Offer__r.Tax_Code__c,Unit__c FROM Unit_Sale__c LIMIT 1];

        // Create a new Payables__c record without a Tax_Code__c value
        Payables__c payable = new Payables__c(Sale__c = unitSale.Id, Amount__c = 500,Type__c = 'Credit Memo');

        // Insert the Payables__c record to trigger the beforeInsert logic
        Test.startTest();
        insert payable;
        Test.stopTest();

        // Retrieve the inserted Payables__c record
        Payables__c insertedPayable = [SELECT Customer_Account__c, Customer_Contact__c, Tax_Code__c FROM Payables__c WHERE Id = :payable.Id];

        // Assertions to verify that the values have been correctly populated
        System.assertEquals(unitSale.Corporate_customer__c, insertedPayable.Customer_Account__c, 'Customer Account should match the Unit Sale Corporate Customer');
        System.assertEquals(unitSale.Primary_Contact__c, insertedPayable.Customer_Contact__c, 'Customer Contact should match the Unit Sale Primary Contact');
        System.assertEquals(unitSale.Offer__r.Tax_Code__c, insertedPayable.Tax_Code__c, 'Tax Code should match the Offer Tax Code');
    }
   
}