trigger licenseTestTrigger on pfxisvs__License_Test__c (after insert,after update) {
	
     if (Trigger.isAfter && Trigger.isInsert) {
        LicenseTestHandler.runValidation(Trigger.new);    
     }
   
}