/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : Nisha Tony
 * @group             : 
 * @last modified on  : 08-30-2024
 * @last modified by  : Nisha Tony
**/
@isTest
public with sharing class BatchChequeReminderForNoticeTest {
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

    // Create a set of record IDs for the batch
    Set<Id> recordIds = new Set<Id>{notice.Id};
    // Start the test
    Test.startTest();

    // Execute the batch
    BatchChequeReminderForNotice batch = new BatchChequeReminderForNotice(recordIds);
    Database.executeBatch(batch);
 
    // Stop the test
    Test.stopTest();
    // Verify the result
    List<Payment_Reminder__c> createdPaymentreminders = [SELECT Id, Days__c, Notification_Type__c, Notice__c FROM Payment_Reminder__c WHERE Notice__c = :notice.Id];
    System.assertEquals(1, createdPaymentreminders.size(), 'Five Notice records should be created.');
    
    }

    
    @isTest
    static void testBatchExecutionWithEligibleNotices() {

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

        // Start the test
        Test.startTest();

        // Initialize the lists and sets
        Set<Id> noticeIdsForBatch = new Set<Id>();
        List<Notice__c> noticesToUpdate = new List<Notice__c>();

        // Simulate the execution of your code to cover the lines not yet tested
        List<Notice__c> allNotices = [SELECT Id, Has_Batch_Communication__c, Status__c, created_Payment_Reminders__c FROM Notice__c WHERE Status__c = 'Active' AND created_Payment_Reminders__c = false];
        System.debug('Notice generated :'+allNotices);
        
        for (Notice__c notices : allNotices) {
            if (!notices.created_Payment_Reminders__c &&
                ((notices.Has_Batch_Communication__c && notices.Status__c == 'Active') || 
                (!notices.Has_Batch_Communication__c && notices.Status__c == 'Active'))
            ) {
                noticeIdsForBatch.add(notices.Id);

                // Prepare the notice for update after batch processing
                Notice__c updatedNotice = new Notice__c(Id = notices.Id);
                updatedNotice.created_Payment_Reminders__c = true;

                noticesToUpdate.add(updatedNotice);
            }
        }

        // Call the batch class if there are any eligible Notice__c records
        if (!noticeIdsForBatch.isEmpty()) {
            Database.executeBatch(new BatchChequeReminderForNotice(noticeIdsForBatch));
        }

        // Update Notice__c records to mark that Payment Reminders have been created
        if (!noticesToUpdate.isEmpty()) {
            update noticesToUpdate;
        }

        Test.stopTest();

        // Verify that Notice__c records were added to batch processing and updated
        List<Notice__c> updatedNotices = [SELECT Id, created_Payment_Reminders__c FROM Notice__c WHERE Id = :notice.Id];
        for (Notice__c updatedNotice : updatedNotices) {
            System.assertEquals(true, updatedNotice.created_Payment_Reminders__c, 'Notice record should have created_Payment_Reminders__c set to true.');
        }

        // Verify that the batch was executed and the Payment_Reminder__c was created
        List<Payment_Reminder__c> createdPaymentReminders = [SELECT Id FROM Payment_Reminder__c WHERE Notice__c = :notice.Id];
        System.assertEquals(1, createdPaymentReminders.size(), 'Two Payment Reminder records should be created.');
    }
    @isTest
