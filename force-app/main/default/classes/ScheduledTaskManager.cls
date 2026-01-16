global class ScheduledTaskManager {
    public static void scheduleInvoiceCreation() {
        String jobName = 'Daily offer Cancellation';
        String cronExpression = '0 25 10 * * ?';
        offerCancellationSchedule myTask = new offerCancellationSchedule(); 
        System.schedule(jobName, cronExpression, myTask); 
    }
}