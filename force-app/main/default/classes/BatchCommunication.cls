/**
 * @module            : Real_Estate_Module
 * @description       : An apex class to get project,units,contacts,accounts,milestones,ppis and unitsale based on dynamic query and finally updating the batch
 *                        communication record, and its related unit sale and ppi
 * @namespace         :
 * @author            : Nisha Tony
 * @group             : BATCH COMMUNICATION
 * @last modified on  : 27-06-2024
 * @last modified by  : Nisha Tony
 **/
public with sharing class BatchCommunication {
  /**
   * @description To get Projects for search filter
   * @return projects return projects
   */
  @AuraEnabled(cacheable=true)
  public static List<Project__c> getprojects() {
    List<Project__c> projects = new List<Project__c>();
      projects = [
        SELECT Name
        FROM Project__c
        WITH USER_MODE
        ORDER BY Name ASC
      ];
    
    return projects;
  }

  /**
   * @description To get Units for search filter
   * @return units return units
   */
  @AuraEnabled(cacheable=true)
  public static List<Units__c> getunits() {
    List<Units__c> units = new List<Units__c>();
      units = [
        SELECT Name
        FROM Units__c
        WITH USER_MODE
      ];
    
    return units;
  }

  /**
   * @description To get Contacts for search filter
   * @return contacts return contacts
   */
  @AuraEnabled(cacheable=true)
  public static List<Contact> getcontacts() {
    List<Contact> contacts = new List<Contact>();
    try {
      contacts = [
        SELECT Name
        FROM Contact
        WHERE Status__c = 'Active Customer' OR Status__c = 'Approved'
        WITH USER_MODE
        ORDER BY Name ASC
      ];
    } catch (Exception e) {
      throw e;
    }
    return contacts;
  }

  /**
   * @description To get Accounts for search filter
   * @return accounts return accounts
   */
  @AuraEnabled(cacheable=true)
  public static List<Account> getaccounts() {
    List<Account> accounts = new List<Account>();
    try {
      accounts = [
        SELECT Name
        FROM Account
        WHERE Status__c = 'Active' OR Status__c = 'Approved'
        WITH USER_MODE
        ORDER BY Name ASC
      ];
    } catch (Exception e) {
      throw e;
    }
    return accounts;
  }

  /**
   * @description To get Milestones for search filter
   * @return milestones return milestones
   */
  @AuraEnabled(cacheable=true)
  public static List<Milestone__c> getmilestones() {
    List<Milestone__c> milestones = new List<Milestone__c>();
      milestones = [
        SELECT Name
        FROM Milestone__c
        WITH USER_MODE
        ORDER BY Name ASC
      ];
   
    return milestones;
  }

  
  /**
   * @description A method to update selected payment plan items with batch communication record
   * @param varBACId Record ID of current batch Communication record
   * @param recordIds record Id s of ppi s to be updated
   */
  //
  @AuraEnabled
  public static void updatePaymentPlanRecords(
    String varBACId,
    List<Id> recordIds
  ) {
    List<Payment_Plan_Item__c> paymentPlansToUpdate = [
      SELECT Id
      FROM Payment_Plan_Item__c
      WHERE Id IN :recordIds
      WITH USER_MODE
    ];
    for (Payment_Plan_Item__c plan : paymentPlansToUpdate) {
      plan.Batch_Communication__c = varBACId;
    }
    update paymentPlansToUpdate;
    // Update the Batch Communication record's Added Units checkbox field
    Batch_Communication__c batchComm = [
      SELECT Id, Added_Items__c
      FROM Batch_Communication__c
      WHERE Id = :varBACId
      WITH USER_MODE
      LIMIT 1
    ];
    if (batchComm != null) {
      batchComm.Added_Items__c = true;
      update batchComm;
    }
  }
  /**
   * @description A method to update selected unit sale records with batch communication record
   * @param varBACId Record ID of current batch Communication record
   * @param recordIds record Id s of unit sales s to be updated
   */
  @AuraEnabled
  public static void updateUnitSaleRecords(
    String varBACId,
    List<Id> recordIds
  ) {
    List<Unit_Sale__c> unitSalesToUpdate = [
      SELECT Id
      FROM Unit_Sale__c
      WHERE Id IN :recordIds
      WITH USER_MODE
    ];
    for (Unit_Sale__c sale : unitSalesToUpdate) {
      sale.Batch_Communication__c = varBACId;
    }
    update unitSalesToUpdate;
  }
  /**
   * @description A method to update added items check box for the visibility of submit for approval button
   * @param varBACId Record ID of current batch Communication record
   */
  //
  @AuraEnabled
  public static void updateAddedItemsCheckbox(Id recordId) {
    try {
      Batch_Communication__c batchComm = [
        SELECT Id, Added_Items__c
        FROM Batch_Communication__c
        WHERE Id = :recordId
        WITH USER_MODE
        LIMIT 1
      ];
      batchComm.Added_Items__c = true;
      update batchComm;
    } catch (Exception e) {
      throw new AuraHandledException(e.getMessage());
    }
  }
}