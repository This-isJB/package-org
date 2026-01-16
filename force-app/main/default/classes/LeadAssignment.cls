/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : pfxisvs
 * @author            : SREERAM.R
 * @group             : Lead
 * @last modified on  : 10-13-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class LeadAssignment {
    public static void roundRobinAssignment(List<Lead> newLeads) {
        try {
            Set<string> transactionTypes = new Set<string>();
            Set<string> types = new Set<string>();
            Set<string> assignTo = new Set<string>();
            Set<string> languagePreference = new Set<string>();
            for (Lead led : newLeads) {
                transactionTypes.add(led.pfxisvs__Transaction_Type__c);
                types.add(led.pfxisvs__Type__c);
                assignTo.add(led.pfxisvs__Assign_To__c);
                languagePreference.add(led.pfxisvs__Language_Preference__c);
            }
            system.debug('transactionTypes : ' + transactionTypes);
            system.debug('types : ' + types);
            list<pfxisvs__Enquiry_Schedule__c> enquirySchedules = [
                SELECT
                    Id,
                    Name,
                    pfxisvs__Active__c,
                    pfxisvs__Availability_to_Assign__c,
                    pfxisvs__Enquiry_Assigned_Now__c,
                    pfxisvs__Enquiry_Type__c,
                    pfxisvs__Working_Day__c,
                    pfxisvs__Order__c,
                    pfxisvs__Property_Advisor__c,
                    pfxisvs__Type__c,
                    pfxisvs__Language_Preference__c,
                    pfxisvs__Process_Type__c,
                    pfxisvs__Assigned_Leads__c,
                	pfxisvs__Vip__c,
                	pfxisvs__Broker__c
                FROM pfxisvs__Enquiry_Schedule__c
                WHERE
                    pfxisvs__Active__c = TRUE
                    AND pfxisvs__Availability_to_Assign__c = TRUE
                    AND pfxisvs__Working_Day__c = TRUE
                    AND pfxisvs__Process_Type__c IN :types
                    AND pfxisvs__Type__c IN :assignTo
                	AND pfxisvs__Language_Preference__c IN :languagePreference
                ORDER BY pfxisvs__Enquiry_Assigned_Now__c ASC, pfxisvs__Order__c ASC
            ];
system.debug('enquirySchedules :' + enquirySchedules);
            List<pfxisvs__Enquiry_Schedule__c> enquirySchedulesIterate = new List<pfxisvs__Enquiry_Schedule__c>(enquirySchedules);
            Map<Lead, pfxisvs__Enquiry_Schedule__c> enquiryScheduleMap = new Map<Lead, pfxisvs__Enquiry_Schedule__c>();
            Set<pfxisvs__Enquiry_Schedule__c> enquirySchedulesUsed = new Set<pfxisvs__Enquiry_Schedule__c>();            
for (Lead enquiry : newLeads) {
    System.debug('Processing Lead: ' + enquiry.Id + ' with Transaction Type: ' + enquiry.pfxisvs__Transaction_Type__c + 
                 ', Type: ' + enquiry.pfxisvs__Type__c + ', Language Preference: ' + enquiry.pfxisvs__Language_Preference__c);

    if (enquirySchedulesIterate.isEmpty()) {
        System.debug('enquirySchedulesIterate is empty, adding all from enquirySchedules...');
        enquirySchedulesIterate.addAll(enquirySchedules);
    }
    
    for (Integer i = 0; i < enquirySchedulesIterate.size(); i++) {
        pfxisvs__Enquiry_Schedule__c enquirySchedule = enquirySchedulesIterate[i];
        System.debug('Checking Enquiry Schedule: ' + enquirySchedule.Id + ' with Transaction Type: ' + enquirySchedule.pfxisvs__Enquiry_Type__c + 
                     ', Type: ' + enquirySchedule.pfxisvs__Type__c + ', Language Preference: ' + enquirySchedule.pfxisvs__Language_Preference__c);
		if (enquiry.pfxisvs__Transaction_Type__c == enquirySchedule.pfxisvs__Enquiry_Type__c 
			&& enquiry.pfxisvs__Type__c == enquirySchedule.pfxisvs__Process_Type__c 
			&& enquiry.pfxisvs__Language_Preference__c == enquirySchedule.pfxisvs__Language_Preference__c 
			&& enquiry.pfxisvs__Assign_To__c == enquirySchedule.pfxisvs__Type__c 
			&& (
    			(enquiry.pfxisvs__Customer_Type__c != 'VIP Customers' && enquirySchedule.pfxisvs__Vip__c == false)
    			|| (enquiry.pfxisvs__Customer_Type__c == 'VIP Customers' && enquirySchedule.pfxisvs__Vip__c == true)
               )
			&& (
    			(enquiry.pfxisvs__Customer_Type__c != 'Broker Leads' && enquirySchedule.pfxisvs__Broker__c == false)
    			|| (enquiry.pfxisvs__Customer_Type__c == 'Broker Leads' && enquirySchedule.pfxisvs__Broker__c == true)
               )
           ){
            System.debug('Match found for Lead ' + enquiry.Id + ' and Enquiry Schedule ' + enquirySchedule.Id);
            enquiryScheduleMap.put(enquiry, enquirySchedule);
			System.debug('Enquiry Schedule Map ' + enquiryScheduleMap);
            System.debug('Removing Enquiry Schedule ' + enquirySchedule.Id + ' from enquirySchedulesIterate.');
            enquirySchedulesUsed.add(enquirySchedule);
            enquirySchedulesIterate.remove(i);
            if(enquiry.pfxisvs__Assign_To__c == 'Call Center Agent'){
enquiry.pfxisvs__Lead_Assigned_To_Call_Center_Agent__c = 'Yes';
            } else if(enquiry.pfxisvs__Assign_To__c == 'Sales Manager'){
enquiry.pfxisvs__Lead_Assigned_To_Sales_Manager__c = 'Yes';
            } else {
    enquiry.pfxisvs__Lead_Assigned_To_Relationship_Manager__c = 'Yes';
            }
            break;  // Exit the inner loop as a match is found
        } else {
            System.debug('No match found for Lead ' + enquiry.Id + ' and Enquiry Schedule ' + enquirySchedule.Id);
        }
    }
}           
System.debug('Enquiry Schedule Map: ' + enquiryScheduleMap);



System.debug('Enquiry Schedules Used: ' + enquirySchedulesUsed);
      for (Lead enquiry : enquiryScheduleMap.keySet()) {
        pfxisvs__Enquiry_Schedule__c enquiryScheduleVariable = new pfxisvs__Enquiry_Schedule__c();
        enquiryScheduleVariable = enquiryScheduleMap.get(enquiry);
        enquiry.OwnerId = enquiryScheduleVariable.pfxisvs__Property_Advisor__c;
      }
      updateEnquirySchedules(enquirySchedulesUsed);
    } catch (Exception e) {
      System.debug('Exception: ' + e.getMessage());
    }
  }
  //This  'before insert' helper class method updated the Enquiry_Assigned_Now__c field to current date and time  for all the enquiry scheduled passed to the method.
private static void updateEnquirySchedules(
    Set<pfxisvs__Enquiry_Schedule__c> enquirySchedules
) {
    System.debug('Starting updateEnquirySchedules method.');
    System.debug('Number of Enquiry Schedules to update: ' + enquirySchedules.size());
    
    try {
        List<pfxisvs__Enquiry_Schedule__c> enquirySchedulesForUpdate = new List<pfxisvs__Enquiry_Schedule__c>();
        for (pfxisvs__Enquiry_Schedule__c enquirySchedule : enquirySchedules) {
    System.debug('Processing Enquiry Schedule for update: ' + enquirySchedule.Id);
    
    pfxisvs__Enquiry_Schedule__c enquiryScheduleUpdate = new pfxisvs__Enquiry_Schedule__c();
    enquiryScheduleUpdate.Id = enquirySchedule.Id;
    enquiryScheduleUpdate.pfxisvs__Enquiry_Assigned_Now__c = System.now();

    // Directly increment the value
    enquiryScheduleUpdate.pfxisvs__Assigned_Leads__c = enquirySchedule.pfxisvs__Assigned_Leads__c + 1;

    System.debug('Prepared Enquiry Schedule Update: ' + enquiryScheduleUpdate.Id + 
                 ', Enquiry_Assigned_Now__c: ' + enquiryScheduleUpdate.pfxisvs__Enquiry_Assigned_Now__c +
                 ', Assigned Leads: ' + enquiryScheduleUpdate.pfxisvs__Assigned_Leads__c);
    
    enquirySchedulesForUpdate.add(enquiryScheduleUpdate);
}

        
        System.debug('Enquiry Schedules ready for update: ' + enquirySchedulesForUpdate);
        
        if (!enquirySchedulesForUpdate.isEmpty()) {
            update enquirySchedulesForUpdate;
            System.debug('Enquiry Schedules updated successfully.');
        } else {
            System.debug('No Enquiry Schedules found for update.');
        }
        
    } catch (DmlException e) {
        System.debug('DML Exception: ' + e.getMessage());
    } catch (QueryException e) {
        System.debug('Query Exception: ' + e.getMessage());
    } catch (Exception e) {
        System.debug('Exception: ' + e.getMessage());
    }
}
}