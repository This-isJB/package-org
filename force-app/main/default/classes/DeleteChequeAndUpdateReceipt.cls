public with sharing class DeleteChequeAndUpdateReceipt {
    
    @AuraEnabled
    public static void deleteCheque(Id chequeId) {
        // Retrieve the cheque and its related receipt
        Cheque__c cheque = [SELECT Id, Amount__c, Receipt__c FROM Cheque__c WHERE Id = :chequeId LIMIT 1];
        Id receiptId = cheque.Receipt__c;
    
        if (receiptId != null) {
        // Retrieve the related receipt
        Receipt__c receipt = [SELECT Id, Amount__c,Status_Reason__c  FROM Receipt__c WHERE Id = :receiptId LIMIT 1];
      
        if ((receipt != null) && (receipt.Status_Reason__c == 'Expected')) {
        // Subtract the cheque amount from the receipt
            receipt.Amount__c = receipt.Amount__c - cheque.Amount__c;
            update receipt;
        }
        }
    
    // Delete the cheque
    delete cheque;
    }

}