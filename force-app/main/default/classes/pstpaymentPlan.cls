/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-07-2024
 * @last modified by  : SREERAM.R
**/
public with sharing class pstpaymentPlan {

    @AuraEnabled(cacheable=true)
    public static List<Payment_Plan_Item__c>getppitems(String recordId) {
        try {
            System.debug('recordId: ' + recordId);
    	    List<Post_Sale_Transactions__c> unitsaleid = [
                SELECT Unit_Sale__c,Unit_Sale__r.Payment_Plan_Template__c,Receivable_Item__c
                FROM Post_Sale_Transactions__c
                WHERE Id = :recordId
            ];  
            System.debug('unitsaleid: ' + unitsaleid);
            if (!unitsaleid.isEmpty()) {
                Id unitsaleidcollected = unitsaleid[0].Unit_Sale__c;
                Id pptemplateSelected = unitsaleid[0].Unit_Sale__r.Payment_Plan_Template__c;   
                Id receivableItemSelected = unitsaleid[0].Receivable_Item__c;   
                System.debug('unitsaleidcollected: ' + unitsaleidcollected);
                System.debug('pptemplateSelected: ' + pptemplateSelected); 
                System.debug('receivableItemSelected: ' + receivableItemSelected);     
                List<Payment_Plan_Item__c> ppitems = [
                    SELECT ID,Name,Payment_Plan_Item_Name__c,Status__c,Milestone__c,milestone_name_fml__c,
                        Milestone__r.Name,Milestone__r.Tentative_Due_Date_of_Completion__c,Post_Sale_Transaction__c,
                        Installment_Percentage__c,Receivable_Item__c,Receivable_Item_fml__c,Total_Receivable_Amount__c,
                        Unit_Sale__c,Actual_Due_Date__c,Amount_before_discount__c,Proposed_mIlestone_fml__c,Proposed__c,
          	            Proposed_Amount__c,Proposed_Due_Date__c,Proposed_Milestone__c,Amount__c
                    FROM Payment_Plan_Item__c
                    WHERE Unit_Sale__c=:unitsaleidcollected AND Status__c='Not Invoiced'AND 
                        Receivable_Item__c=:receivableItemSelected
            	    ORDER BY Payment_Plan_Item_Name__c    		
         	    ] ;
                List<Unit_Sale__c> unitsalelist = [
                    SELECT ID, Name,Property__c 
                    FROM Unit_Sale__c
                    WHERE ID = :unitsaleidcollected
                ];
                if (!unitsalelist.isEmpty()) {
                    System.debug('unitsalelist: ' +unitsalelist);
                    Id propertyId =unitsalelist[0].Property__c;            
                    Set<Id> milestoneIds = new Set<Id>();
                    List<Milestone__c> milestoneList = new List<Milestone__c>();
        	        milestoneList = [
                        SELECT Id, Name,Properties__c
                        FROM Milestone__c
                        WHERE Properties__c = :propertyId
                    ];            
                }
                return ppitems;    
    	    }
        }catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
        }          
        return null;
    }  

    @AuraEnabled(cacheable=true)
    public static List<Milestone__c> getmilestone(String recordId) {
        System.debug('recordId: ' + recordId);
        List<Milestone__c> milestoneList = new List<Milestone__c>();
        try {
            List<Post_Sale_Transactions__c> unitsaleid = [
                SELECT Unit_Sale__c, Unit_Sale__r.Payment_Plan_Template__c
                FROM Post_Sale_Transactions__c
                WHERE Id = :recordId
            ];
            if (!unitsaleid.isEmpty()) {
                System.debug('unitsaleid: ' + unitsaleid);
                Id unitsaleidcollected = unitsaleid[0].Unit_Sale__c;
                List<Unit_Sale__c> unitsalelist = [
                    SELECT ID, Name,Property__c 
                    FROM Unit_Sale__c
                    WHERE ID = :unitsaleidcollected
                ];
                if (!unitsalelist.isEmpty()) {
                    System.debug('unitsalelist: ' +unitsalelist);
                    Id propertyId =unitsalelist[0].Property__c;            
                    Set<Id> milestoneIds = new Set<Id>();           
        	        milestoneList = [
                        SELECT Id, Name,Properties__c
                        FROM Milestone__c
                        WHERE Properties__c = :propertyId
                    ];        
                }	
            }
            System.debug('milestonelist size: ' + milestoneList.size());	
        }  catch (QueryException e) {
            System.debug('Query Exception: ' + e.getMessage());
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
        }          
        return milestoneList;         
    }

    @AuraEnabled(cacheable=true)
    public static List<Receivable_Item__c> getreceivableItems(String recordId) {
        List<Receivable_Item__c> receivableItemlist = new List<Receivable_Item__c>();
        try {
            List<Post_Sale_Transactions__c> pstlist = [
                SELECT Id, Unit_Sale__c, Receivable_Item__c
                FROM Post_Sale_Transactions__c
                WHERE Id = :recordId
            ];
            if (!pstlist.isEmpty()) {
                Id unitSaleId = pstlist[0].Unit_Sale__c;
                receivableItemlist = [
                    SELECT Id, Name,Unit_Sale__c
                    FROM Receivable_Item__c
                    WHERE Unit_Sale__c = :unitSaleId
                ];
            }
        } catch (QueryException e) {
            System.debug('Query Exception: ' + e.getMessage());
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
        }          
        return receivableItemlist; 
    }

    @AuraEnabled(cacheable=true)
    public static List<Payment_Item_Master__c> getPaymentPlanItems() {
        List<Payment_Item_Master__c> ppiItemNames = new List<Payment_Item_Master__c>();  
        try {
            ppiItemNames = [
                SELECT Id,Name
                FROM Payment_Item_Master__c 
                WHERE Type__c ='Payment Plan Item' 
                ORDER BY Name ASC
            ];
        }catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
        }          
        return  ppiItemNames;
    }

    @AuraEnabled
	public static void saveDraftValues(Object data) {
        try {
            String jsonData = JSON.serialize(data);
            List<Payment_Plan_Item__c> listOfItems = (List<Payment_Plan_Item__c>) JSON.deserialize(
                jsonData,
                List<Payment_Plan_Item__c>.class
            );
            update listOfItems;
        }catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
        }          
    }

}