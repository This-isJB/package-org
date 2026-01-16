/**
 * @module            : Real_Estate_Module
 * @description       : Create document when offer is created
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : Offer Trigger
 * @last modified on  : 07-08-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class CreateOfferDocument {
    /*
    public static void createDocument(List<Offer__c> newOffers){
        List<Document__c> docs = new List<Document__c>();
        
        Document_Master__c idDocumentMaster = [
            SELECT Id
            FROM Document_Master__c
            WHERE Name = 'Identity Proof'
            WITH USER_MODE
            LIMIT 1
        ];
        
        Document_Master__c raDocumentMaster = [
            SELECT Id
            FROM Document_Master__c
            WHERE Name = 'Signed Reservation Agreement'
            WITH USER_MODE
            LIMIT 1
        ];
        
        Document_Master__c tradeLicenceDocumentMaster = [
            SELECT Id
            FROM Document_Master__c
            WHERE Name = 'Trade License'
            WITH USER_MODE
            LIMIT 1
        ];

        if (idDocumentMaster == null) {
            System.debug('Document Master for "Identity Proof" not found.');
        }
        
        if (raDocumentMaster == null) {
            System.debug('Document Master for "Signed Reservation Agreement" not found.');
        }
        
        if (tradeLicenceDocumentMaster == null) {
            System.debug('Document Master for "Trade License" not found.');
        }


        for (Offer__c offer : newOffers) {

            if (offer.Customer_Type__c == 'Corporate') {
                if (raDocumentMaster != null) {
                    Document__c doc1 = new Document__c(
                        Offer__c = offer.Id,
                        Document_Master__c = raDocumentMaster.Id,
                        Document_Type__c = 'Offer Document',
                        Is_Customer_Related__c = 'Yes',
                        Name__c = 'Reservation Agreement',
                        Status__c = 'Document Not Uploaded'
                    );
                    docs.add(doc1);
                }

                if (tradeLicenceDocumentMaster != null) {
                    Document__c doc2 = new Document__c(
                        Offer__c = offer.Id,
                        Document_Master__c = tradeLicenceDocumentMaster.Id,
                        Document_Type__c = 'Offer Document',
                        Is_Customer_Related__c = 'Yes',
                        Name__c = 'Trade License',
                        Status__c = 'Document Not Uploaded'
                    );
                    docs.add(doc2);
                }
            }

            if (offer.Customer_Type__c == 'Individual') {
                if (raDocumentMaster != null) {
                    Document__c doc1 = new Document__c(
                        Offer__c = offer.Id,
                        Document_Master__c = raDocumentMaster.Id,
                        Document_Type__c = 'Offer Document',
                        Is_Customer_Related__c = 'Yes',
                        Name__c = 'Reservation Agreement',
                        Status__c = 'Document Not Uploaded'
                    );
                    docs.add(doc1);
                }

                if (idDocumentMaster != null) {
                    Document__c doc2 = new Document__c(
                        Offer__c = offer.Id,
                        Document_Master__c = idDocumentMaster.Id,
                        Document_Type__c = 'Offer Document',
                        Is_Customer_Related__c = 'Yes',
                        Name__c = 'ID',
                        Status__c = 'Document Not Uploaded'
                    );
                    docs.add(doc2);
                }
            }
        }

        if (!docs.isEmpty()) {
            try {
                database.insert(docs, AccessLevel.USER_MODE);
            } catch (Exception e) {
                System.debug('An exception occurred during insert: ' + e.getMessage());
            }
        } else {
            System.debug('No documents to insert.');
        }
    }
*/
}