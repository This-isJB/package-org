/**
 * @module            : Real_Estate_Module
 * @description       : An apex class for Batch Communication Unit Search Page filter
 * @namespace         :
 * @author            : Nisha Tony
 * @group             : Batch Communication
 * @last modified on  : 27-06-2024
 * @last modified by  : Nisha Tony
 **/
public with sharing class BatchCommunicationUnitSaleSearch {
    /**
   * @description get the wrapper class
   * @return BatchCommunicationFilters returns filter class
   */
  @AuraEnabled(cacheable=true)
  public static BatchCommunicationFilters getFilterValues() {
    return new BatchCommunicationFilters();
  }
  /**
   * @description A method for updating query to fetch ppi dynamically based on the filter selected
   * @param filters  filters encapsulated in a wrapper class
   * @return ppiList return payment plan items
   */
  @AuraEnabled(cacheable=true)
  public static List<Unit_Sale__c> getunitSaleforBatchCommunication(
    BatchCommunicationFilters filters
  ) {
    List<Unit_Sale__c> unitSaleList = new List<Unit_Sale__c>();
    String projectTypeFilter = '%' + filters.projectName + '%';
    String unitFilter = '%' + filters.unitName + '%';
    String contactFilter = '%' + filters.contactName + '%';
    String accountFilter = '%' + filters.accountName + '%';
    String milestoneFilter = '%' + filters.milestoneName + '%';
    Date dueFrom = filters.dueFromDate;
    Date dueTo = filters.dueToDate;
    try {
      String query =
      'SELECT Id,Contact_Name_fml__c,Account_Name__c,Status__c,Project_Name_fml__c,Property_Name_fml__c,Unit_Name_fml__c,Unit_Price_after_Discount__c,Expected_HandOver_Date__c,Name FROM Unit_Sale__c WHERE (Status__c = \'Reserved\' OR Status__c = \'Sold\')';
      if (filters.projectName != null) {
        query += ' AND Project_Name_fml__c LIKE :projectTypeFilter';
      }
      if (filters.unitName != null) {
        query += ' AND Unit_Name_fml__c LIKE :unitFilter';
      }
      if (filters.contactName != null) {
        query += ' AND Contact_Name_fml__c LIKE :contactFilter';
      }
      if (filters.accountName != null) {
        query += ' AND Account_Name__c LIKE :accountFilter';
      }
      if (filters.dueFromDate != null && filters.dueToDate != null) {
        query += ' AND Expected_HandOver_Date__c >= :dueFrom AND Expected_HandOver_Date__c <= :dueTo';
      }
      if (filters.dueFromDate != null && filters.dueToDate == null) {
        query += ' AND Expected_HandOver_Date__c >= :dueFrom';
      }
      if (filters.dueFromDate == null && filters.dueToDate != null) {
        query += ' AND Expected_HandOver_Date__c <= :dueTo';
      }
      query += ' ORDER BY Name ASC NULLS LAST';

      unitSaleList = Database.query(query);
    } catch (Exception e) {
      System.debug('An exception occurred: ' + e.getMessage());
    }
    return unitSaleList;
  }
}