/**
 * @module            : Real_Estate_Module
 * @description       : test class for eceiptDistributionTriggerDefaultValues
 * @author            : Nisha Tony
 * @group             : Receipt Distribution
 * @last modified on  : 08-28-2024
 * @last modified by  : Nisha Tony
 **/
@isTest
public with sharing class ReceiptDistributionTriggerDefaultValTest {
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
        // insert receipt distribution
        receipt_distributions__c rctDist = new receipt_distributions__c (
            Unit_Sale__c = unitSale.Id,
            Payment_Plan_Item__c = ppiList[0].Id,
            Receipt__c = receipt.Id
        );
        insert rctDist;
    }
    @isTest
    static void testBeforeInsert() {
       
        // Retrieve the test Unit_Sale record
        Unit_Sale__c unitSale = [SELECT Id, Corporate_customer__c, Primary_Contact__c, Unit__c, Unit__r.Project__c FROM Unit_Sale__c LIMIT 1];

        // Retrieve the test Payment plan record
        Payment_Plan_Item__c ppi = [SELECT Id FROM Payment_Plan_Item__c LIMIT 1];
        // Create a new Receipt_Distribution record
        receipt_distributions__c receiptDistribution = new receipt_distributions__c (
            Unit_Sale__c = unitSale.Id,
            Payment_Plan_Item__c = ppi.Id
        );

        // Call the method with the valid recordId
        Test.startTest();
        insert receiptDistribution;
        Test.stopTest();
        // Retrieve the inserted Receipt_Distribution record
        receipt_distributions__c insertedReceiptDistribution = [SELECT Account__c, Contact__c, Project__c, Unit_Sale__c, Units__c FROM receipt_distributions__c WHERE Id = :receiptDistribution.Id];
        // Assertions to verify that the values have been correctly populated
        System.assertEquals(unitSale.Corporate_customer__c, insertedReceiptDistribution.Account__c, 'Account should match the Unit Sale Corporate Customer');
        System.assertEquals(unitSale.Primary_Contact__c, insertedReceiptDistribution.Contact__c, 'Contact should match the Unit Sale Primary Contact');
        System.assertEquals(unitSale.Unit__r.Project__c, insertedReceiptDistribution.Project__c, 'Project should match the Unit Sale Project');
        System.assertEquals(unitSale.Id, insertedReceiptDistribution.Unit_Sale__c, 'Unit Sale Id should match');
        System.assertEquals(unitSale.Unit__c, insertedReceiptDistribution.Units__c, 'Unit should match the Unit Sale Unit');
    }

}