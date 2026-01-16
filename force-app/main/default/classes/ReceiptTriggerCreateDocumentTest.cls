@IsTest
public class ReceiptTriggerCreateDocumentTest {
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
            Name = 'Receipt Doc Master',
            Status__c = 'Document Not Uploaded'
            );
        insert docMaster1;

        // Create an Event Master
        Event_Master__c eventMaster1 = new Event_Master__c(
            Name = 'Receipt Event Master',
            Object__c = 'Receipt__c',
            Document_Master__c = docMaster1.Id,
            Required__c = true
        );
        insert eventMaster1;
        // Create an Event Master
        Event_Master__c eventMaster2 = new Event_Master__c(
            Name = 'Receipt Event Master2',
            Object__c = 'Receipt__c',
            Document_Master__c = docMaster1.Id,
            Required__c = true,
            Condition__c = 'Mode__c = Direct Debit Form'
        );
        insert eventMaster2;
        
        // Start test
        Test.startTest();
        
        Receipt__c testreceipt = new Receipt__c(
        Contact__c = testContact.Id,
        Account__c = testAccount.Id,
        Mode__c = 'Direct Debit Form',
        Receipt_For__c = 'Apartment Rent',
        Receipt_Voucher_No__c = '4edt'
       );
    	insert testreceipt;
        
        List<Receipt__c> receipts = [SELECT Id,Name,Mode__c FROM Receipt__c];
        ReceiptTriggerCreateDocument receiptTrigger = new ReceiptTriggerCreateDocument();
        receiptTrigger.afterInsert(receipts);
        Test.stopTest();
		// Validate Document__c records
        List<Document__c> docs = [
            SELECT Id, Receipt__c, Document_Master__c, Status__c
            FROM Document__c
            WHERE Receipt__c = :testreceipt.Id
        ];
        System.assertEquals(4, docs.size(), 'One Document__c record should have been created');
    }       

}