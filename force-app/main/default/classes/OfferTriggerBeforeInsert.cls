/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 11-13-2025
 * @last modified by  : SREERAM.R
**/
public with sharing class OfferTriggerBeforeInsert implements TriggerAction.BeforeInsert{

    public void beforeInsert(List<Offer__c> newOffers){

        try {
            LicenseValidationService.validateLicense();
        } catch (LicenseValidationService.LicenseException ex) {
            for (Offer__c offer : newOffers) {
                offer.addError(ex.getMessage());
            }
            return;
        }

    }
}