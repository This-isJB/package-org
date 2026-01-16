/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-13-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class LeadAppend implements TriggerAction.AfterUpdate{
    public void afterUpdate(List<Lead> updatedLeadList,List<Lead> oldUpdatedLeadList) {
        Map<Id,Lead> oldUpdatedLeadMap = new Map<Id,Lead>();
        for(Lead ld : oldUpdatedLeadList){
            oldUpdatedLeadMap.put(ld.Id,ld);
        }
        List<Lead> appenLeads = new List<Lead>();
       for(Lead ld : updatedLeadList){
            if(ld.pfxisvs__Append__c == 'Yes' && oldUpdatedLeadMap.get(ld.Id).pfxisvs__Append__c != 'Yes'){
                appenLeads.add(ld);
            }
       }
       if(appenLeads.size() > 0 && appenLeads != null){
        pfxisvs.AppendLeadHandler.copyUnitPreferences(appenLeads);
       } 
    }
}