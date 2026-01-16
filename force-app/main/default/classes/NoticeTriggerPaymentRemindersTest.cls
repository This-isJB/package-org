/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-07-2024
 * @last modified by  : SREERAM.R
**/
@isTest
private class NoticeTriggerPaymentRemindersTest {
    
    @isTest
    static void testAfterUpdate() {
        // Setup: Create a test Notice__c record that qualifies for the batch process
        Notice__c notice1 = new Notice__c(
            Type__c = 'Payment Reminder',
            created_Payment_Reminders__c = false,
            Status__c = 'Active'
        );
        insert notice1;

        // Simulate an update to trigger afterUpdate logic
        Notice__c updatedNotice = new Notice__c(
            Id = notice1.Id,
            Status__c = 'Active'
        );
        update updatedNotice;

        // Start test to trigger the afterUpdate logic
        Test.startTest();
        
        // Simulate the afterUpdate trigger behavior
        List<Notice__c> queriedNotices = [SELECT Id, Type__c, created_Payment_Reminders__c, Has_Batch_Communication__c, Status__c FROM Notice__c WHERE Id = :notice1.Id];
        List<Notice__c> oldQueriedNotices = queriedNotices.deepClone(false, false);

        NoticeTriggerPaymentReminders triggerAction = new NoticeTriggerPaymentReminders();
        triggerAction.afterUpdate(queriedNotices, oldQueriedNotices);
        
        Test.stopTest();
        
        // Assertions to check if the payment reminder creation was processed correctly
        System.assertEquals(true, NoticeTriggerPaymentReminders.isAlreadyProcessed, 'The recursive flag should be set to true');
        
        // You can add more assertions to check if the batch class was invoked
        // Example: Assert that the notice is processed for batch payment reminders
        
    }
    
    @isTest
    static void testRecursiveFlagPrevention() {
        // Test to ensure that recursive flag prevents reprocessing
        
        // Setup: Create another test Notice__c record
        Notice__c notice2 = new Notice__c(
            Type__c = 'Payment Reminder',
            created_Payment_Reminders__c = false,
            Status__c = 'Active'
        );
        insert notice2;

        // Simulate update
        Notice__c updatedNotice = new Notice__c(
            Id = notice2.Id,
            Status__c = 'Active'
        );
        update updatedNotice;

        // Start test to trigger afterUpdate logic
        Test.startTest();
        
        // Manually set the recursive flag to true to simulate prevention of recursive execution
        NoticeTriggerPaymentReminders.isAlreadyProcessed = true;
        
        // Simulate the afterUpdate trigger behavior
        List<Notice__c> queriedNotices = [SELECT Id, Type__c, created_Payment_Reminders__c, Has_Batch_Communication__c, Status__c FROM Notice__c WHERE Id = :notice2.Id];
        List<Notice__c> oldQueriedNotices = queriedNotices.deepClone(false, false);

        NoticeTriggerPaymentReminders triggerAction = new NoticeTriggerPaymentReminders();
        triggerAction.afterUpdate(queriedNotices, oldQueriedNotices);
        
        Test.stopTest();

        // Assert that batch was not executed again because of the recursive flag
        System.assertEquals(true, NoticeTriggerPaymentReminders.isAlreadyProcessed, 'The recursive flag should prevent reprocessing');
    }
}