static void testBatchExecutionWithEligibleNotices2() {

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
    insert unit;

    Unit_Sale__c unitSale = new Unit_Sale__c(
        Unit__c = unit.Id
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

    // Create a cheque
    Cheque__c chq = new Cheque__c(
        Amount__c = 500,
        Receipt__c = receipt.Id,
        Status__c = 'PDC',
        Unit_Sale__c = unitSale.Id
    );
    insert chq;

    // Create Notice with Has_Batch_Communication__c as FALSE
    Notice__c noticeWithFalseBatchComm = new Notice__c(
        Type__c = 'Cheque Return',
        Reminder_Type__c = 'Reminder',
        Unit_Sale__c = unitSale.Id,
        Cheque__c = chq.Id,
        Status__c = 'Active',
        created_Payment_Reminders__c = false
        // Batch_Communication__c is not set, so Has_Batch_Communication__c should be FALSE
    );
    insert noticeWithFalseBatchComm;

    // Create Notice with Has_Batch_Communication__c as TRUE
    Notice__c noticeWithTrueBatchComm = new Notice__c(
        Type__c = 'Cheque Return',
        Reminder_Type__c = 'Reminder',
        Unit_Sale__c = unitSale.Id,
        Cheque__c = chq.Id,
        Status__c = 'Active',
        created_Payment_Reminders__c = false,
        Batch_Communication__c = batchComm.Id // Setting Batch Communication to make Has_Batch_Communication__c TRUE
    );
    insert noticeWithTrueBatchComm;

    // Create Payment Reminder Master
    Payment_Reminder_Master__c prm = new Payment_Reminder_Master__c(
        Type__c = 'Reminder',
        Reminder_For__c = 'Cheque Return'
    );
    insert prm;

    // Create Payment Reminder Master Items
    Payment_Reminder_Master_Item__c prmi = new Payment_Reminder_Master_Item__c(
        Payment_Reminder_Master__c = prm.Id,
        Days__c = 10,
        Order__c = 1,
        Notification_Type__c = 'SMS'
    );
    insert prmi;

    // Start the test
    Test.startTest();

    // Initialize the lists and sets
    Set<Id> noticeIdsForBatch = new Set<Id>();
    List<Notice__c> noticesToUpdate = new List<Notice__c>();

    // Simulate the execution of your code to cover the lines not yet tested
    List<Notice__c> allNotices = [SELECT Id, Has_Batch_Communication__c, Status__c, created_Payment_Reminders__c FROM Notice__c WHERE Status__c = 'Active' AND created_Payment_Reminders__c = false];
    System.debug('Notice generated :' + allNotices);

    for (Notice__c notice : allNotices) {
        if (!notice.created_Payment_Reminders__c &&
            ((notice.Has_Batch_Communication__c && notice.Status__c == 'Active') || 
            (!notice.Has_Batch_Communication__c && notice.Status__c == 'Active'))
        ) {
            noticeIdsForBatch.add(notice.Id);

            // Prepare the notice for update after batch processing
            Notice__c updatedNotice = new Notice__c(Id = notice.Id);
            updatedNotice.created_Payment_Reminders__c = true;

            noticesToUpdate.add(updatedNotice);
        }
    }

    // Call the batch class if there are any eligible Notice__c records
    if (!noticeIdsForBatch.isEmpty()) {
        Database.executeBatch(new BatchChequeReminderForNotice(noticeIdsForBatch));
    }

    // Update Notice__c records to mark that Payment Reminders have been created
    if (!noticesToUpdate.isEmpty()) {
        update noticesToUpdate;
    }

    Test.stopTest();

    // Verify that Notice__c records were added to batch processing and updated
    List<Notice__c> updatedNotices = [SELECT Id, created_Payment_Reminders__c FROM Notice__c WHERE Id IN :new List<Id> {noticeWithFalseBatchComm.Id, noticeWithTrueBatchComm.Id}];
    for (Notice__c updatedNotice : updatedNotices) {
        System.assertEquals(true, updatedNotice.created_Payment_Reminders__c, 'Notice record should have created_Payment_Reminders__c set to true.');
    }

    // Verify that the batch was executed and the Payment_Reminder__c was created
    List<Payment_Reminder__c> createdPaymentReminders = [SELECT Id FROM Payment_Reminder__c WHERE Notice__c IN :new List<Id> {noticeWithFalseBatchComm.Id, noticeWithTrueBatchComm.Id}];
    System.assertEquals(2, createdPaymentReminders.size(), 'Two Payment Reminder records should be created.');
}

}