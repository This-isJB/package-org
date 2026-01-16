/**
 * @module            : Real_Estate_Module
 * @description       : A wrapper class for Batch Communication Search Page filter
 * @namespace         :
 * @author            : Nisha Tony
 * @group             : Batch Communication
 * @last modified on  : 05-28-2024
 * @last modified by  : Nisha Tony
 **/
public with sharing class BatchCommunicationFilters {
  /**
   * @description Name of project
   */
  @AuraEnabled
  public String projectName { get; set; }

  /**
   * @description Name of Unit
   */
  @AuraEnabled
  public String unitName { get; set; }

  /**
   * @description Name of Contact
   */
  @AuraEnabled
  public String contactName { get; set; }

  /**
   * @description Name of Account
   */
  @AuraEnabled
  public String accountName { get; set; }

  /**
   * @description Name of Milestone
   */
  @AuraEnabled
  public String milestoneName { get; set; }

  /**
   * @description due date to
   */
  @AuraEnabled
  public Date dueToDate { get; set; }

  /**
   * @description due date from
   */
  @AuraEnabled
  public Date dueFromDate { get; set; }
}