/**
 * @module            : Real_Estate_Module
 * @description       : get units and other records for unit search and preference unit search
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : UNIT SEARCH
 * @last modified on  : 05-27-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class UnitsearchDynamicSoql {
  //get filter class
  @AuraEnabled(cacheable=true)
  public static FilterValues getFilterValues() {
    return new FilterValues();
  }
  /**
   * @description get units based using dynamic soql
   * @param filterValues wrapper class for filter variables
   * @return Database.query(query) returns list of units
   */
  @AuraEnabled(cacheable=true)
  public static List<Units__c> getunits(FilterValues filterValues) {
    try {
      String unitTypeFilter = '%' + filterValues.unitType + '%';
      String viewFilter = '%' + filterValues.view + '%';
      String propertyFilter = '%' + filterValues.property + '%';
      String projectFilter = '%' + filterValues.project + '%';
      String furnishStatusFilter = '%' + filterValues.furnishStatus + '%';
      String unitNameFilter = '%' + filterValues.unitName + '%';
      Integer bedroomFilter = filterValues.bedrooms;
      Decimal minPriceFilter = filterValues.minPrice;
      Decimal maxPriceFilter = filterValues.maxPrice;
      Decimal minAreaFilter = filterValues.minArea;
      Decimal maxAreaFilter = filterValues.maxArea;
      Integer floorNumberFilter = filterValues.floorNumber;
      String query = 'SELECT Id, Name, Type__c, Bedrooms__c,Status__c, Unit_Price__c, Properties__r.Name, Unit_Price_Including_Tax__c, Properties__r.Property_Image_URL__c,View__c,Total_Area__c,Floor__c,Furnishing_Status__c,Image__c,PropertyName__c,propertyImage__c,Tax_Value__c,Project__c,Project_Name__c,Project__r.Name FROM Units__c WHERE Status__c = \'Available\' AND Type__c != \'Parking\'';
      if (filterValues.unitType != null) {
        query += ' AND Type__c LIKE :unitTypeFilter';
      }
      if (filterValues.bedrooms != null) {
        query += ' AND Bedrooms__c = :bedroomFilter';
      }
      if (filterValues.minPrice != null) {
        query += ' AND Unit_Price_Including_Tax__c >= :minPriceFilter';
      }
      if (filterValues.maxPrice != null) {
        query += ' AND Unit_Price_Including_Tax__c <= :maxPriceFilter';
      }
      if (filterValues.property != null) {
        query += ' AND Properties__r.Name LIKE :propertyFilter';
      }
      if (filterValues.project != null) {
        query += ' AND Project__r.Name LIKE :projectFilter';
      }
      if (filterValues.view != null) {
        query += ' AND View__c LIKE :viewFilter';
      }
      if (filterValues.maxArea != null) {
        query += ' AND Total_Area__c <= :maxAreaFilter';
      }
      if (filterValues.minArea != null) {
        query += ' AND Total_Area__c >= :minAreaFilter';
      }
      if (filterValues.floorNumber != null) {
        query += ' AND Floor__c = :floorNumberFilter';
      }
      if (filterValues.furnishStatus != null) {
        query += ' AND Furnishing_Status__c LIKE :furnishStatusFilter';
      }
      if (filterValues.unitName != null) {
        query += ' AND Name LIKE :unitNameFilter';
      }
      query += ' ORDER BY Name ASC NULLS LAST';
      return Database.query(query);
    } catch (Exception e) {
      throw e;
    }
  }
}