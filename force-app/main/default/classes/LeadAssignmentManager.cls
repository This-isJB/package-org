/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-12-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class LeadAssignmentManager implements TriggerAction.AfterUpdate{
    public void afterUpdate(List<Lead> updatedLeadList,List<Lead> oldUpdatedLeadList){
        List<Lead> b2CList = new List<Lead>();
        List<Lead> b2CVipList = new List<Lead>();
        List<Lead> b2G2CList = new List<Lead>();
        Map<Id,Lead> oldUpdatedLeadMap = new Map<Id,Lead>();
        for(Lead ld : oldUpdatedLeadList){
            oldUpdatedLeadMap.put(ld.Id,ld);
        }
        for(Lead ld : updatedLeadList){
            Lead oldLead = oldUpdatedLeadMap.get(ld.Id);
            if(ld.pfxisvs__Type__c =='B2C' && ld.pfxisvs__Qualified__c == 'Yes' && oldLead.pfxisvs__Qualified__c == 'No'){
                b2CList.add(ld);  
            }
            //if(ld.pfxisvs__Type__c =='B2G2C' && ld.pfxisvs__User_Created__c == 'Yes' && oldLead.pfxisvs__User_Created__c == 'No'){
            //    b2G2CList.add(ld);
            //}
        }
        if(b2CList != null && b2CList.size() > 0){
            pfxisvs.LeadAssignmentUpdate.roundRobinAssignment(b2CList);
        }
        //if(b2G2CList != null && b2G2CList.size() > 0){
        //    pfxisvs.LeadAssignment.roundRobinAssignment(b2G2CList);
        //}
    }
}