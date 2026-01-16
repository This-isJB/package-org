/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-07-2024
 * @last modified by  : SREERAM.R
**/
@isTest
private class GetPpisForReceiptDistributionTest {

    @isTest
    static void testMethodName() {
        // Create test data for Account, Contact, Project, Properties, Units, and Unit Sale
                Country__c testCountry = new Country__c(Name = 'Test Country');
        insert testCountry;
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Contact testContact = new Contact(
            LastName = 'Test Contact',
            AccountId = testAccount.Id,
            Email = 'test@example.com'
        );
        insert testContact;

        Project__c project = new Project__c(
            Name = 'Test Project',
            Stage__c = 'Completed',
            Country__c = testCountry.Id,
            State__c = 'Kerala',
            City__c = 'Kochi',
            UOM__c = 'Sq. Meter',
            Total_Area__c = 1000.00,
            Broker_Commission__c = 3.00
        );
        insert project;

        Properties__c properties = new Properties__c(
            Name = 'Test Property',
            Project__c = project.Id,
            Stage__c = 'Completed',
            UOM__c = 'Sq. Meter',
            Total_Area__c = 100
        );
        insert properties;



        Units__c unit = new Units__c(
            Name = 'Test Unit',
            Status__c = 'Sold',
            Country__c = testCountry.Id,
            Project__c = project.Id,
            Properties__c = properties.Id,
            Batch_Handover_Flag__c = false,
            View__c = 'Palm View',
            Current_Selling_Price__c = 123,
            Unit_Price__c = 123,
            UOM__c = 'Sq. Meter',
            Total_Area__c = 123
        );
        insert unit;

        Unit_Sale__c unitSale = new Unit_Sale__c(Unit__c = unit.Id);
        insert unitSale;

        // Create test data for Receipt__c
        Receipt__c receipt = new Receipt__c(
            Amount__c = 1000.00,
            Distributed_Amount__c = 0.00,
            Cheque_Distributed_Amount__c = 0.00,
            Unit_Sale__c = unitSale.Id,
            Contact__c = testContact.Id,
            Distribute_for_contact__c = 'yes'
        );
        insert receipt;

        // Create test data for Payment_Plan_Item__c
        Payment_Plan_Item__c ppi1 = new Payment_Plan_Item__c(
            Unit_Sale__c = unitSale.Id,
            Actual_Due_Date__c = Date.today(),
            Amount__c = 500.00,
            Amount_Received__c = 0.00,
            Payment_Completed__c = 'No',
            Status__c = 'Invoiced',
            Contact__c = testContact.Id
        );
        insert ppi1;

        Payment_Plan_Item__c ppi2 = new Payment_Plan_Item__c(
            Unit_Sale__c = unitSale.Id,
            Actual_Due_Date__c = Date.today(),
            Amount__c = 750.00,
            Amount_Received__c = 0.00,
            Payment_Completed__c = 'No',
            Status__c = 'Partially Received',
            Contact__c = testContact.Id
        );
        insert ppi2;

        // Call the method and verify results
        List<Payment_Plan_Item__c> result = get_ppis_for_recipt_distribution.methodName(receipt.Id);
        System.assertEquals(2, result.size(), 'The number of Payment_Plan_Item__c records should be 2');
        String receiptId = (String) receipt.Id;
        Receipt__c ReceiptAmount = get_ppis_for_recipt_distribution.getReciptAmount(receiptId);
    }

    // @isTest
    // static void testGetReciptAmount() {
    //     // Create test data for Receipt__c
    //     Receipt__c receipt = new Receipt__c(
    //         Amount__c = 1000.00,
    //         Distributed_Amount__c = 0.00,
    //         Cheque_Distributed_Amount__c = 0.00
    //     );
    //     insert receipt;

    //     // Call the getReciptAmount method and verify results
    //     Receipt__c result = get_ppis_for_recipt_distribution.getReciptAmount(receipt.Id);
    //     System.assertEquals(1000.00, result.Amount__c, 'The Amount__c should be 1000.00');
    // }
}