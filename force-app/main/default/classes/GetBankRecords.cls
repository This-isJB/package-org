/**
 * @module            : Real_Estate_Module
 * @description       : Apex class used to fetch banks
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : Cheque Creation
 * @last modified on  : 05-23-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class GetBankRecords {
  /**
   * @description method to get bank records
   * @return banks returns all banks
   */
  @AuraEnabled(cacheable=true)
  public static List<Account> getbanks() {
    List<Account> banks = new List<Account>();
    try {
      banks = [
        SELECT Id, Name
        FROM Account
        WHERE Type = 'Bank'
        WITH USER_MODE
      ];
    } catch (Exception e) {
      System.debug(LoggingLevel.ERROR, 'Exception: ' + e.getMessage());
    }
    return banks;
  }
}