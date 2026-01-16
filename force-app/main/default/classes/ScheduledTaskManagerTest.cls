/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 09-03-2024
 * @last modified by  : SREERAM.R
**/
@IsTest
public class ScheduledTaskManagerTest {
    @IsTest
    static void testScheduleInvoiceCreation() {
        // Start a new test context
        Test.startTest();

        // Call the method that schedules the job
        ScheduledTaskManager.scheduleInvoiceCreation();

        // Stop the test context, which allows scheduled jobs to be executed
        Test.stopTest();

        // Query the CronTrigger object to verify the job was scheduled
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime
                          FROM CronTrigger
                          WHERE CronJobDetail.Name = 'Daily offer Cancellation'
                          LIMIT 1];

        // Assertions to check that the job was scheduled correctly
        System.assertEquals('0 25 10 * * ?', ct.CronExpression, 'The cron expression is not as expected.');
        System.assertEquals(0, ct.TimesTriggered, 'The job should not have been triggered yet.');
        System.assert(ct.NextFireTime != null, 'The NextFireTime should be set for the scheduled job.');
    }
}