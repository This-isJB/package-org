/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : 
 * @last modified on   : 05-18-2024
 * @last modified by   : SREERAM.R
 * @last modification  : 
**/
public with sharing class pstDefaultValueHelper {
  public pstDefaultValueHelper() {
    system.debug('Inside pstDefaultValueHelper constructor');
  }

  public static void defaultValuesForPst(
    List<Post_Sale_Transactions__c> pstToBeInserted
  ) {
    system.debug('Inside pstDefaultValueHelper.defaultValuesForPst');
    map<id, Post_Sale_Transactions__c> unitSalePSTMap = new Map<id, Post_Sale_Transactions__c>();
    set<Id> unitSaleIds = new Set<Id>();
    for (Post_Sale_Transactions__c pst : pstToBeInserted) {
      unitSalePSTMap.put(pst.Unit_Sale__c, pst);
      unitSaleIds.add(pst.Unit_Sale__c);
    }
    list<Unit_Sale__c> pstUnitSales = [
      SELECT
        Id,
        Corporate_customer__c,
        Primary_Contact__c,
        Unit__c,
        Project__r.Administration_Fee__c,
        Property__r.Admin_Fee__c
      FROM Unit_Sale__c
      WHERE Id IN :unitSaleIds
    ];
    for (Unit_Sale__c unitSale : pstUnitSales) {
      Post_Sale_Transactions__c pstupdate = new Post_Sale_Transactions__c();
      pstupdate = unitSalePSTMap.get(unitSale.Id);
      pstupdate.Customer_Account__c = unitSale.Corporate_customer__c;
      pstupdate.Customer_Contact__c = unitSale.Primary_Contact__c;
      pstupdate.From__c = unitSale.Unit__c;
      if (unitSale.Property__r.Admin_Fee__c != null) {
        pstupdate.Admin_Fee__c = unitSale.Property__r.Admin_Fee__c;
      } else if (unitSale.Project__r.Administration_Fee__c != null) {
        pstupdate.Admin_Fee__c = unitSale.Project__r.Administration_Fee__c;
      } else {
        pstupdate.Admin_Fee__c = 0;
      }
    }
  }
}