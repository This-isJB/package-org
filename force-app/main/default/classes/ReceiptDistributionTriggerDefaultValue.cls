/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-21-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class ReceiptDistributionTriggerDefaultValue implements TriggerAction.BeforeInsert{
    public void beforeInsert(List<receipt_distributions__c> newreceiptdistributions){
        list<Id> unitSaleIds = new list<Id>();
        for(receipt_distributions__c receiptDistribution : newreceiptdistributions){
            unitSaleIds.add(receiptDistribution.Unit_Sale__c);
        }
        list<Unit_Sale__c> unitSales = [SELECT ID,Corporate_customer__c,Primary_Contact__c,Unit__c,Unit__r.Project__c
        FROM Unit_Sale__c
        WHERE ID IN : unitSaleIds
        WITH USER_MODE ];
        Map<Id,Unit_Sale__c> mapUnitSale = new Map<Id,Unit_Sale__c>();
        for(Unit_Sale__c unitSale : unitSales){
        mapUnitSale.put(unitSale.Id,unitSale);
        }
        Unit_Sale__c unitSale =new Unit_Sale__c();
        for(receipt_distributions__c receiptDistribution : newreceiptdistributions){
            unitSale = mapUnitSale.get(receiptDistribution.Unit_Sale__c);
            receiptDistribution.Account__c = unitSale.Corporate_customer__c;
            receiptDistribution.Contact__c = unitSale.Primary_Contact__c;
            receiptDistribution.Project__c = unitSale.Unit__r.Project__c;
            receiptDistribution.Unit_Sale__c = unitSale.Id;
            receiptDistribution.Units__c = unitSale.Unit__c;
        }
    }
}