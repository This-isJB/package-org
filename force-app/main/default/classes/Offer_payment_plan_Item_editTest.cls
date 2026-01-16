/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : 
 * @last modified on   : 10-08-2024
 * @last modified by   : SREERAM.R
 * @last modification  : 
**/
@isTest
public class Offer_payment_plan_Item_editTest {
  @isTest
  static void getofferpaymentplanitemstest() {
    // Create test data setup, e.g., insert an Offer__c record and related Offer_Payment_Plan_Item__c records.
      Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Condition__c='Sale_through__c = Direct;Stages__c = New',Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
    // Insert offer
    
Offer__c offer = new Offer__c(Sale_through__c=  'Direct',Stages__c='New',Customer_Type__c = 'Corporate');
    insert offer;
    string offerId = offer.Id;
    Offer_Payment_Plan_Item__c offerItem1 = new Offer_Payment_Plan_Item__c(
      Offer__c = offer.Id,
      Name__c = 'Item 1',
      validation__c = true
    );
    Offer_Payment_Plan_Item__c offerItem2 = new Offer_Payment_Plan_Item__c(
      Offer__c = offer.Id,
      Name__c = 'Item 2',
      validation__c = true
    );
    insert new List<Offer_Payment_Plan_Item__c>{ offerItem1, offerItem2 };

    // Call the getofferpaymentplanitems method
    List<Offer_Payment_Plan_Item__c> offerPaymentPlanItems = Offer_payment_plan_Item_edit.getofferpaymentplanitems(
      offerId
    );
  }
  @isTest
  static void testGetOfferPaymentPlanItems() {
    // Create test data setup, e.g., insert an Offer__c record and related Offer_Payment_Plan_Item__c records.
      Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Condition__c='Sale_through__c = Direct;Stages__c = New',Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
    // Insert offer
    
Offer__c offer = new Offer__c(Sale_through__c=  'Direct',Stages__c='New',Customer_Type__c = 'Corporate');
    insert offer;
Offer_Item__c offerItem = new Offer_Item__c(Offer__c=offer.Id,Amount__c=500,Amount_Excluding_Tax__c=500);
        insert offerItem;
                Payment_Item_Master__c LatePPItemPIM = new Payment_Item_Master__c(
            Name__c = 'Late Fees' ,
            Type__c ='Payment Plan Item'
        );
    Offer_Payment_Plan_Item__c offerItem1 = new Offer_Payment_Plan_Item__c(
      Offer__c = offer.Id,
      Name__c = 'Item 1',
          Offer_Item__c = offerItem.Id,
    Payment_Item_Master__c = LatePPItemPIM.Id
    );
    Offer_Payment_Plan_Item__c offerItem2 = new Offer_Payment_Plan_Item__c(
      Offer__c = offer.Id,
      Name__c = 'Item 2',
      Offer_Item__c = offerItem.Id,
    Payment_Item_Master__c = LatePPItemPIM.Id
    );
    insert new List<Offer_Payment_Plan_Item__c>{ offerItem1, offerItem2 };

    // Call the getofferpaymentplanitems method
    List<Offer_Payment_Plan_Item__c> offerPaymentPlanItems = Offer_payment_plan_Item_edit.getofferpaymentplanitems(
      offer.Id
    );
  }

  @isTest
  static void testGetTotalOfferAmount() {
    // Create test data setup, e.g., insert an Offer__c record and an Offer_Payment_Plan_Item__c record with Total_Offer_Amount__c.
      Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Condition__c='Sale_through__c = Direct;Stages__c = New',Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
    // Insert offer
    
Offer__c offer = new Offer__c(Sale_through__c=  'Direct',Stages__c='New',Customer_Type__c = 'Corporate');
    insert offer;

    Offer_Payment_Plan_Item__c offerItem = new Offer_Payment_Plan_Item__c(
      Offer__c = offer.Id,
      validation__c = true
    );
    insert offerItem;

    // Call the getTotalOfferAmount method
    List<Offer_Payment_Plan_Item__c> totalOfferAmount = Offer_payment_plan_Item_edit.getTotalOfferAmount(
      offer.Id
    );
  }

  @isTest
  static void testGetOfferItems() {
          Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Condition__c='Sale_through__c = Direct;Stages__c = New',Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
    // Create test data setup, e.g., insert an Offer__c record and related Offer_Item__c records.
    Offer__c offer = new Offer__c(Sale_through__c=  'Direct',Stages__c='New',Customer_Type__c = 'Corporate');
    insert offer;

    Offer_Item__c offerItem1 = new Offer_Item__c(
      Offer__c = offer.Id
    );
    Offer_Item__c offerItem2 = new Offer_Item__c(
      Offer__c = offer.Id
    );
    insert new List<Offer_Item__c>{ offerItem1, offerItem2 };

    // Call the getOfferItems method
    List<Offer_Item__c> offerItems = Offer_payment_plan_Item_edit.getOfferItems(
      offer.Id
    );

    // Assert the results
    System.assertEquals(2, offerItems.size());
    // Add more specific assertions as needed.
  }

  @isTest
  static void testGetOfferItemsId() {
    // Create test data setup, e.g., insert an Offer__c record and related Offer_Item__c records.
      Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Condition__c='Sale_through__c = Direct;Stages__c = New',Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
    // Insert offer
    
Offer__c offer = new Offer__c(Sale_through__c=  'Direct',Stages__c='New',Customer_Type__c = 'Corporate');
    insert offer;

    Offer_Item__c offerItem1 = new Offer_Item__c(
      Offer__c = offer.Id,
      Name__c = 'Item 1'
    );
    Offer_Item__c offerItem2 = new Offer_Item__c(
      Offer__c = offer.Id,
      Name__c = 'Item 2'
    );
    insert new List<Offer_Item__c>{ offerItem1, offerItem2 };

    // Call the getOfferItemsId method
    List<Offer_Item__c> offerItemsId = Offer_payment_plan_Item_edit.getOfferItemsId(
      offer.Id
    );
    String offerId = (String) offer.Id;
    Offer__c offerReturn = Offer_payment_plan_Item_edit.getOfferDetails(offerId);

    // Assert the results
    System.assertEquals(0, offerItemsId.size());
    // System.assertEquals('Item 1', offerItemsId[0].Name__c);
    // Add more specific assertions as needed.
  }

  @isTest
  static void testGetPaymentPlanItems() {
    // Call the getPaymentPlanItems method
    List<Payment_Item_Master__c> paymentPlanItems = Offer_payment_plan_Item_edit.getPaymentPlanItems();

    // Assert the results
    // Add assertions for the retrieved Payment_Item_Master__c records.
    // Make sure to create test data or compare against known data.
  }

  @isTest
  static void testGetOfferItem() {
    // Call the getOfferItem method
    List<Payment_Item_Master__c> offerItems = Offer_payment_plan_Item_edit.getOfferItem();

    // Assert the results
    // Add assertions for the retrieved Payment_Item_Master__c records.
    // Make sure to create test data or compare against known data.
  }

  // Repeat similar test methods for other @AuraEnabled methods in the class.
}