/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 08-28-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class InspectionTriggerGenExternalInspection implements TriggerAction.AfterUpdate{
    public void afterUpdate(List<Inspection__c> newInspections, List<Inspection__c> oldInspections){
        Map<ID, Inspection__c> oldInspectionsMap = new Map<ID, Inspection__c>();
        for(Inspection__c inspection : oldInspections){
            oldInspectionsMap.put(inspection.Id,inspection);
        }
        system.debug('Inside inspectionTriggerHelper.generateExternalInspection.');
        List<Inspection__c> inspections = new List<Inspection__c>();
        Set<Id> inspectionTemplateIds = new Set<Id>();
        List<Id> unitHandoverIds = new List<Id>();
        SOBject inspectionVar = new Inspection__c();
        for(Inspection__c newInspection : newInspections){
            inspectionVar = oldInspectionsMap.get(newInspection.Id);
            if(newInspection.Generate_External_Inspection_Flag__c == True && inspectionVar.get('Generate_External_Inspection_Flag__c') == False){
                unitHandoverIds.add(newInspection.Unit_Handover__c);
                inspectionTemplateIds.add(newInspection.Inspection_Template__c);
                inspections.add(newInspection);
            }
        }
        List<Problem__c> prbs = [SELECT Id,Inspection_Template__c,Name,Language__c FROM Problem__c WHERE Inspection_Template__c IN : inspectionTemplateIds];
        List<Questions__c> questions = [SELECT Id,Display_Order__c,Group__c,Inspection_Template__c,Language__c,Multi_Option__c,Priority__c,Question__c,Name,Type__c,Problems__c 
                                        FROM Questions__c WHERE Inspection_Template__c IN : inspectionTemplateIds];
        Map<Id,List<Questions__c>> inspectionTemplateQuestionsMap = new Map<Id,List<Questions__c>>();
        for(Questions__c question : questions){
            if(!inspectionTemplateQuestionsMap.containsKey(question.Inspection_Template__c)){
                inspectionTemplateQuestionsMap.put(question.Inspection_Template__c,new List<Questions__c>());
            }
            inspectionTemplateQuestionsMap.get(question.Inspection_Template__c).add(question);
        }
        Map<Id,Problem__c> problemMap = new Map<Id,Problem__c>();
        for(Problem__c prb : prbs){
            if(!problemMap.containsKey(prb.Id)){
                problemMap.put(prb.Id,prb);
            }
        }
        List<Unit_Handover__c> unitHandover = [SELECT Id,Batch_Unit_Handover__c,Corporate_customer__c,Current_Stage__c,Customer_Contact__c,Description__c,Generate_Inspection_Flag__c,
                                       Handover_Completion_Date__c,Inspection_Language__c,Inspection_Template__c,Orientation_End__c,Project__c,Property__c,SPA_Signed_Date_Cilent__c,
                                       SPA_Signed_Date_Management__c,Stage__c,Type__c,Unit__c,Name,Unit_Sale__c FROM Unit_Handover__c WHERE Id IN : unitHandoverIds];
        List<Inspection__c> newInspectionsCreated = new List<Inspection__c>();
        for(Unit_Handover__c newUnitHandover : unitHandover){
            Inspection__c inspection = new Inspection__c();
            inspection.Inspection_Start_Date__c = system.Now(); 
            if(newUnitHandover.Inspection_Template__c != null){
                inspection.Inspection_Template__c = newUnitHandover.Inspection_Template__c;
            }
                inspection.Type__c = 'External';
            if(newUnitHandover.Unit__c != null){
                inspection.Unit__c = newUnitHandover.Unit__c;
            }
            if(newUnitHandover.Id != null){
                inspection.Unit_Handover__c = newUnitHandover.Id;
            }
            newInspectionsCreated.add(inspection);
        }
        Insert newInspectionsCreated;
    }
}