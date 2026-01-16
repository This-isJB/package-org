trigger ProductLicenseTrigger on pfxisvs__Product_License_c__c (before insert, before update) {
    if (LicenseUpdateContext.isBypass()) return;
    ProductLicenseHandler.validate(Trigger.new);
}