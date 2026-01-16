public with sharing class LicenseKeyGeneratorService {

    public class GenResult {
        @AuraEnabled public Boolean success;
        @AuraEnabled public String message;
        @AuraEnabled public String activationKey;
        @AuraEnabled public Id licenseId;
    }

    // Build payload + signature, update Signature__c on Product_License__c and return activation key
    @AuraEnabled
    public static GenResult generateLicense(LicenseRequest req) {
        
        if (req == null) throw new AuraHandledException('LicenseRequest required.');
        GenResult res = new GenResult();
        try {
            if (String.isBlank(req.OrgId)) throw new AuraHandledException('customerOrgId required');
            /*Date startDate = Date.valueOf(startDateStr);
            Date endDate = Date.valueOf(endDateStr);
            System.debug('Start Date is ' + startDate);*/
            if (req.EndDate < req.StartDate) throw new AuraHandledException('endDate must be >= startDate');

            Product_License_c__c lic;
            if (req.UpdateExisting && !String.isBlank(req.OrgId)) {
                List<Product_License_c__c> found = [SELECT Id,Name FROM Product_License_c__c WHERE Name = :req.OrgId LIMIT 1];
                if (!found.isEmpty())
                	lic = found[0];
            }
            
            if (lic == null) {
                lic = new Product_License_c__c();
                lic.Name = req.OrgId;
        	}
            
            	lic.Max_User_Count__c = req.LicensedUsers;
                lic.Start_Date__c = req.StartDate;
                lic.End_Date__c = req.EndDate;
                lic.Status__c = (Date.today() > req.EndDate) ? 'Expired' : 'Active';
            
            
                /*if (!found.isEmpty()) {
                    lic = found[0];
                    lic.Max_User_Count__c = req.LicensedUsers;
                    lic.Start_Date__c = req.StartDate;
                    lic.End_Date__c = req.EndDate;
                    lic.Status__c = (Date.today() > req.EndDate) ? 'Expired' : 'Active';
                    update lic;
                } else {
                    lic = new Product_License_c__c(
                        Name = customerOrgId,
                        Max_User_Count__c = maxUsers,
                        Start_Date__c = Date.valueOf(formatDate(startDate)),
                        End_Date__c = Date.valueOf(formatDate(endDate)),
                        Status__c = (Date.today() > endDate) ? 'Expired' : 'Active'
                    );
                    insert lic;
                }
            } else {
                system.debug('Start Date is ' + startDate);
                lic = new Product_License_c__c(
                    Name = customerOrgId,
                    Max_User_Count__c = maxUsers,
                    Start_Date__c = startDate,
                    End_Date__c = endDate,
                    Status__c = (Date.today() > endDate) ? 'Expired' : 'Active'
                );
                insert lic;
            }
			*/
            // payload + signature
            String payload = LicenseKeyUtils.buildPayload(lic.Name, lic.Max_User_Count__c, lic.Start_Date__c, lic.End_Date__c);
            String signature = LicenseKeyUtils.sign(payload);

           

            String activationKey = LicenseKeyUtils.encodeActivation(payload, signature);
            
            lic.License_Key__c = activationKey;
        	lic.Signature__c = signature;
        	//lic.Active__c = true;

        	if (lic.Id == null) 
                insert lic; 
            else 
                update lic;

            res.success = true;
            res.message = 'License record created and activation key generated';
            res.activationKey = activationKey;
            res.licenseId = lic.Id;
            return res;
        } catch (Exception ex) {
            res.success = false; res.message = ex.getMessage(); return res;
        }
    }
    
    private static String formatDate(Date d) {
        if (d == null) return '';
        return DateTime.newInstance(d, Time.newInstance(0, 0, 0, 0)).format('dd/MM/yyyy');
    }
}