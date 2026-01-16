public with sharing class enquiryRoundRobinGetEnquirySchedule {
	Public static list<ID> getEnquiryScheduleRecord(String transactionType)
    {
        Enquiry_Schedule__c enquirySchedule = [Select Id,Name,Active__c,Availability_to_Assign__c,Enquiry_Assigned_Now__c,Enquiry_Type__c,Working_Day__c,Order__c,Property_Advisor__c From Enquiry_Schedule__c WHERE Active__c =true AND Availability_to_Assign__c = true And Working_Day__c = true AND Enquiry_Type__c = :transactionType ORDER BY Enquiry_Assigned_Now__c ASC , Order__c ASC Limit 1];
        ID EnquiryScheduleID = enquirySchedule.Id;
        ID userID = enquirySchedule.Property_Advisor__c;
        List<ID> idList = new List<ID>();
        idList.add(EnquiryScheduleID);
        idList.add(userID);
        return idList;
    }
}