/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 09-05-2024
 * @last modified by  : SREERAM.R
**/
@isTest
public with sharing class NoticeTriggerTest {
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
        // Create Batch_Communication__c record
    Batch_Communication__c batchComm = new Batch_Communication__c(
        Notice_For__c = 'Payment Reminder',
        Reminder_Type__c = 'Reminder',
        Notification_For__c = 'Payment Plan',
        Notification_Type__c = 'SMS',
        Type__c = 'Bulk Notice'
    );
    insert batchComm;
 
    // Create Payment_Plan_Item__c record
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
        Unit_Sale__c = unitSale.Id,
        Batch_Communication__c = batchComm.Id
    );
    insert ppi;
   
    // Create test data for Receipt__c
 
    Receipt__c receipt = new Receipt__c(
        Unit_Sale__c = unitSale.Id,
        Contact__c = testContact.Id,
        Distribute_for_contact__c = 'yes',
        Amount__c = 1000,
        Distributed_Amount__c = 500,
        Cheque_Distributed_Amount__c = 300,
        Account__c = testAccount.Id,
        Mode__c = 'Cheque'
    );
    insert receipt;
   
    // create a cheque
    Cheque__c chq = new Cheque__c(
        Amount__c = 500,
        Receipt__c = receipt.Id,
        Status__c = 'PDC',
        Unit_Sale__c = unitSale.Id
 
    );
    insert chq;  
 
    //Create Notice
    Notice__c notice = new Notice__c(
        Type__c = 'Cheque Return',
        Reminder_Type__c = 'Reminder',
        Unit_Sale__c = unitSale.Id,
        Cheque__c = chq.Id,
        Status__c = 'Active',
        created_Payment_Reminders__c = false
    );
    insert notice;
 
    //create payment Reminder Master
    Payment_Reminder_Master__c prm = new Payment_Reminder_Master__c(
        Type__c = 'Reminder',
        Reminder_For__c =  'Cheque Return'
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
    notice.Type__c = 'Cheque Return';
    notice.Status__c = 'Active';
    update notice;
    }
    @IsTest
    static void testMethodName() {
        Notice__c notice = [Select Id,Unit_Sale__c,Cheque__c,Status__c,Reminder_Type__c,Type__c from Notice__c where Status__c = 'Active' Limit 1];
        Test.startTest();
    }
}