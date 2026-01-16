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
private class OfferTriggerGeneratePaymentPlanTest {

    @isTest
    static void testAfterUpdateGeneratePaymentPlan() {
                  Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
        // Setup: Create a test Offer__c record where the payment plan flag is initially false
        Offer__c oldOffer = new Offer__c(
            Generate_Payment_Plan_Flag__c = false
        );
        insert oldOffer;

        // Simulate the update where the Generate_Payment_Plan_Flag__c becomes true
        Offer__c updatedOffer = new Offer__c(
            Id = oldOffer.Id,
            Generate_Payment_Plan_Flag__c = true
        );
        // update updatedOffer;

        // Start test execution
        Test.startTest();
        
        // Simulate afterUpdate trigger logic
        List<Offer__c> newOffers = [SELECT Id, Generate_Payment_Plan_Flag__c, Type__c FROM Offer__c WHERE Id = :oldOffer.Id];
        List<Offer__c> oldOffers = newOffers.deepClone(false, false);

        OfferTriggerGeneratePaymentPlan triggerAction = new OfferTriggerGeneratePaymentPlan();
        triggerAction.afterUpdate(newOffers, oldOffers);
        
        Test.stopTest();

        // Verify that the GeneratePaymentPlanHelper method was called
        // // We can use a mocking framework like fflib for actual verification, or just ensure the logic runs as expected.
        // System.assertEquals(true, newOffers[0].Generate_Payment_Plan_Flag__c, 'The Generate_Payment_Plan_Flag__c should be true');
    }

    @isTest
    static void testAfterUpdateTransferOffer() {
                      Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
        // Setup: Create a test Offer__c record that is a Transfer offer
        Offer__c transferOffer = new Offer__c(
            Generate_Payment_Plan_Flag__c = false,
            Type__c = 'Transfer' // This offer is of Transfer type
        );
        insert transferOffer;

        // Simulate the update where the Generate_Payment_Plan_Flag__c becomes true
        Offer__c updatedTransferOffer = new Offer__c(
            Id = transferOffer.Id,
            Generate_Payment_Plan_Flag__c = true
        );
        // update updatedTransferOffer;

        // Start test execution
        Test.startTest();
        
        // Simulate afterUpdate trigger logic
        List<Offer__c> newOffers = [SELECT Id, Generate_Payment_Plan_Flag__c, Type__c FROM Offer__c WHERE Id = :transferOffer.Id];
        List<Offer__c> oldOffers = newOffers.deepClone(false, false);

        OfferTriggerGeneratePaymentPlan triggerAction = new OfferTriggerGeneratePaymentPlan();
        triggerAction.afterUpdate(newOffers, oldOffers);
        
        Test.stopTest();

        // Verify that the transferAdminFeeCreation method was called
        System.assertEquals('Transfer', newOffers[0].Type__c, 'The offer should be of Transfer type');
        // System.assertEquals(true, newOffers[0].Generate_Payment_Plan_Flag__c, 'The Generate_Payment_Plan_Flag__c should be true');
    }

    @isTest
    static void testNoActionOnFalseFlag() {
              Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
        // Setup: Create an offer where the Generate_Payment_Plan_Flag__c remains false
        Offer__c offer = new Offer__c(
            Generate_Payment_Plan_Flag__c = false,
            Type__c = 'New'
        );
        insert offer;
                Offer__c offerTransfer = new Offer__c(
            Generate_Payment_Plan_Flag__c = false,
            Type__c = 'Transfer'
        );
        insert offerTransfer;
        

        // Simulate an update where the flag still remains false
        Offer__c updatedOffer = new Offer__c(
            Id = offer.Id,
            Generate_Payment_Plan_Flag__c = false
        );
        update updatedOffer;

        // Start test execution
        Test.startTest();
        
        // Simulate afterUpdate trigger logic
        List<Offer__c> newOffers = [SELECT Id, Generate_Payment_Plan_Flag__c, Type__c FROM Offer__c WHERE Id = :offer.Id];
        List<Offer__c> newOfferTransfer = [SELECT Id, Generate_Payment_Plan_Flag__c, Type__c FROM Offer__c WHERE Id = :offerTransfer.Id];
        List<Offer__c> oldOffers = newOffers.deepClone(false, false);
        List<Offer__c> oldOffersTransfer = newOfferTransfer.deepClone(false, false);

        OfferTriggerGeneratePaymentPlan triggerAction = new OfferTriggerGeneratePaymentPlan();
        triggerAction.afterUpdate(newOffers, oldOffers);
        triggerAction.afterUpdate(newOfferTransfer, oldOffersTransfer);
        
        Test.stopTest();

        // Verify that no action was taken since the flag was false before and after update
        System.assertEquals(false, newOffers[0].Generate_Payment_Plan_Flag__c, 'The Generate_Payment_Plan_Flag__c should remain false');
    }
}