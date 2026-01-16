@IsTest
public class OfferTriggerDocumentTest {
    @IsTest
    static void testDocumentsMethod() {
        // Create test data
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Contact testContact = new Contact(
            LastName = 'Test Contact',
            AccountId = testAccount.Id
        );
        insert testContact;

        // Create a Document Master
        Document_Master__c docMaster1 = new Document_Master__c(
            Name = 'Offer Doc Master',
            Status__c = 'Document Not Uploaded'
            );
        insert docMaster1;

        // Create an Event Master
        Event_Master__c eventMaster1 = new Event_Master__c(
            Name = 'Offer Event Master',
            Object__c = 'Offer__c',
            Document_Master__c = docMaster1.Id,
            Required__c = true
        );
        insert eventMaster1;
        // Create an Event Master
        Event_Master__c eventMaster2 = new Event_Master__c(
            Name = 'Offer Event Master2',
            Object__c = 'Offer__c',
            Document_Master__c = docMaster1.Id,
            Required__c = true,
            Condition__c = 'Customer_Type__c=Individual'
        );
        insert eventMaster2;

        

        // Start test
        Test.startTest();
        // Create an Offer record
        Offer__c testOffer = new Offer__c(
            Account__c = testAccount.Id,
            Contact__c = testContact.Id,
            Customer_Type__c = 'Individual'
        );
        insert testOffer;
        List<Offer__c> offers = [SELECT Id FROM Offer__c];
        OfferTriggerDocument offerTrigger = new OfferTriggerDocument();
        offerTrigger.afterInsert(offers);
        Test.stopTest();

        // Validate Document__c records
        List<Document__c> docs = [
            SELECT Id, Offer__c, Document_Master__c, Status__c
            FROM Document__c
            WHERE Offer__c = :testOffer.Id
        ];
        System.assertEquals(2, docs.size(), 'One Document__c record should have been created');
    }
}