/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : 
 * @last modified on   : 10-07-2024
 * @last modified by   : SREERAM.R
 * @last modification  : 
**/
public with sharing class PSTRemovalOfJointOwnerHelper {

  public static void removalOfJointOwner(
    List<Post_Sale_Transactions__c> jointOwnerPstApproved,
    List<Id> jointOwnerPstApprovedId,
    Set<Id> unitSaleIds
  ) {
    system.debug('Inside postSaleTransactionTriggerHelper.removalOfJointOwner');
    list<Joint_Owner__c> jointOwnersForUpdate = new List<Joint_Owner__c>();
    list<Unit_Sale__c> unitSalesForUpdate = new List<Unit_Sale__c>();
    list<Joint_Owner__c> jointOwners = [
      SELECT Id, Post_Sale_Transaction__c, Post_Sale_Transaction__r.Unit_Sale__c
      FROM Joint_Owner__c
      WHERE Post_Sale_Transaction__c IN :jointOwnerPstApprovedId
    ];
    if (jointOwners != null && jointOwners.size() != 0) {
      for (Joint_Owner__c jointOwner : jointOwners) {
        jointOwner.Unit_Sale__c = null;
        jointOwnersForUpdate.add(jointOwner);
      }
      list<Joint_Owner__c> jointOwnersUnitSale = [
        SELECT Id, Post_Sale_Transaction__c, Unit_Sale__c
        FROM Joint_Owner__c
        WHERE Unit_Sale__c IN :unitSaleIds
      ];
      map<id, id> jointOwnerUnitSaleMap = new Map<id, id>();
      for (Joint_Owner__c jointOwner : jointOwners) {
        jointOwnerUnitSaleMap.put(jointOwner.Id, jointOwner.Unit_Sale__c);
      }
      for (Joint_Owner__c jointOwner : jointOwnersUnitSale) {
        if (!jointOwnerUnitSaleMap.containsKey(jointOwner.Id)) {
          unitSaleIds.remove(jointOwner.Unit_Sale__c);
        }
      }
      for (Id unitSaleId : unitSaleIds) {
        Unit_Sale__c unitSale = new Unit_Sale__c();
        unitSale.Id = unitSaleId;
        unitSale.Joint_ownership__c = 'No';
        unitSalesForUpdate.add(unitSale);
      }
      SavePoint sp = Database.setSavePoint();
      try {
        update unitSalesForUpdate;
        update jointOwnersForUpdate;
      }catch (Exception e) {
        system.debug('Exception : ' + e.getMessage());
        Database.rollback(sp);
        throw e;
      }
    }
  }
}