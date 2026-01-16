/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-23-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class TemplateItemTriggerPercentageValidation implements TriggerAction.BeforeInsert {
  public void beforeInsert(
    List<Template_Item__c> newTemplateItems
  ) {
      for (Template_Item__c templateItem : newTemplateItems) {
        if (templateItem.Percentage__c > 100) {
          templateItem.addError('Percentage cannot exceed 100%');
        }
      }
      Set<Id> templateIds = new Set<Id>();
      Set<Id> itemNameIds = new Set<Id>();
      for (Template_Item__c templateItem : newTemplateItems) {
        templateIds.add(templateItem.Payment_Plan_Template__c);
        itemNameIds.add(templateItem.Item_Name__c);
      }
      Map<Id, Decimal> templateIdToTotalPercentage = new Map<Id, Decimal>();
      if (!templateIds.isEmpty()) {
        for (AggregateResult result : [
          SELECT Payment_Plan_Template__c, SUM(Percentage__c) totalPercentage
          FROM Template_Item__c
          WHERE
            Payment_Plan_Template__c IN :templateIds
            AND Item_Name__c IN :itemNameIds
          GROUP BY Payment_Plan_Template__c
        ]) {
          templateIdToTotalPercentage.put(
            (Id) result.get('pfxisvs__Payment_Plan_Template__c'),
            (Decimal) result.get('totalPercentage')
          );
        }
      }
      for (Template_Item__c templateItem : newTemplateItems) {
        Decimal existingTotalPercentage = templateIdToTotalPercentage.containsKey(
            templateItem.Payment_Plan_Template__c
          )
          ? templateIdToTotalPercentage.get(
              templateItem.Payment_Plan_Template__c
            )
          : 0;
        if (existingTotalPercentage + templateItem.Percentage__c > 100) {
          templateItem.addError('Total percentage exceeds 100%');
        }
      }
  }
}