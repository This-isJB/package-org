public with sharing class enquiryRoundRobinUpdateEnquirySchedule {
    public static void updateEnquirySchedule(ID enquirySchedule)
    {
		Enquiry_Schedule__c recordToUpdate = [SELECT Id, Enquiry_Assigned_Now__c FROM Enquiry_Schedule__c WHERE Id = :enquirySchedule LIMIT 1];
        recordToUpdate.Enquiry_Assigned_Now__c = System.now();
        try {
            update recordToUpdate;
            System.debug('Record updated successfully!');
        } catch (DmlException e) {
            System.debug('An error occurred while updating the record: ' + e.getMessage());
        }        
    }
}