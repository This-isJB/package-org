/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : 
 * @last modified on   : 05-18-2024
 * @last modified by   : SREERAM.R
 * @last modification  : 
**/
public with sharing class OfferDetails {
  public Offer__c offer { get; set; }
  public Datetime createdDatevar { get; set; }
  public Datetime offerduedatevar { get; set; }
  public List<Units__c> unitDetails { get; set; }
  public List<Project__c> projectDetails { get; set; }
  public String formattedofferduedate { get; set; }
  public Contact relatedContact { get; set; }
  public List<Offer_Payment_Plan_Item__c> offerPPIDetails { get; set; }

  public OfferDetails(ApexPages.StandardController controller) {
    try {
      Id OfferId = controller.getId();
      Id unitvar, contactvar, projectvar;
      List<Offer__c> offerlist = [
        SELECT
          Id,
          Unit__c,
          Contact__c,
          Unit__r.Project__c,
          createdDate,
          Discount_Amount__c,
          Unit_Price_Including_Tax_Offer__c,
          Unit_Price__c
        FROM Offer__c
        WHERE Id = :OfferId
        LIMIT 1
      ];
      if (!offerlist.isEmpty()) {
        offer = offerlist[0];
        unitvar = offer.Unit__c;
        contactvar = offer.Contact__c;
        projectvar = offer.Unit__r.Project__c;
        createdDatevar = offer.createdDate;
        String formattedCreatedDate = createdDatevar.format('dd-MM-yyyy');
      }
      projectDetails = [
        SELECT Id, Name
        FROM Project__c
        WHERE Id = :projectvar
      ];
      unitDetails = [
        SELECT
          Id,
          Project__r.Name__c,
          Properties__r.Name,
          Unit_Price__c,
          Tax_Percentage__c,
          Unit_Price_Including_Tax__c,
          Total_Area__c,
          Bedrooms__c,
          Common_Area__c,
          External_Area__c,
          Name,
          Type__c,
          UOM__c,
          Floor__c,
          Floor_Plan__c
        FROM Units__c
        WHERE Id = :unitvar
      ];
      relatedContact = [
        SELECT
          Id,
          Name,
          Nationality__c,
          Passport_Number__c,
          MobilePhone,
          Email,
          Title,
          AccountId
        FROM Contact
        WHERE Id = :contactvar
      ];
      offerPPIDetails = [
        SELECT
          Id,
          Name__c,
          Amount__c,
          Percentage_Formula__c,
          Tax_Amount__c,
          Tentative_Due_Date__c,
          Offer__c
        FROM Offer_Payment_Plan_Item__c
        WHERE Offer__c = :OfferId
      ];
      if (!offerPPIDetails.isEmpty()) {
        Offer_Payment_Plan_Item__c offerPPI = offerPPIDetails[0];
        offerduedatevar = offerPPI.Tentative_Due_Date__c;
        formattedofferduedate = offerduedatevar.format('dd-MM-yyyy');
        System.debug(formattedofferduedate);
      }
    } catch (QueryException e) {
      System.debug('Query Exception: ' + e.getMessage());
    } catch (Exception e) {
      System.debug('Exception: ' + e.getMessage());
    }
  }
}