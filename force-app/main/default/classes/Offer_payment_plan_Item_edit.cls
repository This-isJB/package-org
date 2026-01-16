/**
 * @module             : Real_Estate_Module
 * @description        : get records to be used in offer payment plan item edit page
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Offer Payment Plan Editing
 * @last modified on   : 05-24-2024
 * @last modified by   : SREERAM.R
 **/
public with sharing class Offer_payment_plan_Item_edit {
  /**
   * @description get offer payment plan items to be displayed
   * @param recordId offer record id
   * @return offerPaymentPlanItem return offer payment plan item records
   */
  @AuraEnabled(cacheable=true)
  public static List<Offer_Payment_Plan_Item__c> getofferpaymentplanitems(
    String recordId
  ) {
    List<Offer_Payment_Plan_Item__c> offerPaymentPlanItem = [
      SELECT
        Id,
        Name__c,
        Amount__c,
        Amount_Excl_Tax__c,
        Percentage_Formula__c,
        Tax_Amount_Formula__c,
        Tax_Percentage__c,
        Tentative_Due_Date__c,
        Total_Offer_Amount__c,
        Tax_Amount__c,
        offer_item_name__c,
        Percentage__c,
        Offer_Item__c
      FROM Offer_Payment_Plan_Item__c
      WHERE Offer__c = :recordId
      WITH USER_MODE
      ORDER BY offer_item_name__c ASC, Tentative_Due_Date__c ASC
    ];
    return offerPaymentPlanItem;
  }

  /**
   * @description get offer amount
   * @param recordId offer record id
   * @return offerAmount return unit records
   */
  @AuraEnabled(cacheable=true)
  public static List<Offer_Payment_Plan_Item__c> getTotalOfferAmount(
    String recordId
  ) {
    List<Offer_Payment_Plan_Item__c> offerAmount = [
      SELECT Total_Offer_Amount__c
      FROM Offer_Payment_Plan_Item__c
      WHERE Offer__c = :recordId
      WITH USER_MODE
      ORDER BY Display_Order__c
      LIMIT 1
    ];
    return offerAmount;
  }

  /**
   * @description get offer items related to the offer record id passed
   * @param recordId offer record id
   * @return offerItem return offer item records
   */
  @AuraEnabled(cacheable=true)
  public static List<Offer_Item__c> getOfferItems(String recordId) {
    List<Offer_Item__c> offerItem = [
      SELECT
        Id,
        Name__c,
        Amount__c,
        Tax_Value_Formula__c,
        Offer__c,
        Distributed_Amount__c,
        Tax_Value__c,
        Amount_Excluding_Tax__c
      FROM Offer_Item__c
      WHERE Offer__c = :recordId
      WITH USER_MODE
    ];
    return offerItem;
  }

  /**
   * @description get offer items whose distribution is not completed
   * @param recordId offer record id
   * @return offerItemId return offer item records
   */
  @AuraEnabled(cacheable=true)
  public static List<Offer_Item__c> getOfferItemsId(String recordId) {
    List<Offer_Item__c> offerItemId = [
      SELECT
        Id,
        Name__c,
        Offer__c,
        Amount__c,
        Distributed_Amount__c,
        Tax_Value__c,
        Amount_Excluding_Tax__c
      FROM Offer_Item__c
      WHERE Offer__c = :recordId AND Distribution_Completed__c = FALSE
      WITH USER_MODE
    ];
    return offerItemId;
  }

  /**
   * @description get Payment_Item_Master__c records of type Payment Plan Item
   * @return offerItemId return Payment_Item_Master__c records
   */
  @AuraEnabled(cacheable=true)
  public static List<Payment_Item_Master__c> getPaymentPlanItems() {
    List<Payment_Item_Master__c> offerItemId = [
      SELECT Id, Name
      FROM Payment_Item_Master__c
      WHERE Type__c = 'Payment Plan Item'
      WITH USER_MODE
      ORDER BY Name ASC
    ];
    return offerItemId;
  }

  /**
   * @description get Payment_Item_Master__c records of type Receivable Item
   * @return offerItemId return Payment_Item_Master__c records
   */
  @AuraEnabled(cacheable=true)
  public static List<Payment_Item_Master__c> getOfferItem() {
    List<Payment_Item_Master__c> offerItemId = [
      SELECT Id, Name
      FROM Payment_Item_Master__c
      WHERE Type__c = 'Receivable Item'
      WITH USER_MODE
      ORDER BY Name ASC
    ];
    return offerItemId;
  }

  /**
   * @description get offer details
   * @param recordId offer record id
   * @return offer return offer record
   */
  @AuraEnabled(cacheable=true)
  public static Offer__c getOfferDetails(string recordId) {
    Offer__c offer = new Offer__c();
    offer = [
      SELECT Id, Tax_Code__c, Tax_Code__r.Tax_Percentage__c, Unit__c
      FROM Offer__c
      WHERE Id = :recordId
      WITH USER_MODE
      LIMIT 1
    ];
    return offer;
  }
}