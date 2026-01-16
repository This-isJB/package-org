/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : 
 * @last modified on   : 05-21-2024
 * @last modified by   : SREERAM.R
 * @last modification  : 
**/
public with sharing class pauUnitSearchDataTable {
    /**
   * @description get units based using dynamic soql
   * @param unitType
   * @param bedrooms
   * @param minPrice
   * @param maxPrice
   * @param property
   * @param view
   * @param maxArea
   * @param minArea
   * @param floorNumber
   * @param furnishStatus
   * @param unitStatus
   * @param unitName
   * @return Database.query(query) returns list of units
   */
  @AuraEnabled(cacheable=true)
  public static List<Units__c> getPAUunits(
    String unitType,
    Integer bedrooms,
    Decimal minPrice,
    Decimal maxPrice,
    String property,
    String view,
    Decimal maxArea,
    Decimal minArea,
    Integer floorNumber,
    String furnishStatus,
    String unitStatus,
    String unitName
  ) {
    String unitTypeFilter = '%' + unitType + '%';
    String viewFilter = '%' + view + '%';
    String propertyFilter = '%' + property + '%';
    String furnishStatusFilter = '%' + furnishStatus + '%';
    String unitNameFilter = '%' + unitName + '%';

    String query = 'SELECT Id, Name, Type__c, Bedrooms__c, Unit_Price__c, Properties__r.Name, Unit_Price_Including_Tax__c, Properties__r.Property_Image_URL__c, View__c,Status__c, Total_Area__c, Floor__c, Furnishing_Status__c, Image__c, PropertyName__c, propertyImage__c, Tax_Value__c FROM Units__c WHERE Name != null';

    if (unitType != null) {
      query += ' AND Type__c LIKE :unitTypeFilter';
    }

    if (bedrooms != null) {
      query += ' AND Bedrooms__c = :bedrooms';
    }

    if (minPrice != null) {
      query += ' AND Unit_Price_Including_Tax__c >= :minPrice';
    }

    if (maxPrice != null) {
      query += ' AND Unit_Price_Including_Tax__c <= :maxPrice';
    }

    if (property != null) {
      query += ' AND Properties__r.Name LIKE :propertyFilter';
    }

    if (view != null) {
      query += ' AND View__c LIKE :viewFilter';
    }

    if (maxArea != null) {
      query += ' AND Total_Area__c <= :maxArea';
    }

    if (minArea != null) {
      query += ' AND Total_Area__c >= :minArea';
    }

    if (floorNumber != null) {
      query += ' AND Floor__c = :floorNumber';
    }

    if (furnishStatus != null) {
      query += ' AND Furnishing_Status__c LIKE :furnishStatusFilter';
    }

    if (unitName != null) {
      query += ' AND Name LIKE :unitNameFilter';
    }

    return Database.query(query);
  }

    /**
   * @description get units based using dynamic soql which are of status available
   * @param unitType
   * @param bedrooms
   * @param minPrice
   * @param maxPrice
   * @param property
   * @param view
   * @param maxArea
   * @param minArea
   * @param floorNumber
   * @param furnishStatus
   * @param unitStatus
   * @param unitName
   * @return Database.query(query) returns list of units
   */
  @AuraEnabled(cacheable=true)
  public static List<Units__c> getAvailableunits(
    String unitType,
    Integer bedrooms,
    Decimal minPrice,
    Decimal maxPrice,
    String property,
    String view,
    Decimal maxArea,
    Decimal minArea,
    Integer floorNumber,
    String furnishStatus,
    String unitStatus,
    String unitName
  ) {
    String unitTypeFilter = '%' + unitType + '%';
    String viewFilter = '%' + view + '%';
    String propertyFilter = '%' + property + '%';
    String furnishStatusFilter = '%' + furnishStatus + '%';
    String unitNameFilter = '%' + unitName + '%';
    String query = 'SELECT Id, Name, Type__c, Bedrooms__c, Unit_Price__c, Properties__r.Name, Unit_Price_Including_Tax__c, Properties__r.Property_Image_URL__c,View__c,Status__c,Total_Area__c,Floor__c,Furnishing_Status__c,Image__c,PropertyName__c,propertyImage__c,Tax_Value__c FROM Units__c WHERE Status__c = \'Available\'';

    if (unitType != null) {
      query += ' AND Type__c LIKE :unitTypeFilter';
    }

    if (bedrooms != null) {
      query += ' AND Bedrooms__c = :bedrooms';
    }

    if (minPrice != null) {
      query += ' AND Unit_Price_Including_Tax__c >= :minPrice';
    }

    if (maxPrice != null) {
      query += ' AND Unit_Price_Including_Tax__c <= :maxPrice';
    }

    if (property != null) {
      query += ' AND Properties__r.Name LIKE :propertyFilter';
    }

    if (view != null) {
      query += ' AND View__c LIKE :viewFilter';
    }

    if (maxArea != null) {
      query += ' AND Total_Area__c <= :maxArea';
    }

    if (minArea != null) {
      query += ' AND Total_Area__c >= :minArea';
    }

    if (floorNumber != null) {
      query += ' AND Floor__c = :floorNumber';
    }

    if (furnishStatus != null) {
      query += ' AND Furnishing_Status__c LIKE :furnishStatusFilter';
    }

    if (unitName != null) {
      query += ' AND Name LIKE :unitNameFilter';
    }

    return Database.query(query);
  }
  /**
   * @description get units based using dynamic soql which are of status blocked
   * @param unitType
   * @param bedrooms
   * @param minPrice
   * @param maxPrice
   * @param property
   * @param view
   * @param maxArea
   * @param minArea
   * @param floorNumber
   * @param furnishStatus
   * @param unitStatus
   * @param unitName
   * @return Database.query(query) returns list of units
   */
  @AuraEnabled(cacheable=true)
  public static List<Units__c> getunitsforUnblock(
    String unitType,
    Integer bedrooms,
    Decimal minPrice,
    Decimal maxPrice,
    String property,
    String view,
    Decimal maxArea,
    Decimal minArea,
    Integer floorNumber,
    String furnishStatus,
    String unitStatus,
    String unitName
  ) {
    String unitTypeFilter = '%' + unitType + '%';
    String viewFilter = '%' + view + '%';
    String propertyFilter = '%' + property + '%';
    String furnishStatusFilter = '%' + furnishStatus + '%';
    String unitNameFilter = '%' + unitName + '%';
    String query = 'SELECT Id, Name, Type__c, Bedrooms__c, Unit_Price__c, Properties__r.Name, Unit_Price_Including_Tax__c, Properties__r.Property_Image_URL__c,View__c,Status__c,Total_Area__c,Floor__c,Furnishing_Status__c,Image__c,PropertyName__c,propertyImage__c,Tax_Value__c FROM Units__c WHERE Status__c = \'Blocked\'';

    if (unitType != null) {
      query += ' AND Type__c LIKE :unitTypeFilter';
    }

    if (bedrooms != null) {
      query += ' AND Bedrooms__c = :bedrooms';
    }

    if (minPrice != null) {
      query += ' AND Unit_Price_Including_Tax__c >= :minPrice';
    }

    if (maxPrice != null) {
      query += ' AND Unit_Price_Including_Tax__c <= :maxPrice';
    }

    if (property != null) {
      query += ' AND Properties__r.Name LIKE :propertyFilter';
    }

    if (view != null) {
      query += ' AND View__c LIKE :viewFilter';
    }

    if (maxArea != null) {
      query += ' AND Total_Area__c <= :maxArea';
    }

    if (minArea != null) {
      query += ' AND Total_Area__c >= :minArea';
    }

    if (floorNumber != null) {
      query += ' AND Floor__c = :floorNumber';
    }

    if (furnishStatus != null) {
      query += ' AND Furnishing_Status__c LIKE :furnishStatusFilter';
    }

    if (unitName != null) {
      query += ' AND Name LIKE :unitNameFilter';
    }

    return Database.query(query);
  }

   /**
   * @description get units based using dynamic soql which are of status available or blocked
   * @param unitType
   * @param bedrooms
   * @param minPrice
   * @param maxPrice
   * @param property
   * @param view
   * @param maxArea
   * @param minArea
   * @param floorNumber
   * @param furnishStatus
   * @param unitStatus
   * @param unitName
   * @return Database.query(query) returns list of units
   */
  @AuraEnabled(cacheable=true)
  public static List<Units__c> getunitsforBlock(
    String unitType,
    Integer bedrooms,
    Decimal minPrice,
    Decimal maxPrice,
    String property,
    String view,
    Decimal maxArea,
    Decimal minArea,
    Integer floorNumber,
    String furnishStatus,
    String unitStatus,
    String unitName
  ) {
    String unitTypeFilter = '%' + unitType + '%';
    String viewFilter = '%' + view + '%';
    String propertyFilter = '%' + property + '%';
    String furnishStatusFilter = '%' + furnishStatus + '%';
    String unitNameFilter = '%' + unitName + '%';
    // String query = 'SELECT Id, Name, Type__c, Bedrooms__c, Unit_Price__c, Properties__r.Name, Unit_Price_Including_Tax__c, Properties__r.Property_Image_URL__c,View__c,Status__c,Total_Area__c,Floor__c,Furnishing_Status__c,Image__c,PropertyName__c,propertyImage__c,Tax_Value__c FROM Units__c WHERE Status__c = \'Blocked\'';
    String query = 'SELECT Id, Name, Type__c, Bedrooms__c, Unit_Price__c, Properties__r.Name, Unit_Price_Including_Tax__c, Properties__r.Property_Image_URL__c, View__c, Status__c, Total_Area__c, Floor__c, Furnishing_Status__c, Image__c, PropertyName__c, propertyImage__c, Tax_Value__c FROM Units__c WHERE Status__c IN (\'Available\', \'Blocked\')';

    if (unitType != null) {
      query += ' AND Type__c LIKE :unitTypeFilter';
    }

    if (bedrooms != null) {
      query += ' AND Bedrooms__c = :bedrooms';
    }

    if (minPrice != null) {
      query += ' AND Unit_Price_Including_Tax__c >= :minPrice';
    }

    if (maxPrice != null) {
      query += ' AND Unit_Price_Including_Tax__c <= :maxPrice';
    }

    if (property != null) {
      query += ' AND Properties__r.Name LIKE :propertyFilter';
    }

    if (view != null) {
      query += ' AND View__c LIKE :viewFilter';
    }

    if (maxArea != null) {
      query += ' AND Total_Area__c <= :maxArea';
    }

    if (minArea != null) {
      query += ' AND Total_Area__c >= :minArea';
    }

    if (floorNumber != null) {
      query += ' AND Floor__c = :floorNumber';
    }

    if (furnishStatus != null) {
      query += ' AND Furnishing_Status__c LIKE :furnishStatusFilter';
    }

    if (unitName != null) {
      query += ' AND Name LIKE :unitNameFilter';
    }

    return Database.query(query);
  }
}