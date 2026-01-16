public with sharing class updateoffer {
    public static void updatetaxcode(Id offerId,Id taxCode)
    {
        offer__c triggeredoffer = new offer__c();
        triggeredoffer.id = offerId;
        triggeredoffer.Tax_Code__c = taxCode;
        update triggeredoffer;
    }
}