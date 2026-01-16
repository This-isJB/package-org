/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 09-09-2024
 * @last modified by  : SREERAM.R
**/
@IsTest
public with sharing class PSTPayableCreationHelperTest {
@IsTest
static void testMethodName() {
        //Insert receivable item
    Payment_Item_Master__c receivableItem= new Payment_Item_Master__c(Type__c = 'Receivable Item',Name = 'Receivable Item',Main_item__c = True);
    insert receivableItem;
    //Insert payment plan item
    Payment_Item_Master__c paymentPlanItem= new Payment_Item_Master__c(Type__c = 'payment plan item',Name = 'Payment Plan Item');
    insert paymentPlanItem;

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
    Receivable_Item__c receivableItems = new Receivable_Item__c(
      Name__c = 'Test Receivable Item',
      Unit_Sale__c = unitSale.Id,
      Item__c = receivableItem.Id
    );
    insert receivableItems;
            // Create Payment_Plan_Item__c record
        Payment_Plan_Item__c ppi1 = new Payment_Plan_Item__c(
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
            Status__c = 'Not Invoiced',
            Receivable_Item__c = receivableItems.Id
        );
        insert ppi1;
            // Create Payment_Plan_Item__c record
        Payment_Plan_Item__c ppi2 = new Payment_Plan_Item__c(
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
            Status__c = 'Received',
            Receivable_Item__c = receivableItems.Id,
            Received_Amount__c = 100,
            Payment_Received__c = 'Yes'
        );
        insert ppi2;
                    // Create Payment_Plan_Item__c record
        Payment_Plan_Item__c ppi3 = new Payment_Plan_Item__c(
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
            Status__c = 'Partially Received',
            Receivable_Item__c = receivableItems.Id,
            Received_Amount__c = 50
        );
        insert ppi3;
                    // Create Payment_Plan_Item__c record
        Payment_Plan_Item__c ppi4 = new Payment_Plan_Item__c(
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
            Status__c = 'Invoiced',
            Receivable_Item__c = receivableItems.Id
        );
        insert ppi4;
        Invoice__c invoice = new Invoice__c(Account__c=testAccount.Id,Contact__c=testContact.Id,Invoice_Amount__c=100,Unit_Sale__c=unitSale.Id,Payment_Plan_Item__c=ppi4.Id);
        insert invoice;
        ppi4.Invoice__c = invoice.Id;
        update ppi4;
            //Insert post sale transaction
    Post_Sale_Transactions__c pst = new Post_Sale_Transactions__c(
      Unit_Sale__c = unitSale.Id,
      Type__c = 'Upgrade'
    );
    insert pst;
    pst.Status__c = 'Confirmed';
    update pst;
}
}