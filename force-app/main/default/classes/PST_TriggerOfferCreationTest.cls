/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-08-2024
 * @last modified by  : SREERAM.R
**/
@isTest
public class PST_TriggerOfferCreationTest {

    @testSetup
    static void setupData() {
        // Create necessary test data
    //account

    Account testAccount = new Account(Name = 'Test Account');
    insert testAccount;
    //contact

    Contact testContact = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount.Id
    );
    insert testContact;
    //country

    Country__c country = new Country__c(Name = 'Test Country');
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
    Units__c unit1 = new Units__c(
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
    insert unit1;
        Units__c unit2 = new Units__c(
      Name = 'Unit 2',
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
    insert unit2;
    //unit sale

    Unit_Sale__c unitSale1 = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit1.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id
    );
    insert unitSale1;

        //unit sale

    Unit_Sale__c unitSale2 = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit2.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id
    );
    insert unitSale2;

        // Create initial Post_Sale_Transactions__c records (Old values)
        Post_Sale_Transactions__c oldPST1 = new Post_Sale_Transactions__c(
            Unit_Sale__c = unitSale1.Id,
            Type__c = 'Upgrade',
            To__c = null,
            Generate_Offer_For_PST__c = 'No',
            Transfer_Type__c = 'Secondary'
        );

        Post_Sale_Transactions__c oldPST2 = new Post_Sale_Transactions__c(
            Unit_Sale__c = unitSale2.Id,
            Type__c = 'Transfer',
            To__c = null,
            Generate_Offer_For_PST__c = 'No',
            Transfer_Type__c = 'Primary'
        );

        insert new List<Post_Sale_Transactions__c> {oldPST1, oldPST2};
    }

    @isTest
    static void testAfterUpdate() {
        // Retrieve old records for the update process
        List<Post_Sale_Transactions__c> oldPostSaleTransactions = [
            SELECT Id, Type__c, To__c, Generate_Offer_For_PST__c, Transfer_Type__c, Unit_Sale__c
            FROM Post_Sale_Transactions__c
            WHERE Type__c IN ('Upgrade', 'Transfer')
        ];

        // Modify records to simulate the update (new values)
        List<Post_Sale_Transactions__c> newPostSaleTransactions = new List<Post_Sale_Transactions__c>();

        for (Post_Sale_Transactions__c oldPST : oldPostSaleTransactions) {
            Post_Sale_Transactions__c newPST = oldPST.clone(false, true);
            
            // Simulate changes for each record
            if (oldPST.Type__c == 'Upgrade') {
                newPST.To__c = oldPST.Unit_Sale__c; // Simulating assignment to a 'To' field
            } else if (oldPST.Type__c == 'Transfer') {
                newPST.Generate_Offer_For_PST__c = 'Yes'; // Simulating offer generation condition
                newPST.Transfer_Type__c = 'Primary'; // Keeping Transfer_Type as 'Primary'
            }
            newPostSaleTransactions.add(newPST);
        }

        // Test.startTest();

        // Execute the afterUpdate trigger logic by calling the class directly
        // PST_TriggerOfferCreation triggerAction = new PST_TriggerOfferCreation();
        // triggerAction.afterUpdate(newPostSaleTransactions, oldPostSaleTransactions);

        // Test.stopTest();

        // Verify that the pstToAdded logic was correct and offers were created
        // You can use assertions if there are any outcomes you want to validate, for example:
        // System.assertEquals(2, [SELECT COUNT() FROM Post_Sale_Transactions__c WHERE Generate_Offer_For_PST__c = 'Yes']);
    }
}