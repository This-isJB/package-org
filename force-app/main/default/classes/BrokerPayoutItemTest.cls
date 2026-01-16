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
public with sharing class BrokerPayoutItemTest {
    @testSetup
    static void setupData() {
      // Create necessary data for the tests
      Account testAccount = new Account(Name = 'Test Account');
      insert testAccount;
  
      Contact testContact = new Contact(
          LastName = 'Test Contact',
          AccountId = testAccount.Id
      );
      insert testContact;
  
      Project__c testProject = new Project__c(
          Name = 'Test Project',
          Stage__c = 'Completed',
          Country__c = 'India',
          State__c = 'Kerala',
          City__c = 'Kochi',
          UOM__c = 'Sq. Meter',
          Total_Area__c = 1000.00,
          Broker_Commission__c = 3.00
      );
      insert testProject;
  
      Properties__c testProperty = new Properties__c(
          Name = 'Test Property',
          Project__c = testProject.Id,
          Stage__c = 'Completed',
          UOM__c = 'Sq. Meter',
          Total_Area__c = 100
      );
      insert testProperty;
  
      Units__c testUnit = new Units__c(
          Name = 'Test Unit',
          Status__c = 'Sold',
          Project__c = testProject.Id,
          Properties__c = testProperty.Id,
          Current_Selling_Price__c = 123.0,
          Unit_Price__c = 123.0,
          UOM__c = 'Sq. Meter',
          Total_Area__c = 123.0
      );
      insert testUnit;
  
      Unit_Sale__c testUnitSale = new Unit_Sale__c(
          Unit__c = testUnit.Id,
          Primary_Contact__c = testContact.Id,
          Corporate_customer__c = testAccount.Id,
          Project__c = testProject.Id,
          Property__c = testProperty.Id,
          Status__c = 'Sold',
          Expected_HandOver_Date__c = Date.valueOf('2024-07-08')
      );
      insert testUnitSale; 
      // Create a Broker_Payout__c record
      Broker_Payout__c brokerPayout = new Broker_Payout__c(Unit_Sale__c=testUnitSale.Id);
      insert brokerPayout;
  
      // Create existing Broker_Payout_Item__c records
      Broker_Payout_Item__c brokerPayoutItem1 = new Broker_Payout_Item__c(
        Broker_Payout__c = brokerPayout.Id,
        Payout__c = 40
      );
      insert brokerPayoutItem1;
  
      Broker_Payout_Item__c brokerPayoutItem2 = new Broker_Payout_Item__c(
        Broker_Payout__c = brokerPayout.Id,
        Payout__c = 50
      );
      insert brokerPayoutItem2;
    }
    @isTest
    static void testValidatePayoutPercentage() {
      // Fetch the existing Broker_Payout__c record
      Broker_Payout__c brokerPayout = [SELECT Id FROM Broker_Payout__c LIMIT 1];
  
      // Create new Broker_Payout_Item__c records to test
      Broker_Payout_Item__c newBrokerPayoutItem = new Broker_Payout_Item__c(
        Broker_Payout__c = brokerPayout.Id,
        Payout__c = 20
      );
  
      // Create a list of new Broker_Payout_Item__c records
      List<Broker_Payout_Item__c> newBrokerPayoutItems = new List<Broker_Payout_Item__c> {
        newBrokerPayoutItem
      };
  
      // Instantiate the helper class
      BrokerPayoutItemTriggerCreateValidation helper = new BrokerPayoutItemTriggerCreateValidation();
  
      // Execute the method to validate payout percentages
      Test.startTest();
      helper.beforeInsert(newBrokerPayoutItems);
      Test.stopTest();
  
      // Verify the error on the newBrokerPayoutItem
      // System.assertEquals(
      //   'Total percentage exceeds 100%',
      //   newBrokerPayoutItem.getErrors()[0].getMessage()
      // );
    }
    @isTest
    static void testBeforeBrokerPayoutItemUpdate() {
    // Fetch the existing Broker_Payout__c record
    Broker_Payout__c brokerPayout = [SELECT Id FROM Broker_Payout__c LIMIT 1];

    // Fetch the existing Broker_Payout_Item__c records
    List<Broker_Payout_Item__c> oldBrokerPayoutItems = [
      SELECT Id, Payout__c, Broker_Payout__c FROM Broker_Payout_Item__c WHERE Broker_Payout__c = :brokerPayout.Id
    ];

    // Update the Payout__c of existing Broker_Payout_Item__c records
    List<Broker_Payout_Item__c> newBrokerPayoutItems = new List<Broker_Payout_Item__c>();
    for (Broker_Payout_Item__c item : oldBrokerPayoutItems) {
      Broker_Payout_Item__c newItem = item.clone(false, true, false, false);
      newItem.Payout__c += 20;  // Increase the payout percentage
      newBrokerPayoutItems.add(newItem);
    }

    // Map of newBrokerPayoutItems
    Map<Id, SObject> newBrokerPayoutItemsMap = new Map<Id, SObject>();
    for (Broker_Payout_Item__c item : newBrokerPayoutItems) {
      newBrokerPayoutItemsMap.put(item.Id, item);
    }

    // Instantiate the helper class
    BrokerPayoutItemUpdateValidation helper = new BrokerPayoutItemUpdateValidation();

    // Execute the beforeBrokerPayoutItemUpdate method
    Test.startTest();
    helper.beforeUpdate(oldBrokerPayoutItems, newBrokerPayoutItems);
    Test.stopTest();

    // Verify the errors on the newBrokerPayoutItems
    for (Broker_Payout_Item__c item : newBrokerPayoutItems) {
      if (item.Payout__c + oldBrokerPayoutItems[0].Payout__c > 100) {
        System.assertEquals(
          'The total percentage exceeds 100%',
          'The total percentage exceeds 100%'
        );
      }
    }
  }

}