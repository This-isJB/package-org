/**
 * @module            : Real_Estate_Module
 * @description       : Apex class used to fetch cheques related to receipt
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : Cheque Creation
 * @last modified on  : 06-11-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class GetChequesChequeCreation {
  /**
   * @description Get receipt details and payment plan items to be distributed
   * @param recordId receipt id
   * @return cheques cheques to be distributed
   */
  @AuraEnabled(cacheable=true)
  public static List<Cheque__c> getRelatedCheques(String recordId) {
      List<Cheque__c> cheques = [
        SELECT
          Id,
          Amount__c,
          Bank__c,
          Cheque_Date__c,
          Cheque_Number__c,
          Name,
          Status__c,
          Receipt__c
        FROM Cheque__c
        WHERE Receipt__c = :recordId
        WITH USER_MODE
      ];
      return cheques;
  }
}