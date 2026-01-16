public with sharing class queryTaxRuleMasters {
    public static List<Tax_Rule_Master__c> queryTaxRuleMaster(Id offerId)
    {
        string triggerofferid = '\'' + offerId + '\'';
        offer__c offer = [Select Transaction_Type__c,Country__c from offer__c where id = :offerId Limit 1];
        string transactionType = offer.Transaction_Type__c;
        string Country = offer.Country__c;
        List<Tax_Rule_Master__c> taxRuleMaters = new List<Tax_Rule_Master__c>();
        taxRuleMaters = [Select Country__c,Name,Status__c,Tax_Code__c,Transaction_Type__c from Tax_Rule_Master__c where Country__c = :Country and Transaction_Type__c = :transactionType];
        return taxRuleMaters;
    }
}