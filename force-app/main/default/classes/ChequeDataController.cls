/**
 * @module             : Real_Estate_Module
 * @description        : Apex class to get cheques for receipt distribution lwc page
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Receipt Distribution
 * @last modified on   : 06-10-2024
 * @last modified by   : SREERAM.R
 **/
public with sharing class ChequeDataController {
  /**
   * @description Get cheques to be distributed under this receipt
   * @param recordId receipt id
   * @return returns related cheques to be distributed
   */
  @AuraEnabled(cacheable=true)
  public static List<Cheque__c> fetchCheque(Id recordId) {
    List<Cheque__c> result = new List<Cheque__c>();
      result = [
        SELECT Id, Name, Cheque_Number__c, Receipt__c
        FROM Cheque__c
        WHERE
          Receipt__c = :recordId
          AND Status__c NOT IN ('Canceled', 'Bounced', 'Withdrawn', 'Cleared')
        WITH USER_MODE
      ];
    return result;
  }

  /**
   * @description Get cheque being distributed
   * @param recordId cheque id
   * @return returns cheque being distributed
   */
  @AuraEnabled(cacheable=true)
  public static Cheque__c getCheque(Id recordId) {
    List<Cheque__c> cheques = new List<Cheque__c>();
      cheques = [
        SELECT
          Id,
          Amount__c,
          Cheque_Amount_Distributed__c,
          Pending_Cheque_Amount__c
        FROM Cheque__c
        WHERE Id = :recordId
        WITH USER_MODE
      ];
      if (!cheques.isEmpty()) {
        return cheques[0];
      }
    return null;
  }
}