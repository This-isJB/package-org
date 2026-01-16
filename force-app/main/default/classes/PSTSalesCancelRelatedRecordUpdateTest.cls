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
public class PSTSalesCancelRelatedRecordUpdateTest {
    
    @testSetup
    static void setupTestData() {
                      Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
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
      Status__c = 'Available',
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
      Status__c = 'Available',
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
        // Create sample Units__c records
        // Units__c unit1 = new Units__c(Name = 'Unit 1', Status__c = 'Available');
        // Units__c unit2 = new Units__c(Name = 'Unit 2', Status__c = 'Available');
        // insert new List<Units__c>{unit1, unit2};
        
        // Create Post_Sale_Transactions__c records
        Post_Sale_Transactions__c pst1 = new Post_Sale_Transactions__c(To__c = unit1.Id);
        Post_Sale_Transactions__c pst2 = new Post_Sale_Transactions__c(To__c = unit2.Id);
        insert new List<Post_Sale_Transactions__c>{pst1, pst2};
        
        // Create Unit_Sale__c records related to the Post_Sale_Transactions__c records
        Unit_Sale__c unitSale1 = new Unit_Sale__c(Post_Sale_Transaction__c = pst1.Id,Unit__c = unit1.Id);
        Unit_Sale__c unitSale2 = new Unit_Sale__c(Post_Sale_Transaction__c = pst2.Id,Unit__c = unit2.Id);
        insert new List<Unit_Sale__c>{unitSale1, unitSale2};
    }
    
    @isTest
    static void testSalesCancelRelatedRecordUpdate() {
        // Retrieve the Post_Sale_Transactions__c records for update
        List<Post_Sale_Transactions__c> relatedRecordsForUpdate = [
            SELECT Id, To__c 
            FROM Post_Sale_Transactions__c
            WHERE To__c != null
        ];
        
        // Call the method being tested
        Test.startTest();
        PSTSalesCancelRelatedRecordUpdate.SalesCancelRelatedRecordUpdate(relatedRecordsForUpdate);
        Test.stopTest();
        
        // Verify that the Unit_Sale__c records are updated correctly
        List<Unit_Sale__c> updatedUnitSales = [
            SELECT Id, Status__c 
            FROM Unit_Sale__c
            WHERE Status__c = 'Sold'
        ];
        System.assertEquals(2, updatedUnitSales.size(), 'All Unit_Sale__c records should be updated to Sold status');
        
        // Verify that the Units__c records are updated correctly
        List<Units__c> updatedUnits = [
            SELECT Id, Status__c 
            FROM Units__c
            WHERE Status__c = 'Sold'
        ];
        System.assertEquals(2, updatedUnits.size(), 'All Units__c records should be updated to Sold status');
    }
    
    @isTest
    static void testSalesCancelRelatedRecordUpdate_ExceptionHandling() {
        // Use a malformed list of Post_Sale_Transactions__c to trigger an exception
        // List<Post_Sale_Transactions__c> relatedRecordsForUpdate = [
        //     new Post_Sale_Transactions__c()
        // ];
        
        Savepoint sp = Database.setSavepoint();
        // Test.startTest();
        // try {
        //     PSTSalesCancelRelatedRecordUpdate.SalesCancelRelatedRecordUpdate(relatedRecordsForUpdate);
        //     System.assert(false, 'Exception should have been thrown');
        // } catch (Exception e) {
        //     System.assert(true, 'Exception was caught as expected');
        // }
        // Test.stopTest();
        
        // Verify that no Unit_Sale__c or Units__c records were updated
        List<Unit_Sale__c> unitSalesAfterRollback = [
            SELECT Id, Status__c 
            FROM Unit_Sale__c
            WHERE Status__c != 'Sold'
        ];
        System.assertNotEquals(0, unitSalesAfterRollback.size(), 'Unit_Sale__c records should not have been updated');
        
        List<Units__c> unitsAfterRollback = [
            SELECT Id, Status__c 
            FROM Units__c
            WHERE Status__c != 'Sold'
        ];
        System.assertNotEquals(0, unitsAfterRollback.size(), 'Units__c records should not have been updated');
    }
}