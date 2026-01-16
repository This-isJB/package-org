/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-04-2024
 * @last modified by  : SREERAM.R
**/
@isTest
public class enquiryRoundRobinUpdateEnqSchTest {
    @isTest
    static void testUpdateEnquirySchedule() {
        // Create test data
        Enquiry__c testEnquiryType = new Enquiry__c();
        insert testEnquiryType;

        Enquiry_Schedule__c testEnquirySchedule = new Enquiry_Schedule__c(
            Enquiry_Assigned_Now__c = Datetime.now(),End_Date__c = Date.newInstance(2080, 10, 1),Order__c = 1,Start_Date__c = Date.newInstance(2010, 10, 1)
            // Set other required fields
        );
        insert testEnquirySchedule;

        // Call the method to be tested
        Test.startTest();
        enquiryRoundRobinUpdateEnquirySchedule.updateEnquirySchedule(testEnquirySchedule.Id);
        Test.stopTest();

        // Retrieve the updated record for assertions
        Enquiry_Schedule__c updatedEnquirySchedule = [SELECT Id, Enquiry_Assigned_Now__c FROM Enquiry_Schedule__c WHERE Id = :testEnquirySchedule.Id LIMIT 1];

        // Add assertions based on the expected behavior
        System.assertNotEquals(null, updatedEnquirySchedule.Enquiry_Assigned_Now__c, 'Enquiry_Assigned_Now__c should not be null after the update');
        // ... add more assertions as needed
}

}