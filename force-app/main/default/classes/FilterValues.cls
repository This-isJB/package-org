/**
 * @module            : Real_Estate_Module
 * @description       : wrapper class for filter type in unit search
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : Unit Search
 * @last modified on  : 05-27-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class FilterValues {
  /**
   * @description unit Type
   */
  @AuraEnabled
  public String unitType { get; set; }

  /**
   * @description number of bedrooms
   */
  @AuraEnabled
  public Integer bedrooms { get; set; }

  /**
   * @description min Price for the unit
   */
  @AuraEnabled
  public Decimal minPrice { get; set; }

  /**
   * @description max Price for the unit
   */
  @AuraEnabled
  public Decimal maxPrice { get; set; }

  /**
   * @description property record id
   */
  @AuraEnabled
  public String property { get; set; }
    
  /**
   * @description property record id
   */
  @AuraEnabled
  public String project { get; set; }    

  /**
   * @description unit view
   */
  @AuraEnabled
  public String view { get; set; }

  /**
   * @description max Area of the unit
   */
  @AuraEnabled
  public Decimal maxArea { get; set; }

  /**
   * @description min Area of the unit
   */
  @AuraEnabled
  public Decimal minArea { get; set; }

  /**
   * @description floor Number of the unit
   */
  @AuraEnabled
  public Integer floorNumber { get; set; }

  /**
   * @description furnish Status of the unit
   */
  @AuraEnabled
  public String furnishStatus { get; set; }

  /**
   * @description status of the unit
   */
  @AuraEnabled
  public String unitStatus { get; set; }

  /**
   * @description unit name
   */
  @AuraEnabled
  public String unitName { get; set; }
}