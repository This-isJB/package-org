/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : Nisha Tony
 * @group             : 
 * @last modified on  : 10-08-2024
 * @last modified by  : Nisha Tony
**/
@isTest
public with sharing class OfferPPI_TriggerPercentageUpdateTest {
    @isTest
    Static Void OfferPPI_TriggerPercentageUpdateTest() {
                                    Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
        //offer
        Offer__c offer = new Offer__c();
        insert offer;
        string offerId = offer.Id;

        // Create an Offer Item
        Offer_Item__c offerItem1 = new Offer_Item__c(
            Offer__c = offer.Id,
            Name__c = 'Apartment Price',
            Amount_Excluding_Tax__c = 1000.00,
            Amount__c = 1100.00,
            Tax_Value__c = 100.00,
            Distributed_Amount__c = 0.00
        );
        insert offerItem1;

         // Create Offer Payment Plan Items
         Offer_Payment_Plan_Item__c offerPPI1 = new Offer_Payment_Plan_Item__c(
            Offer__c = offer.Id,
            Name__c = 'Installment 1',
            Validation__c = true,
            Offer_Item__c = offerItem1.Id,
            Amount_Excl_Tax__c = 500.00,
            Percentage__c = 50
          //  Percentage_Formula__c = 'Some Formula'
        );

        Offer_Payment_Plan_Item__c offerPPI2 = new Offer_Payment_Plan_Item__c(
            Offer__c = offer.Id,
            Name__c = 'Installment 2',
            Validation__c = true,
            Offer_Item__c = offerItem1.Id,
            Amount_Excl_Tax__c = 500.00,
            Percentage__c = 50
          //  Percentage_Formula__c = 'Some Formula'
        );

        insert new List<Offer_Payment_Plan_Item__c>{ offerPPI1, offerPPI2 };
        
         // Simulate an update on Offer_Payment_Plan_Item__c with percentage change
         Test.startTest();
         offerPPI1.Percentage__c = 80;
         update offerPPI1;
         Test.stopTest();
 
         // Assert that the Offer_Item__c's Distributed Amount has been updated correctly
         offerItem1 = [SELECT Distributed_Amount__c FROM Offer_Item__c WHERE Id = :offerItem1.Id];
         System.assertEquals(offerItem1.Distributed_Amount__c, 880.00, 'Distributed Amount should be updated based on percentage difference.');

    }
}