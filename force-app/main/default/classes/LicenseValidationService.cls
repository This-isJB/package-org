/**
 * @module            : Real_Estate_Module
 * @description       : License expiry date
 * @namespace         : pfxisvs
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 11-12-2025
 * @last modified by  : SREERAM.R
 **/
public with sharing class LicenseValidationService {

    public static void validateLicense() {
        License_Expiry_Control__mdt licenseConfig = [
            SELECT pfxisvs__License_Expiry_Date__c
            FROM License_Expiry_Control__mdt
            WHERE DeveloperName = 'License_Expiry_Date_Value'
            LIMIT 1
        ];

        if (licenseConfig == null || licenseConfig.pfxisvs__License_Expiry_Date__c == null) {
            throw new LicenseException('License configuration is missing or invalid.');
        }

        if (licenseConfig.pfxisvs__License_Expiry_Date__c < Date.today()) {
            throw new LicenseException('License has expired. Please contact the administrator.');
        }
    }

    public class LicenseException extends Exception {}
}