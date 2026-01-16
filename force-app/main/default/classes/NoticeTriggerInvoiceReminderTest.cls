/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : Nisha Tony
 * @group             : 
 * @last modified on  : 09-09-2024
 * @last modified by  : Nisha Tony
**/
@isTest
public with sharing class NoticeTriggerInvoiceReminderTest {
    @isTest
    static void NoticeTriggerInvoiceReminderTest() {
    // Create test data
    Account testAccount = new Account(Name = 'Test Account');
    insert testAccount;

    Contact testContact = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount.Id,
      Email = 'sr@gmail.com'
    );
    insert testContact;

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
      Total_Area__c = 100
    );
    insert properties;
    // Create country

    Country__c testCountry = new Country__c(Name = 'Test Country');
    insert testCountry;
    // Create unit

    Units__c unit = new Units__c(
      Name = 'Test Unit',
      Status__c = 'Sold',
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
    insert unit ;

    Unit_Sale__c unitSale = new Unit_Sale__c(
        Unit__c = unit.Id
    );
    insert unitSale;

    Payment_Plan_Item__c ppi = new Payment_Plan_Item__c(
        Actual_Due_Date__c = Date.today(),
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

    Invoice__c inv = new Invoice__c (
        Account__c =  testAccount.Id,
        Payment_Plan_Item__c = ppi.Id,
        Unit_Sale__c = unitSale.Id,
        Units__c = unit.Id,
        Status__c = 'Active'
    );
    insert inv;

    //Create Notice
    Notice__c notice = new Notice__c(
        Type__c = 'Invoice Reminder',
        Reminder_Type__c = 'Reminder',
        Unit_Sale__c = unitSale.Id,
        Corporate_Customer__c = testAccount.Id,
        Primary_Contact__c = testContact.Id,
        Invoice__c = inv.Id,
        Status__c = 'Under Approval',
        created_Payment_Reminders__c = false
    );
    insert notice;

    //create payment Reminder Master
    Payment_Reminder_Master__c prm = new Payment_Reminder_Master__c(
        Type__c = 'Reminder',
        Reminder_For__c =  'Invoice Reminder'
    );
    insert prm;
    //create payment Reminder Master Items
    Payment_Reminder_Master_Item__c prmi = new Payment_Reminder_Master_Item__c(
        Payment_Reminder_Master__c = prm.Id,
        Days__c = 10,
        Order__c = 1,
        Notification_Type__c = 'SMS'
    );
    insert prmi;

        Test.startTest();
        notice.Status__c = 'Active';
        update notice;
        Test.stopTest();
    





    }
}