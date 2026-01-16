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
public with sharing class PSTAdditionOfJointOwnerHelper {

  public static void additionOfJointOwner(
    List<Post_Sale_Transactions__c> jointOwnerPstApproved,
    List<Id> jointOwnerPstApprovedId,
    Set<Id> unitSaleIds
  ) {
    system.debug(
      'Inside postSaleTransactionTriggerHelper.additionOfJointOwner'
    );
    list<Joint_Owner__c> jointOwnersForUpdate = new List<Joint_Owner__c>();
    list<Unit_Sale__c> unitSalesForUpdate = new List<Unit_Sale__c>();
    list<Joint_Owner__c> jointOwners = [
      SELECT Id, Post_Sale_Transaction__c, Post_Sale_Transaction__r.Unit_Sale__c
      FROM Joint_Owner__c
      WHERE Post_Sale_Transaction__c IN :jointOwnerPstApprovedId
    ];
    if (jointOwners != null && jointOwners.size() != 0) {
      for (Joint_Owner__c jointOwner : jointOwners) {
        jointOwner.Unit_Sale__c = jointOwner.Post_Sale_Transaction__r.Unit_Sale__c;
        jointOwnersForUpdate.add(jointOwner);
      }
      for (Id unitSaleId : unitSaleIds) {
        Unit_Sale__c unitSale = new Unit_Sale__c();
        unitSale.Id = unitSaleId;
        unitSale.Joint_ownership__c = 'Yes';
        unitSalesForUpdate.add(unitSale);
      }
      SavePoint sp = Database.setSavePoint();
      try {
        update jointOwnersForUpdate;
        update unitSalesForUpdate;
      } catch (DmlException e) {
        system.debug('DmlException : ' + e.getMessage());
        Database.rollback(sp);
        throw e;
      } catch (Exception e) {
        system.debug('Exception : ' + e.getMessage());
        Database.rollback(sp);
        throw e;
      }
    }
  }
}