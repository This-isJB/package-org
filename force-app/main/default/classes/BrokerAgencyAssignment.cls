public with sharing class BrokerAgencyAssignment {
    public static void roundRobinAssignment(List<Account> newAccounts) {
        try {
            // Fetch all active enquiry schedules for 'Broker Agency'
            List<pfxisvs__Enquiry_Schedule__c> enquirySchedules = [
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
                    pfxisvs__Assigned_Leads__c
                FROM pfxisvs__Enquiry_Schedule__c
                WHERE
                    pfxisvs__Active__c = TRUE
                    AND pfxisvs__Availability_to_Assign__c = TRUE
                    AND pfxisvs__Working_Day__c = TRUE
                    AND pfxisvs__Type__c = 'Broker Agency'
                ORDER BY pfxisvs__Enquiry_Assigned_Now__c ASC, pfxisvs__Order__c ASC
            ];

            System.debug('Enquiry Schedules: ' + enquirySchedules);

            // Prepare variables for iteration and mapping
            List<pfxisvs__Enquiry_Schedule__c> enquirySchedulesIterate = new List<pfxisvs__Enquiry_Schedule__c>(enquirySchedules);
            Map<Account, pfxisvs__Enquiry_Schedule__c> enquiryScheduleMap = new Map<Account, pfxisvs__Enquiry_Schedule__c>();
            Set<pfxisvs__Enquiry_Schedule__c> enquirySchedulesUsed = new Set<pfxisvs__Enquiry_Schedule__c>();

            // Loop through the new accounts
            for (Account account : newAccounts) {
                if (account.Type != 'Broker') {
                    System.debug('Skipping account: ' + account.Id + ' as it is not of type "Broker".');
                    continue;
                }

                // If no schedules are left to iterate, reset the list
                if (enquirySchedulesIterate.isEmpty()) {
                    enquirySchedulesIterate.addAll(enquirySchedules);
                }

                // Match the account with a suitable enquiry schedule
                for (Integer i = 0; i < enquirySchedulesIterate.size(); i++) {
                    pfxisvs__Enquiry_Schedule__c enquirySchedule = enquirySchedulesIterate[i];
                    System.debug('Checking Enquiry Schedule: ' + enquirySchedule.Id);

                    if (enquirySchedule.pfxisvs__Type__c == 'Broker Agency') {
                        System.debug('Match found for Account ' + account.Id + ' and Enquiry Schedule ' + enquirySchedule.Id);

                        // Assign ownership of the account to the property advisor in the enquiry schedule
                        account.OwnerId = enquirySchedule.pfxisvs__Property_Advisor__c;
                        enquiryScheduleMap.put(account, enquirySchedule);

                        // Remove the used enquiry schedule from the list
                        enquirySchedulesIterate.remove(i);
                        enquirySchedulesUsed.add(enquirySchedule);

                        // Mark the account as assigned
                        account.pfxisvs__Broker_Agency_Assigned__c = 'Yes';
                        break; // Exit inner loop
                    } else {
                        System.debug('No match found for Account ' + account.Id + ' with Enquiry Schedule ' + enquirySchedule.Id);
                    }
                }
            }

            System.debug('Enquiry Schedule Map: ' + enquiryScheduleMap);
            System.debug('Enquiry Schedules Used: ' + enquirySchedulesUsed);

            // Update enquiry schedules to reflect the assignment
            updateEnquirySchedules(enquirySchedulesUsed);

        } catch (Exception e) {
            System.debug('Exception in roundRobinAssignment: ' + e.getMessage());
        }
    }

    // Updates the `Enquiry_Assigned_Now__c` and `Assigned_Leads__c` fields of enquiry schedules
    private static void updateEnquirySchedules(Set<pfxisvs__Enquiry_Schedule__c> enquirySchedules) {
        System.debug('Starting updateEnquirySchedules method.');
        System.debug('Number of Enquiry Schedules to update: ' + enquirySchedules.size());

        try {
            List<pfxisvs__Enquiry_Schedule__c> enquirySchedulesForUpdate = new List<pfxisvs__Enquiry_Schedule__c>();
            for (pfxisvs__Enquiry_Schedule__c enquirySchedule : enquirySchedules) {
                System.debug('Processing Enquiry Schedule for update: ' + enquirySchedule.Id);

                // Prepare the updated enquiry schedule
                enquirySchedule.pfxisvs__Enquiry_Assigned_Now__c = System.now();
                enquirySchedule.pfxisvs__Assigned_Leads__c += 1;

                enquirySchedulesForUpdate.add(enquirySchedule);
            }

            // Perform the update
            if (!enquirySchedulesForUpdate.isEmpty()) {
                update enquirySchedulesForUpdate;
                System.debug('Enquiry Schedules updated successfully.');
            } else {
                System.debug('No Enquiry Schedules found for update.');
            }

        } catch (DmlException e) {
            System.debug('DML Exception in updateEnquirySchedules: ' + e.getMessage());
        } catch (Exception e) {
            System.debug('Exception in updateEnquirySchedules: ' + e.getMessage());
        }
    }
}