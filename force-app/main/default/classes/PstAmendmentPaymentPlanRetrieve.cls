/**
 * @module             : Real_Estate_Module
 * @description        : Apex class required for PST Payment Plan Amendment
 * @namespace          :
 * @author             : Nisha Tony
 * @group              : PST Payment Plan Amendment
 * @last modified on   : 05-29-2024
 * @last modified by   : Nisha Tony
 **/
public with sharing class PstAmendmentPaymentPlanRetrieve {
  /**
   * @description To get ppis of status 'Not Invoiced','Pending Verification and its related information based on the unit sale record under the PST record
   * @param recordId
   * @return ppitems returns list of payment plan items
   */
  @AuraEnabled(cacheable=true)
  public static List<Payment_Plan_Item__c> getppitems(String recordId) {
    try {
      List<Post_Sale_Transactions__c> unitsaleid = [
        SELECT
          Unit_Sale__c,
          Unit_Sale__r.Payment_Plan_Template__c,
          Receivable_Item__c
        FROM Post_Sale_Transactions__c
        WHERE Id = :recordId
        WITH USER_MODE
      ];
      if (!unitsaleid.isEmpty()) {
        Id unitsaleidcollected = unitsaleid[0].Unit_Sale__c;
        //Id pptemplateSelected = unitsaleid[0].Unit_Sale__r.Payment_Plan_Template__c;
        Id receivableItemSelected = unitsaleid[0].Receivable_Item__c;
        List<Payment_Plan_Item__c> ppitems = [
          SELECT
            ID,
            Name,
            Name__c,
            Name__r.Display_Order__c,
            Name__r.Validation_Order__c,
            Payment_Plan_Item_Name__c,
            Status__c,
            Milestone__c,
            milestone_name_fml__c,
            Milestone__r.Name,
            Milestone__r.Tentative_Due_Date_of_Completion__c,
            Post_Sale_Transaction__c,
            Installment_Percentage__c,
            Receivable_Item__c,
            Receivable_Item_fml__c,
            Total_Receivable_Amount__c,
            Unit_Sale__c,
            Unit_Sale__r.Project__c,
            Unit_Sale__r.Property__c,
            Unit_Sale__r.Unit__c,
            Unit_Sale__r.Primary_Contact__c,
            Unit_Sale__r.Corporate_customer__c,
            Unit_Sale__r.Offer__c,
            Unit_Sale__r.Enquiry__c,
            Unit_Sale__r.Tax_Percent__c,
            Actual_Due_Date__c,
            Amount_before_discount__c,
            Total_Amount_Excluding_Tax__c,
            Proposed_mIlestone_fml__c,
            Proposed__c,
            Proposed_Amount__c,
            Proposed_Due_Date__c,
            Proposed_Milestone__c,
            Amount__c
          FROM Payment_Plan_Item__c
          WHERE
            Unit_Sale__c = :unitsaleidcollected
            AND Status__c IN ('Not Invoiced', 'Pending Verification')
            AND Receivable_Item__c = :receivableItemSelected
          WITH USER_MODE
          ORDER BY Payment_Plan_Item_Name__c
        ];
        List<Unit_Sale__c> unitsalelist = [
          SELECT ID, Name, Property__c
          FROM Unit_Sale__c
          WHERE ID = :unitsaleidcollected
          WITH USER_MODE
        ];
        if (!unitsalelist.isEmpty()) {
          Id propertyId = unitsalelist[0].Property__c;
          List<Milestone__c> milestoneList = new List<Milestone__c>();
          milestoneList = [
            SELECT Id, Name, Properties__c
            FROM Milestone__c
            WHERE Properties__c = :propertyId
            WITH USER_MODE
          ];
        }
        return ppitems;
      }
    } catch (Exception e) {
      throw e;
    }
    return null;
  }
  /**
   * @description To get ppis of status 'Invoiced' and its related information based on the unit sale record under the PST record
   * @param recordId
   * @return ppitemsInvoiced returns list of payment plan items of Invoiced Status
   */
  @AuraEnabled(cacheable=true)
  public static List<Payment_Plan_Item__c> getppitemsInvoiced(String recordId) {
    try {
      List<Post_Sale_Transactions__c> unitsaleid = [
        SELECT
          Unit_Sale__c,
          Unit_Sale__r.Payment_Plan_Template__c,
          Receivable_Item__c
        FROM Post_Sale_Transactions__c
        WHERE Id = :recordId
        WITH USER_MODE
      ];
      if (!unitsaleid.isEmpty()) {
        Id unitsaleidcollected = unitsaleid[0].Unit_Sale__c;
        Id receivableItemSelected = unitsaleid[0].Receivable_Item__c;
        List<Payment_Plan_Item__c> ppitemsInvoiced = [
          SELECT
            ID,
            Name,
            Payment_Plan_Item_Name__c,
            Status__c,
            Milestone__c,
            milestone_name_fml__c,
            Milestone__r.Name,
            Milestone__r.Tentative_Due_Date_of_Completion__c,
            Post_Sale_Transaction__c,
            Installment_Percentage__c,
            Receivable_Item__c,
            Receivable_Item_fml__c,
            Total_Receivable_Amount__c,
            Unit_Sale__c,
            Actual_Due_Date__c,
            Amount_before_discount__c,
            Total_Amount_Excluding_Tax__c,
            Proposed_mIlestone_fml__c,
            Proposed__c,
            Proposed_Amount__c,
            Proposed_Due_Date__c,
            Proposed_Milestone__c,
            Amount__c
          FROM Payment_Plan_Item__c
          WHERE
            Unit_Sale__c = :unitsaleidcollected
            AND Status__c = 'Invoiced'
            AND Receivable_Item__c = :receivableItemSelected
          WITH USER_MODE
          ORDER BY Payment_Plan_Item_Name__c
        ];
        List<Unit_Sale__c> unitsalelist = [
          SELECT ID, Name, Property__c
          FROM Unit_Sale__c
          WHERE ID = :unitsaleidcollected
          WITH USER_MODE
        ];
        if (!unitsalelist.isEmpty()) {
          Id propertyId = unitsalelist[0].Property__c;
          List<Milestone__c> milestoneList = new List<Milestone__c>();
          milestoneList = [
            SELECT Id, Name, Properties__c
            FROM Milestone__c
            WHERE Properties__c = :propertyId
            WITH USER_MODE
          ];
        }
        return ppitemsInvoiced;
      }
    } catch (Exception e) {
      throw e;
    }
    return null;
  }
  /**
   * @description To get milestones from the related property under the PST record
   * @param recordId
   * @return milestoneList returns list of milestones
   */
  @AuraEnabled(cacheable=true)
  public static List<Milestone__c> getmilestone(String recordId) {
    List<Milestone__c> milestoneList = new List<Milestone__c>();
    try {
      List<Post_Sale_Transactions__c> unitsaleid = [
        SELECT Unit_Sale__c, Unit_Sale__r.Payment_Plan_Template__c
        FROM Post_Sale_Transactions__c
        WHERE Id = :recordId
        WITH USER_MODE
      ];
      if (!unitsaleid.isEmpty()) {
        Id unitsaleidcollected = unitsaleid[0].Unit_Sale__c;
        List<Unit_Sale__c> unitsalelist = [
          SELECT ID, Name, Property__c
          FROM Unit_Sale__c
          WHERE ID = :unitsaleidcollected
          WITH USER_MODE
        ];
        if (!unitsalelist.isEmpty()) {
          Id propertyId = unitsalelist[0].Property__c;
          milestoneList = [
            SELECT Id, Name, Properties__c
            FROM Milestone__c
            WHERE Properties__c = :propertyId
            WITH USER_MODE
          ];
        }
      }
    } catch (Exception e) {
      throw e;
    }
    return milestoneList;
  }
  /**
   * @description To get Receivable Items data under the PST record
   * @param recordId
   * @return receivableItemlist returns list of milestones
   */
  @AuraEnabled(cacheable=true)
  public static List<Receivable_Item__c> getreceivableItems(String recordId) {
    List<Receivable_Item__c> receivableItemlist = new List<Receivable_Item__c>();
    try {
      List<Post_Sale_Transactions__c> pstlist = [
        SELECT
          Id,
          Unit_Sale__c,
          Receivable_Item__c,
          Receivable_Item__r.Id,
          Receivable_Item__r.Name__c,
          Receivable_Item__r.Name
        FROM Post_Sale_Transactions__c
        WHERE Id = :recordId
        WITH USER_MODE
      ];
      if (!pstlist.isEmpty()) {
        // Loop through each queried Post_Sale_Transactions__c record
        for (Post_Sale_Transactions__c pst : pstList) {
          if (pst.Receivable_Item__r != null) {
            // Add the Receivable_Item__c reference from the Post_Sale_Transactions__c record
            receivableItemList.add(pst.Receivable_Item__r);
          }
        }
      }
    } catch (Exception e) {
      throw e;
    }
    return receivableItemlist;
  }
  /**
   * @description To get Payment Item Master data under the PST record
   * @return ppiItemNames returns list of Payment Item Masters
   */
  /*
  @AuraEnabled(cacheable=true)
  public static List<Payment_Item_Master__c> getPaymentPlanItems() {
    List<Payment_Item_Master__c> ppiItemNames = new List<Payment_Item_Master__c>();
    try {
      ppiItemNames = [
        SELECT Id, Name,Display_Order__c, Validation_Order__c 
        FROM Payment_Item_Master__c
        WHERE Type__c = 'Payment Plan Item'
        WITH USER_MODE
        ORDER BY Display_Order__c
      ];
    } catch (Exception e) {
      throw e;
    }
    return ppiItemNames;
  }
    */

    @AuraEnabled(cacheable=true)
    public static List<Payment_Item_Master__c> getPaymentPlanItems(String lastDisplayOrder) {
    List<Payment_Item_Master__c> ppiItemNames = new List<Payment_Item_Master__c>();
    try {
      Integer lastDisplayOrderInt = Integer.valueOf(lastDisplayOrder);
      ppiItemNames = [
          SELECT Id, Name, Display_Order__c, Validation_Order__c 
          FROM Payment_Item_Master__c
          WHERE Type__c = 'Payment Plan Item' AND Display_Order__c = :lastDisplayOrderInt
          WITH USER_MODE
          ORDER BY Display_Order__c
      ];
    } catch (Exception e) {
        throw new AuraHandledException(e.getMessage());
    }
    return ppiItemNames;
}

  // A method to make the PendingAmountZero_Flag__c field as true or false based on the pending ppi amount is zero or not for the visibility of submit for approval button
  @AuraEnabled
  public static void updatePendingAmountZeroFlag(Id recordId, Boolean isPendingAmountZero) {
    try {
      Post_Sale_Transactions__c pstRecord = [
          SELECT Id, PendingAmountZero_Flag__c 
          FROM Post_Sale_Transactions__c WHERE Id = :recordId 
          LIMIT 1
        ];
        pstRecord.PendingAmountZero_Flag__c = isPendingAmountZero;
        update pstRecord;
    } catch (Exception e) {
        throw new AuraHandledException('Error updating flag: ' + e.getMessage());
    }
}
    

  /**
   * @description To serialize the input data object to JSON, then deserialize it into a list of Payment_Plan_Item__c objects,finally update these objects in the database.
   * @param data The input data to be processed and updated in the database
   */
  @AuraEnabled
  public static void saveDraftValues(Object data) {
    try {
      String jsonData = JSON.serialize(data);
      List<Payment_Plan_Item__c> listOfItems = (List<Payment_Plan_Item__c>) JSON.deserialize(
        jsonData,
        List<Payment_Plan_Item__c>.class
      );
      update listOfItems;
    } catch (Exception e) {
      throw e;
    }
  }
}