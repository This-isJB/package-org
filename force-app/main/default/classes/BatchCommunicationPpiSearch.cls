/**
 * @module            : Real_Estate_Module
 * @description       : An apex class for Batch Communication PPI Search Page filter
 * @namespace         :
 * @author            : Nisha Tony
 * @group             : Batch Communication
 * @last modified on  : 27-06-2024
 * @last modified by  : Nisha Tony
 **/
public with sharing class BatchCommunicationPpiSearch {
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
  public static List<Payment_Plan_Item__c> getppiforBatchCommunication(
    BatchCommunicationFilters filters
  ) {
    List<Payment_Plan_Item__c> ppiList = new List<Payment_Plan_Item__c>();
    String projectTypeFilter = '%' + filters.projectName + '%';
    String unitFilter = '%' + filters.unitName + '%';
    String contactFilter = '%' + filters.contactName + '%';
    String accountFilter = '%' + filters.accountName + '%';
    String milestoneFilter = '%' + filters.milestoneName + '%';
    Date dueFrom = filters.dueFromDate;
    Date dueTo = filters.dueToDate;
    try {
      String query =
        'SELECT Id, Amount__c, Properties__r.Name, milestone_name_fml__c, Account_Name_fml__c, ' +
        'Contact_Name_fml__c, Property_Name__c, Project_Name_fml__c, Status__c, Unit_name__c, Name, ' +
        'Actual_Due_Date__c, Pending_Amount__c, Contact__r.Name, Customer_Account__r.Name, ' +
        'Milestone__r.Name, Project__r.Name, Units__r.Name FROM Payment_Plan_Item__c ' +
        'WHERE Pending_Amount__c > 0 AND Status__c != \'Cancelled\'';
      if (filters.projectName != null) {
        query += ' AND Project_Name_fml__c LIKE :projectTypeFilter';
      }
      if (filters.unitName != null) {
        query += ' AND Unit_name__c LIKE :unitFilter';
      }
      if (filters.contactName != null) {
        query += ' AND Contact_Name_fml__c LIKE :contactFilter';
      }
      if (filters.accountName != null) {
        query += ' AND Account_Name_fml__c LIKE :accountFilter';
      }
      if (filters.milestoneName != null) {
        query += ' AND milestone_name_fml__c LIKE :milestoneFilter';
      }
      if (filters.dueFromDate != null && filters.dueToDate != null) {
        query += ' AND Actual_Due_Date__c >= :dueFrom AND Actual_Due_Date__c <= :dueTo';
      }
      if (filters.dueFromDate != null && filters.dueToDate == null) {
        query += ' AND Actual_Due_Date__c >= :dueFrom';
      }
      if (filters.dueFromDate == null && filters.dueToDate != null) {
        query += ' AND Actual_Due_Date__c <= :dueTo';
      }
    
    
      query += ' ORDER BY Name ASC NULLS LAST';

      ppiList = Database.query(query);
    } catch (Exception e) {
      System.debug('An exception occurred: ' + e.getMessage());
    }
    return ppiList;
  }
}