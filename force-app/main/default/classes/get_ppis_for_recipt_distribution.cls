public with sharing class get_ppis_for_recipt_distribution {

    @AuraEnabled(cacheable=true)
    public static list<Payment_Plan_Item__c> methodName(String recordId) {
        List<Payment_Plan_Item__c> result = new List<Payment_Plan_Item__c>();
        try {
            Receipt__c unitsaleid = [            
                SELECT Unit_Sale__c
                FROM Receipt__c 
                WHERE Id = :recordId];

            Receipt__c contactid = [            
                SELECT Contact__c,Distribute_for_contact__c
                FROM Receipt__c 
                WHERE Id = :recordId];

            Id unitsaleidcollected = unitsaleid.Unit_Sale__c;
            Id contactidcollected = contactid.Contact__c;
        
            List<Payment_Plan_Item__c> Payment_Plan_Items = [    
                SELECT Id, Actual_Due_Date__c, Amount__c, Amount_Received__c, Enquiry__c, Received_Amount__c,Pending_Amount__c, 
                    Status__c, Name ,Name__c,Unit_name__c,Item_name__c,Payment_Plan_Item_Name__c,Cheque__c,Received_amount_reciept__c
                FROM Payment_Plan_Item__c
                WHERE Unit_Sale__c = :unitsaleidcollected AND Payment_Completed__c = 'No' AND 
                    (Status__c = 'Invoiced' OR Status__c = 'Partially Received')
            ];
                
            List<Payment_Plan_Item__c> Payment_Plan_ItemsContact = [    
                SELECT Id, Actual_Due_Date__c, Amount__c, Amount_Received__c, Enquiry__c, Received_Amount__c,Pending_Amount__c,
                    Status__c, Name ,Name__c,Unit_name__c,Item_name__c,Payment_Plan_Item_Name__c,Cheque__c,Contact__c,Received_amount_reciept__c
                FROM Payment_Plan_Item__c
                WHERE Contact__c = :contactidcollected AND Payment_Completed__c = 'No' AND 
                    (Status__c = 'Invoiced' OR Status__c = 'Partially Received')
            ];

            string distributeForContact = contactid.Distribute_for_contact__c;
            if(distributeForContact == 'yes') {
                result = Payment_Plan_ItemsContact;
            } else {
                result = Payment_Plan_Items;
            }
        } catch (QueryException e) {
            System.debug('Query Exception: ' + e.getMessage());
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
        }          
        return  result;
    }

    @AuraEnabled(cacheable=true)
    public static Receipt__c getReciptAmount(String recordId) {
        Receipt__c receipt = new Receipt__c();
        try {
            receipt = [            
                SELECT Amount__c,Distributed_Amount__c,Cheque_Distributed_Amount__c,Account__c,Contact__c,
                    Unit_Sale__c,Mode__c,Cheque__c
                FROM Receipt__c 
                WHERE Id = :recordId
            ];
        } catch (QueryException e) {
            System.debug('Query Exception: ' + e.getMessage());
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
        }          
        return  receipt;
    }

}