/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 09-03-2024
 * @last modified by  : SREERAM.R
**/
@isTest
public class UnitSaleTriggerAutoInvoicingTest {
@TestSetup
static void makeData(){
   // Create Account
       Account testAccount = new Account(Name = 'Test Account 1', Industry = 'Technology', Type = 'Prospect');
    insert testAccount;
    // Create Contact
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
      Enabled_For_Auto_Invoicing__c = TRUE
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

     // Create Payment_Plan_Item__c record
    Payment_Plan_Item__c ppi = new Payment_Plan_Item__c(
        Actual_Due_Date__c = Date.today() - 1,
        Units__c = unit.Id,
        Contact__c = testContact.Id,
        Customer_Account__c = testAccount.Id,
        Amount__c = 100.0,
        Project__c = project.Id,
        Properties__c = properties.Id,
        Tax_Amount__c = 10.0,
        Total_Amount_Excluding_Tax__c = 90.0,
        Unit_Sale__c = unitSale.Id
    );
    insert ppi;

}
    @isTest
    static void updateUnitSaleAutoInvoicing() {
        // Update the Receipt__c record to set Distribute_for_contact__c to 'no'
        Unit_Sale__c unitSale = [SELECT Id FROM Unit_Sale__c LIMIT 1];
        unitSale.Payment_Plan_Items_Created__c = True;
        update unitSale;
        List<Invoice__c> invoices = [SELECT Id FROM Invoice__c];
        // Assert that the returned list is not empty and contains expected records
        System.assert(!invoices.isEmpty(), 'Expected non-empty list of invoices');
        System.assertEquals(1, invoices.size(), 'Invoice generated for the ppi');
    }

}