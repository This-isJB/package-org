public with sharing class LeadAssignmentUpdate {
    public static void roundRobinAssignment(List<Lead> newLeads) {
        try {
            Set<String> transactionTypes = new Set<String>();
            Set<String> types = new Set<String>();
            Set<String> assignTo = new Set<String>();
			Set<Lead> LeadsForUpdate = new Set<Lead>();
            Set<string> languagePreference = new Set<string>();
            for (Lead lead : newLeads) {
                transactionTypes.add(lead.pfxisvs__Transaction_Type__c);
                types.add(lead.pfxisvs__Type__c);
                assignTo.add(lead.pfxisvs__Assign_To__c);
                languagePreference.add(lead.pfxisvs__Language_Preference__c);
            }

            System.debug('transactionTypes: ' + transactionTypes);
            System.debug('types: ' + types);

            List<pfxisvs__Enquiry_Schedule__c> enquirySchedules = [
                SELECT
                    Id,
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

            System.debug('enquirySchedules: ' + enquirySchedules);

            List<pfxisvs__Enquiry_Schedule__c> enquirySchedulesIterate = new List<pfxisvs__Enquiry_Schedule__c>(enquirySchedules);
            Map<Lead, pfxisvs__Enquiry_Schedule__c> enquiryScheduleMap = new Map<Lead, pfxisvs__Enquiry_Schedule__c>();
            Set<pfxisvs__Enquiry_Schedule__c> enquirySchedulesUsed = new Set<pfxisvs__Enquiry_Schedule__c>();
			List<Lead> leadsToUpdate = new List<Lead>();

            for (Lead enquiry : newLeads) {
               Lead leadforupdate = new Lead();
               leadforupdate.id = enquiry.id;
                if (enquirySchedulesIterate.isEmpty()) {
                    enquirySchedulesIterate.addAll(enquirySchedules);
                }

                for (Integer i = 0; i < enquirySchedulesIterate.size(); i++) {
                    pfxisvs__Enquiry_Schedule__c enquirySchedule = enquirySchedulesIterate[i];

                    if (enquiry.pfxisvs__Transaction_Type__c == enquirySchedule.pfxisvs__Enquiry_Type__c &&
                        enquiry.pfxisvs__Type__c == enquirySchedule.pfxisvs__Process_Type__c &&
                        enquiry.pfxisvs__Language_Preference__c == enquirySchedule.pfxisvs__Language_Preference__c &&
                        enquiry.pfxisvs__Assign_To__c == enquirySchedule.pfxisvs__Type__c &&
                        (
                            (enquiry.pfxisvs__Customer_Type__c != 'VIP Customers' && !enquirySchedule.pfxisvs__Vip__c) ||
                            (enquiry.pfxisvs__Customer_Type__c == 'VIP Customers' && enquirySchedule.pfxisvs__Vip__c)
                        ) &&
                        (
                            (enquiry.pfxisvs__Customer_Type__c != 'Broker Leads' && !enquirySchedule.pfxisvs__Broker__c) ||
                            (enquiry.pfxisvs__Customer_Type__c == 'Broker Leads' && enquirySchedule.pfxisvs__Broker__c)
                        )) {
                        
                        enquiryScheduleMap.put(enquiry, enquirySchedule);
                        enquirySchedulesUsed.add(enquirySchedule);
                        enquirySchedulesIterate.remove(i);

                        if (enquiry.pfxisvs__Assign_To__c == 'Call Center Agent') {
                            enquiry.pfxisvs__Lead_Assigned_To_Call_Center_Agent__c = 'Yes';
                        } else if (enquiry.pfxisvs__Assign_To__c == 'Sales Manager') {
                            leadforupdate.pfxisvs__Lead_Assigned_To_Sales_Manager__c = 'Yes';
                            leadforupdate.OwnerId = enquirySchedule.pfxisvs__Property_Advisor__c;
                            //LeadsForUpdate.add(leadforupdate);

							leadsToUpdate.add(leadforupdate);
                        } else {
                            leadforupdate.pfxisvs__Lead_Assigned_To_Relationship_Manager__c = 'Yes';
                        }

                        break;
                    }
                }
            }

            System.debug('Enquiry Schedule Map: ' + enquiryScheduleMap);

            // Update the enquiry schedules
            updateEnquirySchedules(enquirySchedulesUsed);
            
            
            
            
			/*
            // Assign owner in memory for all matched leads
            for (Lead enquiry : enquiryScheduleMap.keySet()) {
                pfxisvs__Enquiry_Schedule__c matchedSchedule = enquiryScheduleMap.get(enquiry);
                enquiry.OwnerId = matchedSchedule.pfxisvs__Property_Advisor__c;
            }
            
            if(LeadsForUpdate != null){
                List<Lead> LeadsForUpdateList = new List<Lead>();
                for(Lead lead : LeadsForUpdate){
                    LeadsForUpdateList.add(lead);
                }
                update LeadsForUpdateList;
            }
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
        }
		*/


            // Update the leads
            if (!leadsToUpdate.isEmpty()) {
                update leadsToUpdate;
            }
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
        }		
    }

    // Updates enquiry schedules with current date/time and increments assigned leads
    private static void updateEnquirySchedules(Set<pfxisvs__Enquiry_Schedule__c> enquirySchedules) {
        try {
            List<pfxisvs__Enquiry_Schedule__c> enquirySchedulesForUpdate = new List<pfxisvs__Enquiry_Schedule__c>();

            for (pfxisvs__Enquiry_Schedule__c enquirySchedule : enquirySchedules) {
                pfxisvs__Enquiry_Schedule__c scheduleToUpdate = new pfxisvs__Enquiry_Schedule__c();
                scheduleToUpdate.Id = enquirySchedule.Id;
                scheduleToUpdate.pfxisvs__Enquiry_Assigned_Now__c = System.now();
                scheduleToUpdate.pfxisvs__Assigned_Leads__c = enquirySchedule.pfxisvs__Assigned_Leads__c + 1;
                enquirySchedulesForUpdate.add(scheduleToUpdate);
            }

            if (!enquirySchedulesForUpdate.isEmpty()) {
                update enquirySchedulesForUpdate;
            }
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
        }
    }
}