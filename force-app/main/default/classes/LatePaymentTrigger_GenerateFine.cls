/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 08-27-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class LatePaymentTrigger_GenerateFine implements TriggerAction.AfterUpdate {
  public void afterUpdate(
    List<Late_Payment_Fee_Batch_Generation__c> newLateFeeBatches,
    List<Late_Payment_Fee_Batch_Generation__c> oldLateFeeBatches
  ) {
    Map<ID, Late_Payment_Fee_Batch_Generation__c> oldLateFeeBatchesMap = new Map<ID, Late_Payment_Fee_Batch_Generation__c>();
    for (Late_Payment_Fee_Batch_Generation__c lpf : oldLateFeeBatches) {
      oldLateFeeBatchesMap.put(lpf.Id, lpf);
    }
    SObject LatePaymentFeeBatchOldVar = new Late_Payment_Fee_Batch_Generation__c();
    Set<Id> latePaymentBatchesUpdatedStartIds = new Set<Id>();
    for (
      Late_Payment_Fee_Batch_Generation__c newLateFeeBatch : newLateFeeBatches
    ) {
      LatePaymentFeeBatchOldVar = oldLateFeeBatchesMap.get(newLateFeeBatch.Id);
      if (
        newLateFeeBatch.Start_Late_payment_Batch_Flag__c == true &&
        LatePaymentFeeBatchOldVar.get('Start_Late_payment_Batch_Flag__c') !=
        true
      ) {
        latePaymentBatchesUpdatedStartIds.add(newLateFeeBatch.Id);
      }
    }
    system.debug(latePaymentBatchesUpdatedStartIds);
    if (
      latePaymentBatchesUpdatedStartIds != null &&
      latePaymentBatchesUpdatedStartIds.size() > 0
    ) {
      system.debug(latePaymentBatchesUpdatedStartIds);
      Database.executeBatch(
        new batchLateFee(latePaymentBatchesUpdatedStartIds)
      );
      List<Payment_Plan_Item__c> complexLatePayment = [
        SELECT Id, Late_Payment_Fee_Batch_Generation__c, Status__c
        FROM Payment_Plan_Item__c
        WHERE
          Late_Payment_Fee_Batch_Generation__c IN :latePaymentBatchesUpdatedStartIds
          AND ((Status__c = 'Received'
          AND Single_Settlement__c != TRUE)
          OR Status__c = 'Partially Received')
      ];
      Set<Id> complexLPFPPIIds = new Set<Id>();
      for (Payment_Plan_Item__c ppi : complexLatePayment) {
        complexLPFPPIIds.add(ppi.Id);
      }
      if (complexLPFPPIIds != null && complexLPFPPIIds.size() > 0) {
        Database.executeBatch(new batchLateFeeComplex(complexLPFPPIIds));
      }
    }
  }
}