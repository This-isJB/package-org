/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 09-06-2024
 * @last modified by  : SREERAM.R
**/
@IsTest
public with sharing class InvoiceCreationScheduleTest {
@TestSetup
static void makeData(){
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
      Total_Area__c = 100,
      Enabled_For_Auto_Invoicing__c = TRUE,
      Auto_Invoice_Lead_Days__c = 0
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
        //Create unit sale


    Unit_Sale__c unitSale = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id,
      Status__c = 'Sold'
    );
    insert unitSale;
        //Create milestone    
Milestone__c milestone = new Milestone__c(
      Name = 'Milestone test',
      Tentative_Due_Date_of_Completion__c = Date.today()
    );
    insert milestone;
        //receivable item
    Receivable_Item__c receivableItem = new Receivable_Item__c(
      Name__c = 'Test Receivable Item',
      Unit_Sale__c = unitSale.Id
    );
    insert receivableItem;
            // Create Payment_Plan_Item__c record
        Payment_Plan_Item__c paymentPlanItem  = new Payment_Plan_Item__c(
            Actual_Due_Date__c = Date.today(),
            Units__c = unit.Id,
            Contact__c = testContact.Id,
            Customer_Account__c = testAccount.Id,
            Amount__c = 100.0,
            Project__c = project.Id,
            Properties__c = properties.Id,
            Tax_Amount__c = 10.0,
            Total_Amount_Excluding_Tax__c = 90.0,
            Unit_Sale__c = unitSale.Id,
            Status__c = 'Not Invoiced'
        );
        insert paymentPlanItem;
}
   @isTest
    static void testInvoiceCreationSchedule() {
        // Schedule the job to run
        Test.startTest();
        String jobId = System.schedule('Test Invoice Creation', '0 0 0 15 9 ?', new invoiceCreationSchedule());
        Test.stopTest();
        
        // Query the inserted invoices
        List<Invoice__c> invoices = [SELECT Id, Payment_Plan_Item__c, Status__c FROM Invoice__c];
        
        // Verify that the invoice was created
        System.assert(invoices.size() > 0, 'At least one invoice should be created.');
        System.assertEquals('Active', invoices[0].Status__c, 'The invoice should be active.');
        
        // Query the updated Payment_Plan_Item__c records
        List<Payment_Plan_Item__c> paymentPlanItems = [SELECT Id, Status__c, Invoice__c FROM Payment_Plan_Item__c];
        
        // Verify that the payment plan item was updated
        System.assertEquals('Invoiced', paymentPlanItems[0].Status__c, 'The payment plan item should be updated to Invoiced.');
        System.assert(paymentPlanItems[0].Invoice__c != null, 'The payment plan item should be linked to the created invoice.');
    }
}