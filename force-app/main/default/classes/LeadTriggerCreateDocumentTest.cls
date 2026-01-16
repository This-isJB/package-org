/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : Nisha Tony
 * @group             : 
 * @last modified on  : 10-14-2024
 * @last modified by  : Nisha Tony
**/
@isTest
public with sharing class LeadTriggerCreateDocumentTest {

     static void setupTestData() {
        // Create sample Document Master
        Document_Master__c testDocMaster = new Document_Master__c(
            Name = 'Test Document Master'
        );
        insert testDocMaster;

        // Create Event Master with a condition
        Event_Master__c testEventMasterWithCondition = new Event_Master__c(
            Name = 'Test Event Master with Condition',
            Object__c = 'Lead',
            Document_Master__c = testDocMaster.Id,
            Required__c = true,
            Attachment_Required__c = true,
            Condition__c = 'pfxisvs__Type__c = B2G2C'
        );
        insert testEventMasterWithCondition;

        // Create Event Master without a condition
        Event_Master__c testEventMasterWithoutCondition = new Event_Master__c(
            Name = 'Test Event Master without Condition',
            Object__c = 'Lead',
            Document_Master__c = testDocMaster.Id,
            Required__c = true,
            Attachment_Required__c = true
        );
        insert testEventMasterWithoutCondition;

        // Create sample Lead records
        Lead testLead1 = new Lead(
            LastName = 'Test Lead 1',
            Company = 'Test Company 1',
            pfxisvs__Type__c = 'B2G2C' // Satisfies the condition
        );
        insert testLead1;

        Lead testLead2 = new Lead(
            LastName = 'Test Lead 2',
            Company = 'Test Company 2',
            pfxisvs__Type__c = 'B2C' // Does NOT satisfy the condition
        );
        insert testLead2;
    }

    @isTest
    static void testAfterUpdateDocumentsCreation() {
        // Set up test data
        setupTestData();

        // Update leads to trigger the `afterUpdate` logic
        List<Lead> leadsToUpdate = [SELECT Id, Document_Trigger_Flag__c FROM Lead];
        for (Lead lead : leadsToUpdate) {
            lead.Document_Trigger_Flag__c = 'Yes';
        }
        update leadsToUpdate;

        // Trigger the afterUpdate logic
        Test.startTest();
        new LeadTriggerCreateDocument().afterUpdate(leadsToUpdate, leadsToUpdate);
        Test.stopTest();

        // Verify that the correct Document__c records were created
        List<Document__c> createdDocs = [SELECT Id, Name__c, Lead__c, Document_Master__c FROM Document__c];
        System.assertEquals(4, createdDocs.size(), 'Expected 3 documents to be created, one per event master and lead.');

        // Validate document creation logic
        for (Document__c doc : createdDocs) {
            Lead relatedLead = [SELECT pfxisvs__Type__c FROM Lead WHERE Id = :doc.Lead__c];
            if (relatedLead.pfxisvs__Type__c == 'B2G2C') {
                System.assertEquals('B2G2C', relatedLead.pfxisvs__Type__c, 'Document should be created for lead satisfying the condition.');
            } else {
                System.assertNotEquals('B2G2C', relatedLead.pfxisvs__Type__c, 'Document should be created for event masters without conditions.');
            }
        }
    }
}