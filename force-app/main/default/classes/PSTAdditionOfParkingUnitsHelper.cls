/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : Nisha Tony
 * @group              : 
 * @last modified on   : 09-07-2024
 * @last modified by   : Nisha Tony
 * @last modification  : 
**/
public with sharing class PSTAdditionOfParkingUnitsHelper {
    public static void additionOfParkingUnits(
        List<Post_Sale_Transactions__c> parkingUnitPstApproved,
        List<Id> parkingUnitsPstApprovedId,
        Set<Id> unitSaleIds,
        List<Id> parkingPaymentPlanSelected

    ) {
        System.debug('Inside PSTAdditionOfParkingUnitsHelper.additionOfParkingUnits');
        
        // Debug statements to see the IDs being passed
        System.debug('parkingUnitPstApproved: ' + parkingUnitPstApproved);
        System.debug('parkingUnitsPstApprovedId: ' + parkingUnitsPstApprovedId);
        System.debug('unitSaleIds: ' + unitSaleIds);
        System.debug('Parking payment plan selected: ' + parkingPaymentPlanSelected);
        

         // Query to fetch the units of type "Parking" under the given Pst record IDs
         List<Units__c> parkingUnits = [
            SELECT Id, Name, Type__c, Unit_Price__c, Post_Sale_Transaction__c, Parent_Unit__c
            FROM Units__c
            WHERE Type__c = 'Parking' AND Post_Sale_Transaction__c IN :parkingUnitsPstApprovedId
        ];

        // Debug statement to see the fetched parking units
        System.debug('Fetched parking units: ' + parkingUnits);


        
        // Variable to store the total unit price of parking units from PST
        Decimal totalUnitPricePST = 0;
        
        // Sum up the Unit_Price__c of the fetched units
        for (Units__c unit : parkingUnits) {
            
            if (unit.Unit_Price__c != null) {
                totalUnitPricePST += unit.Unit_Price__c;
            }
        }
        

        // Debug statement to see the total unit price
        System.debug('Total Unit Price of fetched parking units: ' + totalUnitPricePST);

        List<Template_Item__c> templateItems = [
        SELECT
            Id,
            Item_Name__c,
            Payment_Plan_Template__c,
            Days__c,
            Percentage__c,
            Payment_Item_Master__c,
            Payment_Item_Master__r.Name,
            Payment_Based_On__c,
            Milestone__c,
            Order__c,
            Tentative_Due_Date__c,
            Milestone__r.Tentative_Due_Date_of_Completion__c,
            Milestone__r.Actual_Date_of_Completion__c
        FROM Template_Item__c
        WHERE Payment_Plan_Template__c IN :parkingPaymentPlanSelected
        ];
        System.debug('Template items selected: ' + templateItems);

        // Query Unit_Sale__c records based on unitSaleIds
        Map<Id, Unit_Sale__c> unitSalesMap = new Map<Id, Unit_Sale__c>([
            SELECT Id, Primary_Contact__c, Project__c, Property__c, Unit__c, Offer__c, Total_Deal_Value__c,Total_Parking_Units_Price__c, 
                Total_Parking_Units_Price_Excluding_Tax__c,Total_Parking_Units_Tax_Value__c,Tax_Percent__c
            FROM Unit_Sale__c
            WHERE Id IN :unitSaleIds
        ]);

        // Create or update Receivable_Item__c and Payment_Plan_Item__c records
        List<Payment_Plan_Item__c> ppiToInsertList = new List<Payment_Plan_Item__c>();
        List<Payment_Plan_Item__c> ppiToUpdateList = new List<Payment_Plan_Item__c>();
        List<Receivable_Item__c> receivableItemsToUpdate = new List<Receivable_Item__c>();
        List<Units__c> unitsToUpdate = new List<Units__c>();
        List<Unit_Sale__c> unitSalesToUpdate = new List<Unit_Sale__c>();

        for (Post_Sale_Transactions__c pst : parkingUnitPstApproved) {
            Unit_Sale__c unitSale = unitSalesMap.get(pst.Unit_Sale__c);
    
            if (pst.Status__c != 'Complete') {
                Receivable_Item__c parkingUnitPriceItem = new Receivable_Item__c(
                    Name__c = 'Parking Unit Price',
                    Amount__c = totalUnitPricePST,
                    Amount_Excluding_tax__c = totalUnitPricePST,
                    Unit_Sale__c = unitSale.Id
                );
                insert parkingUnitPriceItem;
    
                for (Template_Item__c templateItem : templateItems) {
                    Payment_Plan_Item__c ppiToInsert = new Payment_Plan_Item__c();
    
                    // Calculate the amount based on the percentage
                    Decimal splitAmount = (totalUnitPricePST * templateItem.Percentage__c) / 100;
    
                    ppiToInsert.Name__c = templateItem.Payment_Item_Master__c; // Assuming PimRecord.Id is the template item master Id
                    ppiToInsert.Payment_Plan_Item_Name__c = templateItem.Payment_Item_Master__r.Name; // Assuming PimRecord.Name is the template item master Name
                    ppiToInsert.Unit_Sale__c = pst.Unit_Sale__c;
                    ppiToInsert.Receivable_Item__c = parkingUnitPriceItem.Id;
                    ppiToInsert.Amount__c = splitAmount;
                    ppiToInsert.Status__c = 'Pending Verification';
                    ppiToInsert.Contact__c = unitSale.Primary_Contact__c;
                    ppiToInsert.Project__c = unitSale.Project__c;
                    ppiToInsert.Properties__c = unitSale.Property__c;
                    ppiToInsert.Units__c = unitSale.Unit__c;
                    ppiToInsert.Post_Sale_Transaction__c = pst.Id;
    
                    if (templateItem.Payment_Based_On__c == 'Due Days') {
                        ppiToInsert.Actual_Due_Date__c = Date.today().addDays((Integer)templateItem.Days__c); // Adjust the due date based on the template item
                    } else if (templateItem.Payment_Based_On__c == 'Due date') {
                        ppiToInsert.Actual_Due_Date__c = templateItem.Tentative_Due_Date__c;
                    } else if (templateItem.Payment_Based_On__c == 'Milestone') {
                        ppiToInsert.Actual_Due_Date__c = templateItem.Milestone__r.Tentative_Due_Date_of_Completion__c;
                        ppiToInsert.Milestone__c = templateItem.Milestone__c;
                    } else if (templateItem.Payment_Based_On__c == 'Post Date Handover') {
                        ppiToInsert.Actual_Due_Date__c = Date.today().addDays((Integer)templateItem.Days__c);
                    }
                    ppiToInsertList.add(ppiToInsert);
                }
            } else {
                // Update Payment_Plan_Item__c records
                List<Payment_Plan_Item__c> existingPpis = [
                    SELECT Id, Status__c
                    FROM Payment_Plan_Item__c
                    WHERE Unit_Sale__c = :pst.Unit_Sale__c AND Status__c = 'Pending Verification'
                ];
                for (Payment_Plan_Item__c ppi : existingPpis) {
                    ppi.Status__c = 'Not Invoiced';
                    ppiToUpdateList.add(ppi);
                }
    
                // Update parking unit status to "Sold"
                for (Units__c unit : parkingUnits) {
                    if (unit.Post_Sale_Transaction__c == pst.Id) {
                        unit.Status__c = 'Sold';
                        unit.Parent_Unit__c = unitSale.Unit__c;
                        unitsToUpdate.add(unit);
                    }
                }
    
                // Update Unit_Sale__c total deal value
                if (unitSale != null) {
                    // Calculate the tax amount for the parking units
                    Decimal taxPercent = unitSale.Tax_Percent__c != null ? unitSale.Tax_Percent__c : 0;
                    Decimal taxAmount = (totalUnitPricePST * taxPercent) / 100;
                    // Update the total deal value
                    unitSale.Total_Deal_Value__c = (unitSale.Total_Deal_Value__c != null ? unitSale.Total_Deal_Value__c : 0) + totalUnitPricePST;
    
                    // Update the total parking units price excluding tax
                    unitSale.Total_Parking_Units_Price_Excluding_Tax__c = (unitSale.Total_Parking_Units_Price_Excluding_Tax__c != null ? unitSale.Total_Parking_Units_Price_Excluding_Tax__c : 0) + totalUnitPricePST;
    
                    // Update the total parking units price including tax
                    unitSale.Total_Parking_Units_Price__c = (unitSale.Total_Parking_Units_Price__c != null ? unitSale.Total_Parking_Units_Price__c : 0) + totalUnitPricePST + taxAmount;
    
                    // Update the total parking units tax value
                    unitSale.Total_Parking_Units_Tax_Value__c = (unitSale.Total_Parking_Units_Tax_Value__c != null ? unitSale.Total_Parking_Units_Tax_Value__c : 0) + taxAmount;
                    
                    // Add the updated unit sale to the list
                    unitSalesToUpdate.add(unitSale);
                }
            }
        }
        // Debug statement for the list of Payment_Plan_Item__c records to insert
        System.debug('List of Payment Plan Items to Insert: ' + ppiToInsertList);
    
        // Insert all the Payment_Plan_Item__c records in a single DML operation
        if (!ppiToInsertList.isEmpty()) {
            insert ppiToInsertList;
        }

        // Debug statement for the list of Payment_Plan_Item__c records to update
        System.debug('List of Payment Plan Items to Update: ' + ppiToUpdateList);
    
        // Update the Payment_Plan_Item__c records
        if (!ppiToUpdateList.isEmpty()) {
            update ppiToUpdateList;
        }

        // Update the parking units
        if (!unitsToUpdate.isEmpty()) {
            update unitsToUpdate;
        }

        // Update the Unit_Sale__c records
        if (!unitSalesToUpdate.isEmpty()) {
            update unitSalesToUpdate;
        }


        /*
        Receivable_Item__c parkingUnitPriceItem;
        for (Unit_Sale__c unitSale : unitSalesMap.values()) {
            
            // Create a new Receivable_Item__c record
            parkingUnitPriceItem = new Receivable_Item__c(
                Name__c = 'Parking Unit Price',
                Amount__c = totalUnitPricePST,
                Amount_Excluding_tax__c = totalUnitPricePST,
                Unit_Sale__c = unitSale.Id
            );
                insert parkingUnitPriceItem;
        }
        List<Payment_Plan_Item__c> ppiToInsertList = new List<Payment_Plan_Item__c>();
        for (Post_Sale_Transactions__c pst : parkingUnitPstApproved) {
            Unit_Sale__c unitSaleId = unitSalesMap.get(pst.Unit_Sale__c);
        
            for (Template_Item__c templateItem : templateItems) {
                Payment_Plan_Item__c ppiToInsert = new Payment_Plan_Item__c();
                
                // Calculate the amount based on the percentage
                Decimal splitAmount = (totalUnitPricePST * templateItem.Percentage__c) / 100;
        
                ppiToInsert.Name__c = templateItem.Payment_Item_Master__c; // Assuming PimRecord.Id is the template item master Id
                ppiToInsert.Payment_Plan_Item_Name__c = templateItem.Payment_Item_Master__r.Name; // Assuming PimRecord.Name is the template item master Name
                ppiToInsert.Unit_Sale__c = pst.Unit_Sale__c;
                ppiToInsert.Receivable_Item__c = parkingUnitPriceItem.Id;
                ppiToInsert.Amount__c = splitAmount;
                ppiToInsert.Status__c = 'Pending Verification';
                ppiToInsert.Contact__c = unitSaleId.Primary_Contact__c;
               
                ppiToInsert.Project__c = unitSaleId.Project__c;
                ppiToInsert.Properties__c = unitSaleId.Property__c;
                ppiToInsert.Units__c = unitSaleId.Unit__c;
                ppiToInsert.Post_Sale_Transaction__c = pst.Id;
                if(templateItem.Payment_Based_On__c =='Due Days') {
                    ppiToInsert.Actual_Due_Date__c = Date.today().addDays((Integer)templateItem.Days__c); // Adjust the due date based on the template item
                } else if (templateItem.Payment_Based_On__c =='Due date') {
                    ppiToInsert.Actual_Due_Date__c = templateItem.Tentative_Due_Date__c;
                } else if (templateItem.Payment_Based_On__c =='Milestone') {
                    ppiToInsert.Actual_Due_Date__c = templateItem.Milestone__r.Tentative_Due_Date_of_Completion__c;
                    ppiToInsert.Milestone__c = templateItem.Milestone__c;
                } else if (templateItem.Payment_Based_On__c =='Post Date Handover') {
                    ppiToInsert.Actual_Due_Date__c = Date.today().addDays((Integer)templateItem.Days__c);
                }
                ppiToInsertList.add(ppiToInsert);
            }
        }
        // Debug statement for the list of Payment_Plan_Item__c records
        system.debug('List of Payment Plan Items to Insert: ' + ppiToInsertList);
        // Insert all the Payment_Plan_Item__c records in a single DML operation
        if (!ppiToInsertList.isEmpty()) {
            insert ppiToInsertList;
        }
    */ 
    }



        


        /*
        // Variable to store the total unit price of parking units from PST
        Decimal totalUnitPricePST = 0;

        // Sum up the Unit_Price__c of the fetched units
        for (Units__c unit : parkingUnits) {
            if (unit.Unit_Price__c != null) {
                totalUnitPricePST += unit.Unit_Price__c;
            }
        }

        // Debug statement to see the total unit price
        System.debug('Total Unit Price of fetched parking units: ' + totalUnitPricePST);

        // Query Unit_Sale__c records based on unitSaleIds
        Map<Id, Unit_Sale__c> unitSalesMap = new Map<Id, Unit_Sale__c>([
            SELECT Id, Primary_Contact__c, Project__c, Property__c, Unit__c, Offer__c, Offer__r.Seperate_Parking_Payment_Plan_Template__c
            FROM Unit_Sale__c
            WHERE Id IN :unitSaleIds
        ]);

        // Iterate over unit sales to check the Separate_Parking_Payment_Plan_Template__c field
        List<Payment_Plan_Item__c> ppiToInsertList = new List<Payment_Plan_Item__c>();

        // Check the Separate_Parking_Payment_Plan_Template__c field for each Unit_Sale__c
        for (Unit_Sale__c unitSale : unitSalesMap.values()) {
            Receivable_Item__c parkingUnitPriceItem;
            if (unitSale.Offer__r.Seperate_Parking_Payment_Plan_Template__c == 'Yes') {
                // Query to fetch the related receivable item
                List<Receivable_Item__c> receivableItems = [
                    SELECT Id, Name__c, Amount__c, Amount_Excluding_tax__c, Unit_Sale__c
                    FROM Receivable_Item__c
                    WHERE Name__c = 'Parking Unit Price' AND Unit_Sale__c = :unitSale.Id
                    LIMIT 1
                ];
                parkingUnitPriceItem = (receivableItems.size() > 0) ? receivableItems[0] : null;
            } else {
                // Create a new Receivable_Item__c record
                parkingUnitPriceItem = new Receivable_Item__c(
                    Name__c = 'Parking Unit Price',
                    Amount__c = 0,
                    Amount_Excluding_tax__c = 0,
                    Unit_Sale__c = unitSale.Id
                );
                    insert parkingUnitPriceItem;
                }
       
            // Debug statement to see the fetched receivable items
            System.debug('Fetched/Created receivable item: ' + parkingUnitPriceItem);

            // Variable to store the amount from the receivable item
            Decimal receivableAmount = parkingUnitPriceItem != null ? parkingUnitPriceItem.Amount__c : 0;

            // Debug statement to see the amount from the receivable item
            System.debug('Amount of fetched receivable item: ' + receivableAmount);

        
            if (totalUnitPricePST != 0 && parkingUnitPriceItem != null) {
                Payment_Item_Master__c PimRecord = [
                    SELECT Id, Name 
                    FROM Payment_Item_Master__c 
                    WHERE Name__c = 'Parking Installment' AND Type__c = 'Payment Plan Item'
                    LIMIT 1
                ];
                System.debug('Payment_Item_Master__c: ' + PimRecord);

            
                // Create Payment_Plan_Item__c records for each unit sale ID
                for (Id saleId : unitSaleIds) {
                    Payment_Plan_Item__c ppiToInsert = new Payment_Plan_Item__c();
                    Unit_Sale__c unitSaleId =  unitSalesMap.get(saleId);// Assuming saleId is Unit_Sale__c record
                   
                    ppiToInsert.Name__c = PimRecord.Id;
                    ppiToInsert.Payment_Plan_Item_Name__c = PimRecord.Name;
                    ppiToInsert.Unit_Sale__c = saleId;
                    ppiToInsert.Receivable_Item__c = parkingUnitPriceItem.Id;
                    ppiToInsert.Amount__c = totalUnitPricePST;
                    ppiToInsert.Status__c = 'Not Invoiced';
                    ppiToInsert.Contact__c = unitSaleId.Primary_Contact__c;
                    ppiToInsert.Actual_Due_Date__c = Date.today().addDays(10);
                    ppiToInsert.Project__c = unitSaleId.Project__c;
                    ppiToInsert.Properties__c = unitSaleId.Property__c;
                    ppiToInsert.Units__c = unitSaleId.Unit__c;
                    ppiToInsertList.add(ppiToInsert);
                }
            }
            // Insert the records
            if (!ppiToInsertList.isEmpty()) {
                insert ppiToInsertList;
            }
            // Update the Receivable_Item__c record with the new amount
            if (parkingUnitPriceItem != null) {
                Decimal receivableAmountTotal = totalUnitPricePST + receivableAmount;
                parkingUnitPriceItem.Amount__c = receivableAmountTotal;
                parkingUnitPriceItem.Amount_Excluding_tax__c = receivableAmountTotal;
                update parkingUnitPriceItem;
            }
            // Update the status of the parking units to "Sold"
            for (Units__c parkingUnit : parkingUnits) {
                parkingUnit.Status__c = 'Sold';
            }

            // Update the parking units
            if (!parkingUnits.isEmpty()) {
                update parkingUnits;
            }
        }
    */
}