/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 08-28-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class EnquiryTriggerRoundRobin implements TriggerAction.BeforeInsert {
  public void beforeInsert(List<Enquiry__c> newEnquiries) {
    try {
      set<string> transactionTypes = new Set<string>();
      for (Enquiry__c enquiry : newEnquiries) {
        transactionTypes.add(enquiry.Transaction_Type__c);
      }
      list<Enquiry_Schedule__c> enquirySchedules = [
        SELECT
          Id,
          Name,
          Active__c,
          Availability_to_Assign__c,
          Enquiry_Assigned_Now__c,
          Enquiry_Type__c,
          Working_Day__c,
          Order__c,
          Property_Advisor__c
        FROM Enquiry_Schedule__c
        WHERE
          Active__c = TRUE
          AND Availability_to_Assign__c = TRUE
          AND Working_Day__c = TRUE
          AND Enquiry_Type__c IN :transactionTypes
        ORDER BY Enquiry_Assigned_Now__c ASC, Order__c ASC
      ];
      list<Enquiry_Schedule__c> enquirySchedulesIterate = new List<Enquiry_Schedule__c>();
      enquirySchedulesIterate.addAll(enquirySchedules);
      Map<Enquiry__c, Enquiry_Schedule__c> enquiryScheduleMap = new Map<Enquiry__c, Enquiry_Schedule__c>();
      set<Enquiry_Schedule__c> enquirySchedulesUsed = new Set<Enquiry_Schedule__c>();
      for (Enquiry__c enquiry : newEnquiries) {
        if (enquirySchedulesIterate.size() == 0) {
          enquirySchedulesIterate.addAll(enquirySchedules);
        }
        for (Integer i = 0; i <= enquirySchedulesIterate.size(); i++) {
          Enquiry_Schedule__c enquirySchedule = new Enquiry_Schedule__c();
          enquirySchedule = enquirySchedulesIterate[i];
          if (enquiry.Transaction_Type__c == enquirySchedule.Enquiry_Type__c) {
            enquiryScheduleMap.put(enquiry, enquirySchedule);
            enquirySchedules.remove(i);
            enquirySchedulesUsed.add(enquirySchedule);
            break;
          }
        }
      }
      for (Enquiry__c enquiry : enquiryScheduleMap.keySet()) {
        Enquiry_Schedule__c enquiryScheduleVariable = new Enquiry_Schedule__c();
        enquiryScheduleVariable = enquiryScheduleMap.get(enquiry);
        enquiry.OwnerId = enquiryScheduleVariable.Property_Advisor__c;
      }
      updateEnquirySchedules(enquirySchedulesUsed);
    } catch (Exception e) {
      System.debug('Exception: ' + e.getMessage());
    }
  }
  //This  'before insert' helper class method updated the Enquiry_Assigned_Now__c field to current date and time  for all the enquiry scheduled passed to the method.
  private static void updateEnquirySchedules(
    set<Enquiry_Schedule__c> enquirySchedules
  ) {
    try {
      list<Enquiry_Schedule__c> enquirySchedulesForUpdate = new List<Enquiry_Schedule__c>();
      for (Enquiry_Schedule__c enquirySchedule : enquirySchedules) {
        Enquiry_Schedule__c enquiryScheduleUpdate = new Enquiry_Schedule__c();
        enquiryScheduleUpdate.Id = enquirySchedule.Id;
        enquiryScheduleUpdate.Enquiry_Assigned_Now__c = System.now();
        enquirySchedulesForUpdate.add(enquiryScheduleUpdate);
      }
      update enquirySchedulesForUpdate;
      System.debug('Record updated successfully!');
    } catch (DmlException e) {
      System.debug(
        'An error occurred while updating the record: ' + e.getMessage()
      );
    } catch (QueryException e) {
      System.debug('Query Exception: ' + e.getMessage());
    } catch (Exception e) {
      System.debug('Exception: ' + e.getMessage());
    }
  }
}