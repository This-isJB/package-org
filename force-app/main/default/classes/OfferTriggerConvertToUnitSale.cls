/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 11-13-2025
 * @last modified by  : SREERAM.R
 **/
public with sharing class OfferTriggerConvertToUnitSale implements TriggerAction.AfterUpdate {
  public void afterUpdate(
    List<Offer__c> newOffers,
    List<Offer__c> oldOffers
  ) {


        try {
            LicenseValidationService.validateLicense();
        } catch (LicenseValidationService.LicenseException ex) {
            for (Offer__c offer : newOffers) {
                offer.addError(ex.getMessage());
            }
            return;
        }


    Map<Id, Offer__c> oldOffersMap = new Map<Id, Offer__c>();
    for (Offer__c offer : oldOffers) {
      oldOffersMap.put(offer.Id, offer);
    }
    system.debug('Inside offerTriggerHelper.convertToUnitSale');
    SObject oldOffer = new Offer__c();
    List<Offer__c> offersConvertToUnitSale = new List<Offer__c>();
    for (Offer__c varOffer : newOffers) {
      oldOffer = oldOffersMap.get(varOffer.Id);
      if (
        varOffer.Convert_to_unit_sale_flag__c == true &&
        oldOffer.get('Convert_to_unit_sale_flag__c') != true
      ) {
        offersConvertToUnitSale.add(varOffer);
      }
    }
    if (offersConvertToUnitSale != null && offersConvertToUnitSale.size() > 0) {
      offerConvertToUnitSaleHelper.convertToUnitSaleHelper(
        offersConvertToUnitSale
      );
    }
  }
}