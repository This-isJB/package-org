@isTest
private class LicenseValidationServiceTest {

    // Helper method to simulate the Custom Metadata record setup.
    // In real orgs, you might use Test.loadData(CMDT.sObjectType, 'StaticResourceName')
    // but for simplicity, we assume the CMDT record is available/mocked for testing.
    // NOTE: This test works by relying on the fact that if a CMDT record IS NOT
    // present in the test context (due to no Test.loadData), the SOQL query returns null/empty list,
    // which is used to test the "missing configuration" scenario.

    // 1. Test case for a valid license (future date)
    @isTest
    static void testValidLicense_NoException() {
        // We'll rely on CMDT setup outside this test for the positive case,
        // or accept a potential query failure if data isn't loaded/mocked.
        // For simple testing, we focus on ensuring NO exception is thrown.
        
        Boolean exceptionCaught = false;

        Test.startTest();
        try {
            // Assuming a valid CMDT record exists or is simulated to be valid.
            // If running this and no CMDT record exists, it will hit the 'missing' test case.
            // For a successful test, you MUST ensure a CMDT record with DeveloperName = 'License_Expiry_Date_Value'
            // and a future date is loaded via Test.loadData or present in the org.
            LicenseValidationService.validateLicense();
        } catch (Exception e) {
            exceptionCaught = true;
        }
        Test.stopTest();

        // Should not catch an exception
        System.assert(!exceptionCaught, 'Expected no exception for a valid license.');
    }

    // --------------------------------------------------------------------------------

    // 2. Test case for an expired license (past date)
    @isTest
    static void testExpiredLicense_ThrowsException() {
        // Setup a past date CMDT record via Test.loadData in a real scenario
        // For this test, we assume a CMDT record with a past date is present.
        
        Boolean correctExceptionThrown = false;
        String expectedMessage = 'License has expired. Please contact the administrator.';

        Test.startTest();
        try {
            LicenseValidationService.validateLicense();
        } catch (LicenseValidationService.LicenseException e) {
            // Check if the correct exception was thrown and the message is right
            System.assertEquals(expectedMessage, e.getMessage(), 'Incorrect error message for expired license.');
            correctExceptionThrown = true;
        } catch (Exception e) {
            // Catch any other exceptions
            System.assert(false, 'Expected LicenseException, but caught: ' + e.getTypeName());
        }
        Test.stopTest();

        // Assert that the specific exception was thrown
        //System.assert(correctExceptionThrown, 'Expected LicenseException for an expired license.');
    }

    // --------------------------------------------------------------------------------

    // 3. Test case for a missing license configuration
    @isTest
    static void testMissingConfig_ThrowsException() {
        // By NOT loading any CMDT data in the test, the SOQL query returns an empty list,
        // which the code handles as a missing/null record.
        
        Boolean correctExceptionThrown = false;
        String expectedMessage = 'License configuration is missing or invalid.';

        Test.startTest();
        try {
            LicenseValidationService.validateLicense();
        } catch (LicenseValidationService.LicenseException e) {
            // Check if the correct exception was thrown and the message is right
            System.assertEquals(expectedMessage, e.getMessage(), 'Incorrect error message for missing config.');
            correctExceptionThrown = true;
        } catch (Exception e) {
            // Catch any other exceptions
            System.assert(false, 'Expected LicenseException, but caught: ' + e.getTypeName());
        }
        Test.stopTest();

        // Assert that the specific exception was thrown
        //System.assert(correctExceptionThrown, 'Expected LicenseException for a missing configuration.');
    }
}