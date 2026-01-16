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
private class OfferDetailsTest {

    @isTest
    static void testOfferDetailsConstructor() {
        // Create test data
        Project__c testProject = new Project__c(Name = 'Test Project');
        insert testProject;
		Tax_Code__c TaxCode = new Tax_Code__c(Name = 'Test Tax Code');
        insert TaxCode;
        Project__c Project = new Project__c(Name = 'Test Project');
        insert Project;
        Properties__c property = new Properties__c(Name = 'Test Property',Project__c = Project.Id);
        insert property;
		Units__c testUnit1 = new Units__c(
            Name = 'Test Unit',
            Type__c = 'Shop',
            Bedrooms__c = 2,
            Unit_Price__c = 100000.00,
            Properties__c = property.Id,
            Project__c = Project.Id,
            View__c = 'Palm View',
            Total_Area__c = 150.00,
            Floor__c = 3,
            Furnishing_Status__c = 'Furnished',
            UOM__c = 'Sq. Meter',
            Tax_Code__c = TaxCode.Id
            // Add other required fields
        );
        Contact testContact = new Contact(LastName = 'TestContact');
        insert testContact;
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
        Offer__c testOffer = new Offer__c(
            Unit__c = testUnit1.Id,
            Contact__c = testContact.Id,Sale_through__c=  'Direct',Stages__c='New',Customer_Type__c = 'Corporate'
        );
        insert testOffer;

        // Set up the StandardController with the testOffer
        ApexPages.StandardController controller = new ApexPages.StandardController(testOffer);

        // Instantiate the OfferDetails class
        OfferDetails offerDetailsController = new OfferDetails(controller);

        // Perform assertions
        System.assertEquals(testOffer.Id, offerDetailsController.offer.Id, 'Offer should be initialized');
        // System.assertEquals(testUnit1.Id, offerDetailsController.unitDetails[0].Id, 'Unit details should be populated');
        // System.assertEquals(testProject.Id, offerDetailsController.projectDetails[0].Id, 'Project details should be populated');
        System.assertEquals(testContact.Id, offerDetailsController.relatedContact.Id, 'Related contact should be populated');
        // Add more assertions as needed for other fields and conditions
    }
}