public with sharing class queryTaxRule {
    public static Map<Tax_Rule_Master__c, List<Tax_Rules__c>> queryTaxRules(List<Tax_Rule_Master__c> taxRuleMasters)
    {
        Map<Tax_Rule_Master__c, List<Tax_Rules__c>> taxSet = new Map<Tax_Rule_Master__c, List<Tax_Rules__c>>();
        List<Id> taxRuleMasterIds = new List<Id>();
        for(Tax_Rule_Master__c taxRuleMaster : taxRuleMasters)
        {
            taxRuleMasterIds.add(taxRuleMaster.Id);
        }
        list<Tax_Rules__c> taxRules = [Select Id,Name,Tax_Rule_Master__c,Entity__c,Operator__c,Value__c,Condition_Type__c,Primary_Field__c,Field_Type__c,Rule_Order__c,Related_Rule__c,Field_Name__c FROM Tax_Rules__c where Tax_Rule_Master__c in:taxRuleMasterIds ORDER BY Rule_Order__c ASC];
        for (Tax_Rule_Master__c taxRuleMaster : taxRuleMasters) {
            List<Tax_Rules__c> relatedTaxRules = new List<Tax_Rules__c>();
            for (Tax_Rules__c taxRule : taxRules) {
                if (taxRule.Tax_Rule_Master__c == taxRuleMaster.Id) {
                    relatedTaxRules.add(taxRule);
                }
            }
            taxSet.put(taxRuleMaster, relatedTaxRules);
        }
        return taxSet;           
}
}