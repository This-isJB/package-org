@IsTest
public class LicenseTestHandlerTest {
    
    // Mock validator
    private class MockValidator implements LicenseTestHandler.ILicenseValidator {
        private Boolean validFlag;
        private String message;
        MockValidator(Boolean v, String m) { validFlag = v; message = m; }
        public LicenseFacade.LicenseResult validate(Boolean forceCheck) {
            return new LicenseFacade.LicenseResult(validFlag, message);
        }
    }

    @IsTest
    static void testValidLicense() {
        // Inject mock valid license
        LicenseTestHandler.setValidatorForTest(new MockValidator(true, 'Valid License'));

        Test.startTest();
        insert new pfxisvs__License_Test__c(Name='Test Record');
        Test.stopTest();

        // No exception expected
        LicenseTestHandler.resetValidator();
    }

    @IsTest
    static void testInvalidLicense() {
        // Inject mock invalid license
        LicenseTestHandler.setValidatorForTest(new MockValidator(false, 'License Invalid'));

        Test.startTest();
        try {
            insert new pfxisvs__License_Test__c(Name='Bad Record');
            System.assert(false, 'Expected LicenseException');
        } catch (LicenseException ex) {
            System.assertEquals('License Invalid', ex.getMessage());
        }
        Test.stopTest();

        LicenseTestHandler.resetValidator();
    }
}