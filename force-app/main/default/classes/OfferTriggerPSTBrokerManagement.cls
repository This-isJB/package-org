/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-22-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class OfferTriggerPSTBrokerManagement implements TriggerAction.AfterInsert{
    public void afterInsert(List<Offer__c> newOffers) {
    system.debug('Inside offerTriggerHelper.pstOfferBrokerManagement');
    
    List<String> newOfferIds = new List<String>();
    

    //Initialize pstOfferMap to map PST IDs to new offer IDs and pstBrokerMap to map PST IDs to a list of broker account and broker contact Ids 
    Map<Id, Id> pstOfferMap = new Map<Id, Id>();
    Map<Id, List<Id>> pstBrokerMap = new Map<Id, List<Id>>();
    

    Set<Id> pstIds = new Set<Id>();
    for (Offer__c offer : newOffers) {
        if (offer.Post_Sale_Transaction__c != null) {
            pstIds.add(offer.Post_Sale_Transaction__c);
            pstOfferMap.put(offer.Post_Sale_Transaction__c, offer.Id); // Map PST to new offer
            newOfferIds.add(offer.Id); // Collect new offer IDs
        }
    }


    // Fetch PST records related to the provided pstIds
    List<Post_Sale_Transactions__c> pstRecords = [
        SELECT Id, Name, Type__c, 
          Unit_Sale__r.Id, Unit_Sale__r.Payment_Plan_Template__c, Unit_Sale__r.Sale_Through__c
        FROM Post_Sale_Transactions__c
        WHERE Id IN :pstIds
          AND Type__c IN ('Upgrade', 'Downgrade')
        WITH USER_MODE
    ];

   
    // Fetch Unit Sales related to the provided Unit Sale IDs

    // Collect all Unit_Sale__c IDs
    Set<Id> unitSaleIds = new Set<Id>();
    for (Post_Sale_Transactions__c pstRecord : pstRecords) {
        if (pstRecord.Unit_Sale__c != null) {
            unitSaleIds.add(pstRecord.Unit_Sale__c);
        }
    }

    
    // Fetch related Broker_Contact__c, Broker_Accounts__c, and Joint_Owner__c
    List<Broker_Contact__c> brokerContacts = [
        SELECT Id, Name, Unit_Sale__c, Offer__c,Contact__c
        FROM Broker_Contact__c
        WHERE Unit_Sale__c IN :unitSaleIds
        WITH USER_MODE
    ];

    List<Broker_Accounts__c> brokerAccounts = [
        SELECT Id, Name, Unit_Sale__c, Offer__c,Account__c
        FROM Broker_Accounts__c
        WHERE Unit_Sale__c IN :unitSaleIds
        WITH USER_MODE
    ];

    List<Joint_Owner__c> jointOwners = [
        SELECT Id, Name, Unit_Sale__c, Offer__c,Customer_Name__c,Company_Name__c,Customer_Type__c
        FROM Joint_Owner__c
        WHERE Unit_Sale__c IN :unitSaleIds
        WITH USER_MODE
    ];
      
    // Initialize maps for PST to broker account and contact
    /*(Key: The Unit_Sale__c ID (representing the unit sale).
      Value: A list of IDs of Broker_Contact__c or Broker_Accounts__c records associated with that Unit_Sale__c.)
      */
    Map<Id, List<Id>> pstToBrokerAccounts = new Map<Id, List<Id>>();
    Map<Id, List<Id>> pstToBrokerContacts = new Map<Id, List<Id>>();
    Map<Id, List<Id>> pstToJointOwners = new Map<Id, List<Id>>();

    // Process broker contacts
    for (Broker_Contact__c brokerContact : brokerContacts) {
      //checks if the Unit_Sale__c ID (which is a reference to the unit sale associated with this broker contact) is already a key in the pstToBrokerContacts map.
      if (!pstToBrokerContacts.containsKey(brokerContact.Unit_Sale__c)) {
        //Add Key if the Unit_Sale__c ID is not already in the map 
          pstToBrokerContacts.put(brokerContact.Unit_Sale__c, new List<Id>());
      }
      //Id of the current Broker_Contact__c record is added to the list of IDs in the map for the corresponding Unit_Sale__c
      pstToBrokerContacts.get(brokerContact.Unit_Sale__c).add(brokerContact.Id);
  }

  // Process broker accounts
  for (Broker_Accounts__c brokerAccount : brokerAccounts) {
    //checks if the Unit_Sale__c ID (which is a reference to the unit sale associated with this broker Account) is already a key in the pstToAccounts map.
      if (!pstToBrokerAccounts.containsKey(brokerAccount.Unit_Sale__c)) {
        //Add Key if the Unit_Sale__c ID is not already in the map 
          pstToBrokerAccounts.put(brokerAccount.Unit_Sale__c, new List<Id>());
      }
      //Id of the current Broker_Account__c record is added to the list of IDs in the map for the corresponding Unit_Sale__c
      pstToBrokerAccounts.get(brokerAccount.Unit_Sale__c).add(brokerAccount.Id);
  }
  // Process Joint Owners
  for (Joint_Owner__c jointOwner : jointOwners) {
    //checks if the Unit_Sale__c ID (which is a reference to the unit sale associated with this Joint Owner) is already a key in the pstToJointOwners map.
      if (!pstToJointOwners.containsKey(jointOwner.Unit_Sale__c)) {
        //Add Key if the Unit_Sale__c ID is not already in the map 
        pstToJointOwners.put(jointOwner.Unit_Sale__c, new List<Id>());
      }
      //Id of the current Joint_Owner__c record is added to the list of IDs in the map for the corresponding Unit_Sale__c
      pstToJointOwners.get(jointOwner.Unit_Sale__c).add(jointOwner.Id);
  }


    // Update pstBrokerMap with broker contacts and accounts(to populate the pstBrokerMap with mappings between Post_Sale_Transactions__c (PST) IDs and the IDs of related broker contacts and broker accounts)
    for (Post_Sale_Transactions__c pstRecord : pstRecords) {
      // relatedIds to store IDs of related broker contacts and broker accounts.
      List<Id> relatedIds = new List<Id>();
        //checks if the pstToBrokerAccounts map contains an entry for the Unit_Sale__c ID associated with the current pstRecord
      if (pstToBrokerAccounts.containsKey(pstRecord.Unit_Sale__c)) {
        //broker account IDs associated with that Unit_Sale__c ID are added to the relatedIds list.
          relatedIds.addAll(pstToBrokerAccounts.get(pstRecord.Unit_Sale__c));
      }
      if (pstToBrokerContacts.containsKey(pstRecord.Unit_Sale__c)) {
          //broker contact IDs associated with that Unit_Sale__c ID are added to the relatedIds list.
          relatedIds.addAll(pstToBrokerContacts.get(pstRecord.Unit_Sale__c));
      }
      if (pstToJointOwners.containsKey(pstRecord.Unit_Sale__c)) {
        //Joint owner IDs associated with that Unit_Sale__c ID are added to the relatedIds list.
        relatedIds.addAll(pstToJointOwners.get(pstRecord.Unit_Sale__c));
    }
      pstBrokerMap.put(pstRecord.Id, relatedIds);
  }

    // Lists to collect new broker accounts and contacts to insert
    List<Broker_Accounts__c> newBrokerAccounts = new List<Broker_Accounts__c>();
    List<Broker_Contact__c> newBrokerContacts = new List<Broker_Contact__c>();
    List<Joint_Owner__c> newJointOwners = new List<Joint_Owner__c>();
    List<Offer__c> updatedOffers = new List<Offer__c>();

    Set<Id> updatedOfferIds = new Set<Id>();

    //Find matching Post_Sale_Transactions__c (PST) IDs in both pstOfferMap and pstBrokerMap
    for (Id pstId : pstIds) {
      if (pstOfferMap.containsKey(pstId) && pstBrokerMap.containsKey(pstId)) {
          //If the pstId is found in both maps, the corresponding new offer ID is retrieved from pstOfferMap
          Id newOfferId = pstOfferMap.get(pstId);
          //list of broker contact and broker account IDs associated with the current pstId is retrieved from pstBrokerMap
          List<Id> brokerIds = pstBrokerMap.get(pstId);

          // Add related broker accounts to update list

          //For each brokerAccount,checks if the brokerAccount.Id is in the brokerIds list.
          for (Broker_Accounts__c brokerAccount : brokerAccounts) {
              if (brokerIds.contains(brokerAccount.Id)) {
                  //Offer__c field of the brokerContact is set to the newOfferId
                  Broker_Accounts__c newBrokerAccount = new Broker_Accounts__c();
                  newBrokerAccount.Account__c = brokerAccount.Account__c;
                  newBrokerAccount.Offer__c = newOfferId;
                  newBrokerAccounts.add(newBrokerAccount);
              }
          }

          // Add related broker contacts to update list

          for (Broker_Contact__c brokerContact : brokerContacts) {
              if (brokerIds.contains(brokerContact.Id)) {
                  ////Offer__c field of the brokerAccount is set to the newOfferId
                  Broker_Contact__c newBrokerContact = new Broker_Contact__c();
                  newBrokerContact.Contact__c = brokerContact.Contact__c;
                  newBrokerContact.Offer__c = newOfferId;
                  newBrokerContacts.add(newBrokerContact);
              }
          }
          // Add related Joint Owners to update list

          for (Joint_Owner__c jointOwner : jointOwners) {
            if (brokerIds.contains(jointOwner.Id)) {
                ////Offer__c field of the joint owner is set to the newOfferId
                Joint_Owner__c newJointOwner = new Joint_Owner__c();
                newJointOwner.Customer_Name__c = jointOwner.Customer_Name__c;
                newJointOwner.Company_Name__c = jointOwner.Company_Name__c;
                newJointOwner.Customer_Type__c = jointOwner.Customer_Type__c;
                newJointOwner.Offer__c = newOfferId;
                newJointOwners.add(newJointOwner);

               // Update Offer__c record with Joint_Ownership__c = 'Yes' only if it hasn't been updated yet
               if (!updatedOfferIds.contains(newOfferId)) {
                Offer__c offerToUpdate = new Offer__c(Id = newOfferId, Joint_Ownership__c = 'Yes');
                updatedOffers.add(offerToUpdate);
                updatedOfferIds.add(newOfferId);
              }
            }
          }
      }
  }
    // Insert the new broker accounts and contacts
    if (!newBrokerAccounts.isEmpty()) {
      insert newBrokerAccounts;
    }

    if (!newBrokerContacts.isEmpty()) {
      insert newBrokerContacts;
    }

    if (!newJointOwners.isEmpty()) {
      insert newJointOwners;
    }

    // Update the offers with Joint_Ownership__c set to 'Yes'
    if (!updatedOffers.isEmpty()) {
        update updatedOffers;
    }

  }
}