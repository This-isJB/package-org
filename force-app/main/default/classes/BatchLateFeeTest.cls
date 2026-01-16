/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : Nisha Tony
 * @group             : 
 * @last modified on  : 10-06-2024
 * @last modified by  : Nisha Tony
**/
@isTest
public with sharing class BatchLateFeeTest {
    @isTest
    static void testBatchExecution() {

        // Create test data
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Contact testContact = new Contact(
        LastName = 'Test Contact',
        AccountId = testAccount.Id,
        Email = 'sr@gmail.com'
        );
        insert testContact;

        //Enquiry
        Enquiry__c enquiry = new Enquiry__c(
        Account__c = testAccount.Id,
        Contact__c = testContact.Id
        );
        insert enquiry;

        //tax Code
        Tax_Code__c taxCode = new Tax_Code__c(
            Name = 'Test Tax Code',
            Tax_Percentage__c = 2.00
        );
        insert taxCode;

        // project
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

        // Create property

        Properties__c properties = new Properties__c(
        Name = 'Test Property',
        Project__c = project.Id,
        Stage__c = 'Completed',
        UOM__c = 'Sq. Meter',
        Total_Area__c = 100,
        Penalty_Charges__c = 500.00,
        Interest_Rate__c = 2.00
        );
        insert properties;

        // Create country
         Country__c testCountry = new Country__c(Name = 'Test Country');
        insert testCountry;
        
        //Milestone
        Milestone__c milestone = new Milestone__c(
        Name = 'Milestone test',
        Tentative_Due_Date_of_Completion__c = Date.today()
        );
        insert milestone;
        
        // units
        Units__c unit = new Units__c(
        Name = 'Unit 1',
        Status__c = 'Reserved',
        Country__c = testCountry.Id,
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

        //Offer
              Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Condition__c='Sale_through__c = Direct;Stages__c = New',Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;

        Offer__c ofr = new  Offer__c(
            Enquiry__c = enquiry.Id,
            Tax_Code__c = taxCode.Id,
            Sale_through__c=  'Direct',Stages__c='New',Customer_Type__c = 'Corporate' 
        );
        insert ofr;

        //unit sale
        Unit_Sale__c testUnitSale = new Unit_Sale__c(
            Unit__c = unit.Id,
            Primary_Contact__c = testContact.Id,
            Corporate_customer__c = testAccount.Id,
            Project__c = project.Id,
            Property__c = properties.Id,
            Offer__c = ofr.Id
        );
        insert testUnitSale;

        Receivable_Item__c receivableItem = new Receivable_Item__c(
        Name__c = 'Test Receivable Item',
        Unit_Sale__c = testUnitSale.Id
        );
        insert receivableItem;

        // Late Payment Fee
        Late_Payment_Fee_Batch_Generation__c latePayfee = new Late_Payment_Fee_Batch_Generation__c(
            Project__c = project.Id,
            Properties__c = properties.Id,
            INST_Not_Paid_Or_Partially_Paid__c = true
        );
        insert latePayfee;

        //Payment Plan Items
        Payment_Plan_Item__c paymentPlanItem1 = new Payment_Plan_Item__c(
            Actual_Due_Date__c = Date.today().addDays(-10),
            Contact__c = testContact.Id,
           // Customer_Account__c = testAccount.Id,
            Amount__c = 1000.00,
            Milestone__c = milestone.Id,
            Project__c = project.Id,
            Properties__c = properties.Id,
            Tax_Percentage__c = 2.00,
            Tax_Amount__c = 20.00,
            Total_Amount_Excluding_Tax__c = 980.00,
            Unit_Sale__c = testUnitSale.Id,
            Units__c = unit.Id,
            Late_Payment_Fee_Batch_Generation__c = latePayfee.Id,
            Status__c = 'Not Invoiced'
           
        );
        insert paymentPlanItem1;
        
        Payment_Plan_Item__c paymentPlanItem2 = new Payment_Plan_Item__c(
            Actual_Due_Date__c = Date.today().addDays(-15),
            Contact__c = testContact.Id,
            Customer_Account__c = testAccount.Id,
            Amount__c = 1500.00,
            Milestone__c = milestone.Id,
            Project__c = project.Id,
            Properties__c = properties.Id,
            Tax_Percentage__c = 2.00,
            Tax_Amount__c = 30.00,
            Total_Amount_Excluding_Tax__c = 1470.00,
            Unit_Sale__c = testUnitSale.Id,
            Units__c = unit.Id,
            Late_Payment_Fee_Batch_Generation__c = latePayfee.Id,
            Status__c = 'Partially Received'
            
        );
        insert paymentPlanItem2;
        // Execute the Batch
        Test.startTest();
        Set<Id> recordIds = new Set<Id>{latePayfee.Id};
        batchLateFee batchJob = new batchLateFee(recordIds);
        Database.executeBatch(batchJob);
        Test.stopTest();

        // Assertions
        Payment_Plan_Item__c updatedPPI1 = [SELECT Id, Late_Payment_Fee_Batch_Generation__c, Late_Payment_Applied_Till__c FROM Payment_Plan_Item__c WHERE Id = :paymentPlanItem1.Id];
        System.assert(updatedPPI1.Late_Payment_Fee_Batch_Generation__c == null, 'Late Payment Fee Batch Generation should be null');
        System.assert(updatedPPI1.Late_Payment_Applied_Till__c == Date.today(), 'Late Payment Applied Till should be today\'s date');

        Payment_Plan_Item__c updatedPPI2 = [SELECT Id, Late_Payment_Fee_Batch_Generation__c, Late_Payment_Applied_Till__c FROM Payment_Plan_Item__c WHERE Id = :paymentPlanItem2.Id];
    //    System.assert(updatedPPI2.Late_Payment_Fee_Batch_Generation__c == null, 'Late Payment Fee Batch Generation should be null');
        System.assert(updatedPPI2.Late_Payment_Applied_Till__c == paymentPlanItem2.Payment_Completed_Date__c, 'Late Payment Applied Till should be the Payment Completed Date');

        List<Receivable_Item__c> receivableItems = [SELECT Id, Amount__c, Amount_Excluding_tax__c, Tax_Amount__c FROM Receivable_Item__c WHERE Unit_Sale__c = :testUnitSale.Id];
        System.assert(receivableItems.size() > 0, 'Receivable Items should be created.');
      //  System.assert(receivableItems[0].Amount__c > 0, 'Amount should be greater than zero.');

    }
}