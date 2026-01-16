/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : Nisha Tony
 * @group             : 
 * @last modified on  : 08-30-2024
 * @last modified by  : Nisha Tony
**/
global class  BatchPaymentReminderForNotice implements Database.Batchable<SObject> {
    global Set<Id> noticeIds;
    // List to store Notice__c records to update after batch processing
   // global List<Notice__c> noticesToUpdate = new List<Notice__c>();

    private Set<Id> noticeIdsToUpdate = new Set<Id>(); // Member variable to track Notice__c record IDs
    
    global BatchPaymentReminderForNotice(Set<Id> ids) {
        noticeIds = ids;
    } 

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT Id, Payment_Plan_Item__c, Reminder_Type__c, Type__c, Unit_Sale__c
                FROM Notice__c
                WHERE Id IN :noticeIds
            ]
        );
    }

    global void execute(Database.BatchableContext BC, List<Notice__c> noticeList) {
        List<Payment_Reminder__c> paymentRemindersToCreate = new List<Payment_Reminder__c>();

        // Query Payment Reminder Master record
        List<Payment_Reminder_Master__c> payRemMastersPPI = [
            SELECT Id, Reminder_For__c, Name
            FROM Payment_Reminder_Master__c
            WHERE Reminder_For__c = 'Payment Reminder'
            LIMIT 1
        ];

        if (!payRemMastersPPI.isEmpty()) {
            Payment_Reminder_Master__c payRemMasterPPI = payRemMastersPPI[0];

            // Query Payment Master Item records
            List<Payment_Reminder_Master_Item__c> payRemMasterItemsPPI = [
                SELECT
                    Id,
                    Days__c,
                    Notification_Type__c,
                    Order__c,
                    Name,
                    Payment_Reminder_Master__c
                FROM Payment_Reminder_Master_Item__c
                WHERE Payment_Reminder_Master__c = :payRemMasterPPI.Id
            ];

            if (!payRemMasterItemsPPI.isEmpty()) {
                // Iterate over each Notice record and generate Payment Reminders
                for (Notice__c notice : noticeList) {
                    for (Payment_Reminder_Master_Item__c item : payRemMasterItemsPPI) {
                        // Create a new Payment Reminder record
                        Payment_Reminder__c paymentReminder = new Payment_Reminder__c();
                        paymentReminder.Days__c = item.Days__c;
                        paymentReminder.Notice__c = notice.Id;
                        paymentReminder.Notification_Type__c = item.Notification_Type__c;
                        paymentReminder.Order__c = item.Order__c;
                        paymentReminder.Payment_Plan_Item__c = notice.Payment_Plan_Item__c;
                        paymentReminder.Type__c = notice.Reminder_Type__c;
                        paymentReminder.Reminder_For__c = notice.Type__c;
                        paymentReminder.Unit_Sale__c = notice.Unit_Sale__c;
                        
                        // Debug statement to see the values of the generated Payment Reminder record
                        System.debug('Generated Payment Reminder Record: ' + paymentReminder);
                        // Add the Payment Reminder record to the list to be created
                        paymentRemindersToCreate.add(paymentReminder);
                    }
                    // Mark the notice for update after processing its reminders
                    noticeIdsToUpdate.add(notice.Id);
                }

                // Insert the created Payment Reminder records
                if (!paymentRemindersToCreate.isEmpty()) {
                    insert paymentRemindersToCreate;
                    System.debug('Inserted ' + paymentRemindersToCreate.size() + ' Payment Reminder records successfully.');
                } else {
                    System.debug('No Payment Reminder records to insert.');
                }
            } else {
                System.debug('No Payment Reminder Master Item records found for Payment Reminder Master: ' + payRemMasterPPI);
            }
        } else {
            System.debug('No Payment Reminder Master record found');
        }
    }
   
   
    global void finish(Database.BatchableContext BC) {
        // Update Notice__c records to mark that Payment Reminders have been created
        if (!noticeIdsToUpdate.isEmpty()) {
            List<Notice__c> noticelistToUpdate = [SELECT Id, Status__c FROM Notice__c WHERE Id IN :noticeIdsToUpdate];
            for (Notice__c notice : noticelistToUpdate) {
                notice.created_Payment_Reminders__c = true;
            }
            try {
                update noticelistToUpdate;
                System.debug('Updated ' +noticelistToUpdate.size() + ' Notice records to Active status successfully.');
            } catch (Exception e) {
                System.debug('Error updating Notice records toCreated_Payment_Reminders__c as true: ' + e.getMessage());
            }
        } else {
            System.debug('No Notice__c records to update.');
        }

        System.debug('BatchPaymentReminderForNotice finished executing.');
    }
}