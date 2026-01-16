public with sharing class LicenseTestHandler {
    
    // Interface for dependency injection (makes testing easy)
    public interface ILicenseValidator {
        LicenseFacade.LicenseResult validate(Boolean forceCheck);
    }

    // Default implementation uses real LicenseFacade
    public class DefaultValidator implements ILicenseValidator {
        public LicenseFacade.LicenseResult validate(Boolean forceCheck) {
            return LicenseFacade.validate(forceCheck);
        }
    }

    // Holds reference to current validator (can be swapped in tests)
    @TestVisible
    private static ILicenseValidator validator = new DefaultValidator();

    public static void setValidatorForTest(ILicenseValidator v) {
        validator = v;
    }

    public static void resetValidator() {
        validator = new DefaultValidator();
    }

    // Main method called from trigger
    public static void runValidation(List<pfxisvs__License_Test__c> records) {
        LicenseFacade.LicenseResult res = validator.validate(false);
        if (!res.isValid) {
            // Throw friendly error so subscriber won’t see stack trace
            throw new LicenseException(res.message);
        }
    }
}