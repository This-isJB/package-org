/**
* @module            : Real_Estate_Module
* @description       : 
* @namespace         : 
* @author            : Nisha Tony
* @group             : 
* @last modified on  : 09-06-2024
* @last modified by  : Nisha Tony
**/
@isTest
public with sharing class EnquiryTriggerRoundRobinTest {
    @isTest
    static void EnquiryTriggerRoundRobinTest() {
        // Create test data
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        Contact testContact = new Contact(
            LastName = 'Test Contact',
            AccountId = testAccount.Id
        );
        insert testContact;
        
        Project__c testProject = new Project__c(
            Name = 'Test Project',
            Stage__c = 'Completed',
            Country__c = 'India',
            State__c = 'Kerala',
            City__c = 'Kochi',
            UOM__c = 'Sq. Meter',
            Total_Area__c = 1000.00,
            Broker_Commission__c = 3.00
        );
        insert testProject;
        
        Properties__c testProperty = new Properties__c(
            Name = 'Test Property',
            Project__c = testProject.Id,
            Stage__c = 'Completed',
            UOM__c = 'Sq. Meter',
            Total_Area__c = 100,
            Interest_Rate__c = 2.00,
            Penalty_Charges__c = 100
        );
        insert testProperty;
        
        Units__c testUnit = new Units__c(
            Name = 'Test Unit',
            Status__c = 'Sold',
            Project__c = testProject.Id,
            Properties__c = testProperty.Id,
            Current_Selling_Price__c = 123.0,
            Unit_Price__c = 123.0,
            UOM__c = 'Sq. Meter',
            Total_Area__c = 123.0
        );
        insert testUnit;
        
        Milestone__c testMilestone = new Milestone__c (
            Name = 'test Milestone',
            Tentative_Due_Date_of_Completion__c = date.Today()   
        );
        insert testMilestone;
        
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
                End_Date__c = Date.newInstance(2024, 12, 6),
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
            
            //Enquiry
            Enquiry__c enquiry = new Enquiry__c(
                Account__c = testAccount.Id,
                Contact__c = testContact.Id,
                Transaction_Type__c = 'Sales'
            );
            
            Test.startTest();
            insert enquiry;
            Test.stopTest();
            Enquiry__c insertedEnquiry = [SELECT Id, OwnerId FROM Enquiry__c WHERE Id = :enquiry.Id];
            
            System.assertNotEquals(null, insertedEnquiry.OwnerId, 'OwnerId should not be null.');
            System.assertEquals(UserInfo.getUserId(), insertedEnquiry.OwnerId, 'OwnerId should be set to the Property Advisor\'s UserId.');
            
        }
    }
    
}