/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : 
 * @last modified on   : 10-08-2024
 * @last modified by   : SREERAM.R
 * @last modification  : 
**/
public with sharing class PSTOfferCreationHelper {

  public static void offerCreation(
    List<Post_Sale_Transactions__c> pstToAdded,
    List<Id> pstToAddedId,
    Set<Id> pstToAddedUnitSaleIds,
    Set<Id> unitToIds
  ) {
    system.debug('Inside PSTOfferCreationHelper.offerCreation');
    List<Unit_Sale__c> UnitSales = [
      SELECT Id, Payment_Plan_Template__c, Sale_Through__c
      FROM Unit_Sale__c
      WHERE Id IN :pstToAddedUnitSaleIds
    ];
    // Fetch the country record (assuming only one country is fetched)
    Country__c country = [
      SELECT Id, Name
      FROM Country__c
      WITH USER_MODE
      LIMIT 1
    ];

    map<Id, Unit_Sale__c> unitSaleIdMap = new Map<Id, Unit_Sale__c>();
    for (Unit_Sale__c unitSale : UnitSales) {
      unitSaleIdMap.put(unitSale.Id, unitSale);
    }
    List<Offer__c> offers = new List<Offer__c>();
    List<Post_Sale_Transactions__c> pstsForUpdate = new List<Post_Sale_Transactions__c>();
    for (Post_Sale_Transactions__c pst : pstToAdded) {
      Offer__c offer = new Offer__c();
      system.debug(pstToAddedUnitSaleIds);
      system.debug(UnitSales);
      system.debug(unitSaleIdMap);
      system.debug(unitSaleIdMap.get(pst.Unit_Sale__c).Sale_through__c);
      if (pst.Type__c == 'Downgrade') {
        offer.Type__c = 'Downgrade';
        offer.Unit__c = pst.To__c;
        offer.Account__c = pst.Customer_Account__c;
        offer.Contact__c = pst.Customer_Contact__c;
        offer.Country__c = country.Id;
        offer.Document_Checklist__c = true;
        offer.Document_Uploaded__c = true;
        offer.Post_Sale_Transaction__c = pst.Id;
        offer.Status__c = 'New';
        offer.Transaction_Type__c = 'Sales';
        offer.Valid_from__c = Date.today();
        offer.Valid_to__c = Date.today() + 7;
        if (pst.Customer_Account__c != null) {
          offer.Customer_Type__c = 'Corporate';
        } else {
          offer.Customer_Type__c = 'Individual';
        }
        offer.Sale_through__c = unitSaleIdMap.get(pst.Unit_Sale__c)
          .Sale_through__c;
      }
      if (pst.Type__c == 'Upgrade') {
        offer.Type__c = 'Upgrade';
        offer.Unit__c = pst.To__c;
        offer.Account__c = pst.Customer_Account__c;
        offer.Contact__c = pst.Customer_Contact__c;
        offer.Country__c = country.Id;
        offer.Document_Checklist__c = true;
        offer.Document_Uploaded__c = true;
        offer.Post_Sale_Transaction__c = pst.Id;
        offer.Status__c = 'New';
        offer.Transaction_Type__c = 'Sales';
        offer.Valid_from__c = Date.today();
        offer.Valid_to__c = Date.today() + 7;
        if (pst.Customer_Account__c != null) {
          offer.Customer_Type__c = 'Corporate';
        } else {
          offer.Customer_Type__c = 'Individual';
        }
        offer.Sale_through__c = unitSaleIdMap.get(pst.Unit_Sale__c)
          .Sale_through__c;
      }
      if (pst.Type__c == 'Transfer') {
        Post_Sale_Transactions__c pstUpdate = new Post_Sale_Transactions__c();
        pstUpdate.Id = pst.Id;
        pstUpdate.Generate_offer_time_pst__c = System.now();
        pstsForUpdate.add(pstUpdate);
        offer.Type__c = 'Transfer';
        offer.Payment_Plan_Template__c = (unitSaleIdMap.get(pst.Unit_Sale__c))
          .Payment_Plan_Template__c;
        offer.Contact__c = pst.Transfer_To_Contact__c;
        offer.Unit__c = pst.From__c;
        offer.Account__c = pst.Transfer_To_Account__c;
        offer.Country__c = country.Id;
        offer.Document_Checklist__c = true;
        offer.Document_Uploaded__c = true;
        offer.Post_Sale_Transaction__c = pst.Id;
        offer.Status__c = 'New';
        offer.Transaction_Type__c = 'Sales';
        offer.Valid_from__c = Date.today();
        offer.Valid_to__c = Date.today() + 7;
        if (pst.Transfer_To_Account__c != null) {
          offer.Customer_Type__c = 'Corporate';
        } else {
          offer.Customer_Type__c = 'Individual';
        }
        offer.Sale_through__c = (unitSaleIdMap.get(pst.Unit_Sale__c))
          .Sale_through__c;
      }
      offers.add(offer);
    }
    try {
      insert offers;
      if (pstsForUpdate != null && pstsForUpdate.size() > 0) {
        update pstsForUpdate;
      }
    } catch (Exception e) {
      system.debug('Exception : ' + e.getMessage());
    }
    List<Offer__c> offersGeneratePaymentPlan = new List<Offer__c>();
    for (Offer__c offerGeneratePaymentPlan : offers) {
      if (offerGeneratePaymentPlan.Type__c == 'Transfer') {
        Offer__c updateOffer = new Offer__c();
        updateOffer.Id = offerGeneratePaymentPlan.Id;
        updateOffer.Genrate_Offer_Payment_Plan__c = 'Yes';
        offersGeneratePaymentPlan.add(updateOffer);
      }
    }
    try {
      if (
        offersGeneratePaymentPlan != null &&
        offersGeneratePaymentPlan.size() > 0
      ) {
        update offersGeneratePaymentPlan;
      }
    } catch (Exception e) {
      system.debug('Exception : ' + e.getMessage());
    }
  }
}