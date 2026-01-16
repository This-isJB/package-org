/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 11-12-2025
 * @last modified by  : SREERAM.R
 **/
public with sharing class OfferTriggerGeneratePaymentPlan implements TriggerAction.AfterUpdate {
  public void afterUpdate(List<Offer__c> newOffers, List<Offer__c> oldOffers) {
    Map<Id, Offer__c> oldOffersMap = new Map<Id, Offer__c>();
    for (Offer__c offer : oldOffers) {
      oldOffersMap.put(offer.Id, offer);
    }
    SObject oldOffer = new Offer__c();
    List<Offer__c> offerGeneratePaymentPlan = new List<Offer__c>();
    List<Id> transferOfferIds = new List<Id>();

    //License Expiry Date Control
    try {
        LicenseValidationService.validateLicense();
    } catch (LicenseValidationService.LicenseException ex) {
         for (Offer__c offer : newOffers) {
             offer.addError(ex.getMessage());
         }
    return;
    }

    for (Offer__c varOffer : newOffers) {
      oldOffer = oldOffersMap.get(varOffer.Id);
      if (
        varOffer.Generate_Payment_Plan_Flag__c == true &&
        oldOffer.get('Generate_Payment_Plan_Flag__c') != true
      ) {
        offerGeneratePaymentPlan.add(varOffer);
        if (varOffer.Type__c == 'Transfer') {
          transferOfferIds.add(varOffer.Id);
        }
      }
    }
    if (
      offerGeneratePaymentPlan != null &&
      offerGeneratePaymentPlan.size() > 0
    ) {
      offerGeneratePaymentPlanHelper.GeneratePaymentPlanHelper(
        offerGeneratePaymentPlan
      );
    }
    if (transferOfferIds != null && transferOfferIds.size() > 0) {
      offerGeneratePaymentPlanHelper.transferAdminFeeCreation(transferOfferIds);
    }
  }
}