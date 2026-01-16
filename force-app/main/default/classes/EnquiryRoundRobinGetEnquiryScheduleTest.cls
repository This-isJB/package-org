@isTest
private class EnquiryRoundRobinGetEnquiryScheduleTest {
    @isTest
    static void testGetEnquiryScheduleRecord() {
        
        //Create a Property Advisor user
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Alias = 'tuser',
            Email = 'testuser@example.com',
            Username = 'testuser' + DateTime.now().getTime() + '@example.com',
            CommunityNickname = 'testuser' + DateTime.now().getTime(),
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = p.Id,
            pfxisvs__Property_Advisor__c=true
        );
        insert testUser;
        
        // Run test logic as that user
        System.runAs(testUser) {
            // Create a test Enquiry Schedule record
            Enquiry_Schedule__c testEnquirySchedule = new Enquiry_Schedule__c(
                Availability_to_Assign__c = true,
                Order__c = 1,
                Property_Advisor__c = UserInfo.getUserId(),
                End_Date__c = Date.newInstance(2026, 12, 6),
                Enquiry_Type__c = 'Sales',
                Friday__c= true,
                Monday__c= true,
                Saturday__c= true,
                Start_Date__c= Date.newInstance(2024, 11, 6),
                Sunday__c= true,
                Thursday__c= true,
                Tuesday__c= true,
                Wenesday__c = true
            );
            insert testEnquirySchedule;
            
            // Call the getEnquiryScheduleRecord method
            Test.startTest();
            List<ID> result = enquiryRoundRobinGetEnquirySchedule.getEnquiryScheduleRecord('Sales');
            Test.stopTest();
            
            // Perform assertions to verify the results
            System.assertNotEquals(null, result);
            System.assertEquals(2, result.size());
            
            // Example assertions for checking the Enquiry Schedule and User IDs
            System.assertEquals(testEnquirySchedule.Id, result[0]);
            System.assertEquals(UserInfo.getUserId(), result[1]);
            // Add more assertions as needed based on your data model
        }
    }
}