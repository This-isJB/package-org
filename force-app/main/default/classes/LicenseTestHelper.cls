public  with sharing class LicenseTestHelper {

    private class FriendlyLicenseException extends Exception {}
    
	 public static void LicenseTestHelperMethod(List<License_Test__c> licenseTestList) {
    
     LicenseFacade.LicenseResult res = LicenseFacade.validate(false); 
      if(!res.isValid){
          //ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, res.message));
           throw new FriendlyLicenseException(res.message);
          //throw new LicenseException(res.message);     
          }    
    
     }
}