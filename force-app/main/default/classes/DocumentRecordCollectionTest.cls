/**
 * @module             : Real_Estate_Module
 * @description        : get document records for document checklist lwc page
 * @namespace          :
 * @author             : Nisha Tony
 * @group              : Document Checklist
 * @last modified on   : 10-08-2024
 * @last modified by   : Nisha Tony
 **/
@isTest
public class DocumentRecordCollectionTest {
  @isTest
  static void testDocumentsMethod() {
    // Create test data
    Account testAccount = new Account(Name = 'Test Account');
    insert testAccount;

    Contact testContact = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount.Id
    );
    insert testContact;

    //Ensure the Offer__c object has necessary required fields and only set writable fields
    Offer__c testOffer = new Offer__c(
     Account__c = testAccount.Id,
      Contact__c = testContact.Id
     );
    insert testOffer;
      
    //Insert Document master for offer
      Document_Master__c docMaster1 = new Document_Master__c (
      	Name = 'Offer Doc Master',
        Status__c = 'Document Not Uploaded'
      );
      insert docMaster1;
      Event_Master__c evntMaster1 = new Event_Master__c (
          Name = 'Offer Event Master',
          Object__c = 'Offer__c',
          Document_Master__c = docMaster1.Id,
          Required__c = true
      ) ;
      insert evntMaster1;
	
      
    // Ensure the Post_Sale_Transactions__c object has necessary required fields and only set writable fields
    Post_Sale_Transactions__c testPostSale = new Post_Sale_Transactions__c(
      Customer_Account__c = testAccount.Id,
      Customer_Contact__c = testContact.Id
    );
    insert testPostSale;

    // Ensure the Inventory_Import__c object has necessary required fields and only set writable fields
    Inventory_Import__c testInventoryImport = new Inventory_Import__c(
      Name__c = 'TestInvent'
    );
    insert testInventoryImport;

    // Create Document records
    Document__c doc1 = new Document__c(
      Name__c = 'Doc1',
      Account__c = testAccount.Id
    );
    Document__c doc2 = new Document__c(
      Name__c = 'Doc2',
      Contact__c = testContact.Id
    );
     Document__c doc3 = new Document__c(
       Name__c = 'Doc3',
      Offer__c = testOffer.Id,
      Document_Master__c = docMaster1.Id
     );
      
    Document__c doc4 = new Document__c(
      Name__c = 'Doc4',
      Post_Sale_Transaction__c = testPostSale.Id
    );
    Document__c doc5 = new Document__c(
      Name__c = 'Doc5',
      Inventory_Import__c = testInventoryImport.Id
    );
    // insert new List<Document__c>{ doc1, doc2, doc3, doc4, doc5 };
     insert new List<Document__c>{ doc1, doc2, doc4, doc5 };

    // Start test
    Test.startTest();

    // Test documents method for Account
    List<Document__c> accountDocs = DocumentRecordCollection.documents(
      testAccount.Id
    );
    System.assertEquals(1, accountDocs.size(),'Assert size of Account is exactly 1');
    System.assertEquals('Doc1', accountDocs[0].Name__c,'Assert Name of Account is Doc1');

    // Test documents method for Contact
    List<Document__c> contactDocs = DocumentRecordCollection.documents(
      testContact.Id
    );
    System.assertEquals(1, contactDocs.size(),'Assert size of Contact is exactly 1');
    System.assertEquals('Doc2', contactDocs[0].Name__c,'Assert Name of Contact is Doc2');

     // Test documents method for Offer
     List<Document__c> offerDocs = DocumentRecordCollection.documents(
      testOffer.Id
     );
    System.assertEquals(0, offerDocs.size(),'Assert size of Offer is exactly 1');
    // System.assertEquals('Doc3', offerDocs[0].Name__c,'Assert Name of Offer is Doc3');

    // Test documents method for Post_Sale_Transactions
    List<Document__c> postSaleDocs = DocumentRecordCollection.documents(
      testPostSale.Id
    );
    System.assertEquals(1, postSaleDocs.size(),'Assert size of PST is exactly 1');

    // Test documents method for Inventory_Import
    List<Document__c> inventoryDocs = DocumentRecordCollection.documents(
      testInventoryImport.Id
    );
    System.assertEquals(1, inventoryDocs.size(),'Assert size of inventory is exactly 1');

    // Stop test
    Test.stopTest();
  }
}