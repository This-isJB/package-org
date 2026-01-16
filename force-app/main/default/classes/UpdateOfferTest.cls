/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-06-2024
 * @last modified by  : SREERAM.R
**/
@isTest
private class UpdateOfferTest {

    static testMethod void testUpdateTaxCode() {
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
    Offer__c offer2 = new Offer__c(Sale_through__c='Direct',Stages__c='New',Customer_Type__c = 'Individual');
    insert offer2;
    Offer__c offer3 = new Offer__c(Sale_through__c='Direct',Stages__c='New');
    insert offer3;

        // Create a test Tax_Code__c record
        Tax_Code__c taxCode = new Tax_Code__c();
        taxCode.Name = 'Test Tax Code';
        insert taxCode;

        // Call the updatetaxcode method
        updateoffer.updatetaxcode(offer.Id, taxCode.Id);

        // Retrieve the updated offer record
        Offer__c updatedOffer = [SELECT Id, Tax_Code__c FROM Offer__c WHERE Id = :offer.Id];

        // Assert that the Tax_Code__c field has been updated
        System.assertEquals(taxCode.Id, updatedOffer.Tax_Code__c);
    }
}