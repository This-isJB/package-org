public with sharing class LicenseConfig {
    
    private LicenseConfig() { }
    
    private static ILicenseConfigProvider provider = new LicenseConfigProvider();
    
    // Allows tests to inject mocks
    @TestVisible
    static void setProvider(ILicenseConfigProvider mockProvider) {
        provider = mockProvider;
    }
    
    
    
    public static String getSecret() {
        return provider.getSecret();
    }

    public static String getAdminEmail() {
        return provider.getAdminEmail();
    }
    
    
    public static void notifyAdmin(String message) {
        String adminEmail = getAdminEmail();
        if (String.isBlank(adminEmail)) {
            System.debug('⚠️ No admin email configured in License_Config__mdt');
            return;
        }

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new List<String>{ adminEmail });
        mail.setSubject('License Validation Failed');
        mail.setPlainTextBody('Your package license is invalid:\n\n' + message);
        Messaging.sendEmail(new List<Messaging.Email>{ mail });
    }
    
    public static void updateStatus(Boolean isValid, String message) {
        pfxisvs__License_Status__c status = pfxisvs__License_Status__c.getOrgDefaults();
        if (status == null) status = new pfxisvs__License_Status__c();
        status.Last_Validated__c = System.now();
        status.Last_Status__c = isValid ? 'VALID' : 'INVALID';
        status.Last_Message__c = message;
        upsert status;
    }

    public static pfxisvs__License_Status__c getStatus() {
        return pfxisvs__License_Status__c.getOrgDefaults();
    }
   
}