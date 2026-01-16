/**
 * @module             : Real_Estate_Module
 * @description        :get field set to display in json format
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Unit Search
 * @last modified on   : 05-26-2024
 * @last modified by   : SREERAM.R
 **/
public class UnitSearchFieldListPreferenceSearch {
  /**
   * @description Method used to get field set used to display
   * @param sObjectName pass the sobject name
   * @param fieldSetName pass the field set name
   * @return returns JSON text with names and api names of columns to display
   */
  @AuraEnabled(cacheable=true)
  public static String getFieldSet(String sObjectName, String fieldSetName) {
    String result = '';
    try {
      SObjectType objToken = Schema.getGlobalDescribe().get(sObjectName);
      Schema.DescribeSObjectResult d = objToken.getDescribe();
      Map<String, Schema.FieldSet> fieldSetMap = d.fieldSets.getMap();
      if (fieldSetMap.containsKey(fieldSetName)) {
        for (
          Schema.FieldSetMember f : fieldSetMap.get(fieldSetName).getFields()
        ) {
          if (String.isNotBlank(result)) {
            result += ',';
          }
          if (f.getLabel() == 'propertyImage') {
            String jsonPart = '{';
            jsonPart += '"label":"' + 'Property Picture' + '",';
            jsonPart += '"type":"customPictureType",';
            jsonPart +=
              '"typeAttributes": { "pictureUrl": { "fieldName":"' +
              'propertyImage__c' +
              '" } },';
            jsonPart += '"cellAttributes": { "alignment": "center" }';
            jsonPart += '}';
            result += jsonPart;
          } else {
            String jsonPart = '{';
            jsonPart += '"label":"' + (f.getLabel()) + '",';
            jsonPart += '"name":"' + f.getFieldPath() + '"';
            jsonPart += '}';
            result += jsonPart;
          }
        }
      }
    } catch (Exception ex) {
      result += ex.getLineNumber() + ' : ' + ex.getMessage();
    }
    return '[' + result + ']';
  }
}