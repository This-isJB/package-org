/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : Nisha Tony
 * @group              : 
 * @last modified on   : 08-28-2024
 * @last modified by   : Nisha Tony
 * @last modification  : 
**/
public with sharing class ExecuteBatchesForBatchCommunication {
    public static void executeBatchJobs(
        Set<Id> batchCommIdsToProcessPPI,
        Set<Id> batchCommIdsToProcessUnitSales,
        Set<Id> batchCommsToUpdate,
        Set<Id> batchCommIdsToProcessBulkNotify,
        Set<Id> batchCommIdsToProcessBulkNotifyUs
    ) {
        system.debug('Inside ExecuteBatchesForBatchCommunication');
        system.debug('batchCommIdsToProcessPPI'+batchCommIdsToProcessPPI);
        system.debug('batchCommIdsToProcessUnitSales'+batchCommIdsToProcessUnitSales);
        system.debug('batchCommsToUpdate'+batchCommsToUpdate);
        system.debug('batchCommIdsToProcessBulkNotify'+batchCommIdsToProcessBulkNotify);
        system.debug('batchCommIdsToProcessBulkNotifyUs'+batchCommIdsToProcessBulkNotifyUs);


        // Initialize sets if they are null
        if (batchCommIdsToProcessPPI == null) {
            batchCommIdsToProcessPPI = new Set<Id>();
        }
        if (batchCommIdsToProcessUnitSales == null) {
            batchCommIdsToProcessUnitSales = new Set<Id>();
        }
        if (batchCommsToUpdate == null) {
            batchCommsToUpdate = new Set<Id>();
        }
        if (batchCommIdsToProcessBulkNotify == null) {
            batchCommIdsToProcessBulkNotify = new Set<Id>();
        }
        if (batchCommIdsToProcessBulkNotifyUs == null) {
            batchCommIdsToProcessBulkNotifyUs = new Set<Id>();
        }
        // Now proceed with batch execution
        if (!batchCommIdsToProcessPPI.isEmpty()) {
            system.debug('Inside ExecuteBatches batchCommunicationNoticeBatch,'+batchCommIdsToProcessPPI);
            Database.executeBatch(
                new batchCommunicationNoticeBatch(batchCommIdsToProcessPPI)
            );
        }

        if (!batchCommIdsToProcessUnitSales.isEmpty()) {
            system.debug('Inside ExecuteBatches batchCommunicationNoticeUnitSaleBatch,'+batchCommIdsToProcessUnitSales);
            Database.executeBatch(
                new batchCommunicationNoticeUnitSaleBatch(batchCommIdsToProcessUnitSales)
            );
        }

        if (!batchCommIdsToProcessBulkNotify.isEmpty()) {
            system.debug('Inside ExecuteBatches batchCommunicationBulkNotification,'+batchCommIdsToProcessBulkNotify);
            Database.executeBatch(
                new batchCommunicationBulkNotification(batchCommIdsToProcessBulkNotify)
            );
        }

        if (!batchCommIdsToProcessBulkNotifyUs.isEmpty()) {
            system.debug('Inside ExecuteBatches batchCommunicationBulkNotificationUS,'+batchCommIdsToProcessBulkNotifyUs);
            Database.executeBatch(
                new batchCommunicationBulkNotificationUS(batchCommIdsToProcessBulkNotifyUs)
            );
        }
    }
}