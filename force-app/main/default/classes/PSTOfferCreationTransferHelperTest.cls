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
public class PSTOfferCreationTransferHelperTest {

    @testSetup
    static void setupTestData() {
        // Create Unit_Sale__c records
        // List<Unit_Sale__c> unitSales = new List<Unit_Sale__c>();
        // for (Integer i = 0; i < 2; i++) {
        //     Unit_Sale__c unitSale = new Unit_Sale__c(
        //         Payment_Plan_Template__c = 'TestTemplate' + i,
        //         Sale_Through__c = 'Online'
        //     );
        //     unitSales.add(unitSale);
        // }
        // insert unitSales;

        // Create Post_Sale_Transactions__c records
        // List<Post_Sale_Transactions__c> pstRecords = new List<Post_Sale_Transactions__c>();
        // for (Integer i = 0; i < 2; i++) {
        //     Post_Sale_Transactions__c pst = new Post_Sale_Transactions__c(
        //         Unit_Sale__c = unitSales[i].Id,
        //         Type__c = i == 0 ? 'Downgrade' : 'Upgrade',
        //         Customer_Account__c = null,
        //         Customer_Contact__c = 'TestContact' + i,
        //         To__c = 'TestUnit' + i
        //     );
        //     pstRecords.add(pst);
        // }
        // insert pstRecords;

        // Create a Country__c record
        Country__c country = new Country__c(Name = 'United States');
        insert country;
    }

    @isTest
    static void testOfferCreationForTransfer() {
        // // Create new Post_Sale_Transactions__c record for 'Transfer' type
        // Unit_Sale__c unitSale = [SELECT Id FROM Unit_Sale__c LIMIT 1];
        // Post_Sale_Transactions__c transferPST = new Post_Sale_Transactions__c(
        //     Unit_Sale__c = unitSale.Id,
        //     Type__c = 'Transfer',
        //     Transfer_To_Contact__c = 'TestTransferContact',
        //     From__c = 'TestFromUnit',
        //     Transfer_To_Account__c = 'TestTransferAccount'
        // );
        // insert transferPST;

        // // Prepare the data for the offerCreation method
        // List<Post_Sale_Transactions__c> pstToAdded = [SELECT Id, Unit_Sale__c, Type__c, Transfer_To_Contact__c, From__c, Transfer_To_Account__c FROM Post_Sale_Transactions__c WHERE Id = :transferPST.Id];
        // List<Id> pstToAddedId = new List<Id>{transferPST.Id};
        // Set<Id> pstToAddedUnitSaleIds = new Set<Id>{transferPST.Unit_Sale__c};
        // Set<Id> unitToIds = new Set<Id>();

        // // Call the method
        // Test.startTest();
        // PSTOfferCreationHelper.offerCreation(pstToAdded, pstToAddedId, pstToAddedUnitSaleIds, unitToIds);
        // Test.stopTest();

        // // Verify that an offer was created for 'Transfer'
        // Offer__c offer = [SELECT Id, Type__c, Status__c, Transaction_Type__c, Payment_Plan_Template__c, Contact__c, Unit__c, Account__c FROM Offer__c WHERE Type__c = 'Transfer' LIMIT 1];
        // System.assertNotEquals(null, offer, 'Expected an offer to be created for Transfer.');
        // System.assertEquals('Transfer', offer.Type__c, 'Expected offer type to be Transfer.');
        // System.assertEquals('New', offer.Status__c, 'Expected offer status to be New.');
        // System.assertEquals('Sales', offer.Transaction_Type__c, 'Expected transaction type to be Sales.');
        // System.assertEquals(unitSale.Payment_Plan_Template__c, offer.Payment_Plan_Template__c, 'Expected the Payment Plan Template to match the Unit Sale.');
        // System.assertEquals(transferPST.Transfer_To_Contact__c, offer.Contact__c, 'Expected the contact to be set correctly.');
        // System.assertEquals(transferPST.From__c, offer.Unit__c, 'Expected the unit to match the From__c field.');
        // System.assertEquals(transferPST.Transfer_To_Account__c, offer.Account__c, 'Expected the account to be set correctly.');

        // // Verify that Post_Sale_Transactions__c was updated with Generate_offer_time_pst__c
        // Post_Sale_Transactions__c updatedPST = [SELECT Generate_offer_time_pst__c FROM Post_Sale_Transactions__c WHERE Id = :transferPST.Id];
        // System.assertNotEquals(null, updatedPST.Generate_offer_time_pst__c, 'Expected the Generate_offer_time_pst__c field to be updated.');
    }
}