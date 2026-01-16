/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-08-2024
 * @last modified by  : SREERAM.R
**/
@IsTest
public with sharing class PSTAdditionOfParkingUnitsTest {
    @IsTest
    static void testMethodName() {
                    //Insert payment plan template
    Payment_Plan_template__c ppTemplate = new Payment_Plan_template__c(
      Name = 'Test Payment Plan Template',
      Template_Type__c ='Parking'
    );
    insert ppTemplate;
        //Create milestone    
Milestone__c milestone = new Milestone__c(
      Name = 'Milestone test',
      Tentative_Due_Date_of_Completion__c = Date.today()
    );
    insert milestone;
    //Insert receivable item
    Payment_Item_Master__c receivableItem= new Payment_Item_Master__c(Type__c = 'Receivable Item',Name = 'Receivable Item');
    insert receivableItem;
    //Insert payment plan item
    Payment_Item_Master__c paymentPlanItem= new Payment_Item_Master__c(Type__c = 'payment plan item',Name = 'Payment Plan Item');
    insert paymentPlanItem;
    //Insert template items
    List<Template_Item__c> ppTemplateItems = new List<Template_Item__c>();
    Template_Item__c templateItem1 = new Template_Item__c(Item_Name__c = receivableItem.Id,Payment_Plan_Template__c = ppTemplate.Id,Days__c = null,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Due date',Milestone__c = null,Order__c = 1,Tentative_Due_Date__c = Date.newInstance(2024,9,20));
    ppTemplateItems.add(templateItem1);
        Template_Item__c templateItem2 = new Template_Item__c(Item_Name__c = receivableItem.Id,Payment_Plan_Template__c = ppTemplate.Id,Days__c = 30,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Due Days',Milestone__c = null,Order__c = 1,Tentative_Due_Date__c = null);
    ppTemplateItems.add(templateItem2);
        Template_Item__c templateItem3 = new Template_Item__c(Item_Name__c = receivableItem.Id,Payment_Plan_Template__c = ppTemplate.Id,Days__c = null,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Milestone',Milestone__c = milestone.Id,Order__c = 1,Tentative_Due_Date__c = null);
    ppTemplateItems.add(templateItem3);
        Template_Item__c templateItem4 = new Template_Item__c(Item_Name__c = receivableItem.Id,Payment_Plan_Template__c = ppTemplate.Id,Days__c = 30,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Post Date Handover	',Milestone__c = null,Order__c = 1,Tentative_Due_Date__c = null);
    ppTemplateItems.add(templateItem4);
    Insert ppTemplateItems;
        // Create Account
    Account testAccount = new Account(Name = 'Test Account 1', Industry = 'Technology', Type = 'Prospect');
    insert testAccount;
    // Create Contacts
    Contact testContact = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount.Id
    );
    insert testContact;
        // Create Projects
    Project__c project = new Project__c(
      Name = 'Test Project',
      Stage__c = 'Completed',
      Country__c = 'India',
      State__c = 'Kerala',
      City__c = 'Kochi',
      UOM__c = 'Sq. Meter',
      Total_Area__c = 1000.00,
      Broker_Commission__c = 3.00
    );
    insert project;
    //Create property


    Properties__c properties = new Properties__c(
      Name = 'Test Property',
      Project__c = project.Id,
      Stage__c = 'Completed',
      UOM__c = 'Sq. Meter',
      Total_Area__c = 100
    );
    insert properties;
         //Create country


     Country__c country = new Country__c(Name = 'Test Country');
Insert country;
    //Create unit sale

    //Create unit
    Units__c unit = new Units__c(
      Name = 'Unit 1',
      Status__c = 'Sold',
      Country__c = country.Id,
      Project__c = project.Id,
      Properties__c = properties.Id,
      Batch_Handover_Flag__c = false,
      View__c = 'Palm View',
      Type__c = '',
      Current_Selling_Price__c = 123,
      Unit_Price__c = 123,
      UOM__c = 'Sq. Meter',
      Total_Area__c = 123
    );
    insert unit;
    Unit_Sale__c unitSale = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id,
      Status__c = 'Sold'
    );
    insert unitSale;
    //Insert unit sale
    List<Payment_Plan_Item__c> ppis = new List<Payment_Plan_Item__c>();
        for (Integer i = 0; i < 5; i++) {
      Payment_Plan_Item__c ppi = new Payment_Plan_Item__c(
        Amount__c = 1000 * i,
        Milestone__c = milestone.Id,
        Customer_Account__c = testAccount.Id,
        Contact__c = testContact.Id,
        Units__c = unit.Id,
        Properties__c = properties.Id,
        Project__c = project.Id,
        Status__c = 'Pending Verification',
        Actual_Due_Date__c = Date.today(),
        Unit_Sale__c = unitSale.Id
      );
      ppis.add(ppi);
    }


    insert ppis;
    //Insert post sale transaction

    Post_Sale_Transactions__c pst = new Post_Sale_Transactions__c(
      Unit_Sale__c = unitSale.Id,
      Type__c = 'Addition of Parking Units',
      Parking_Payment_Plan_Template__c = ppTemplate.Id
    );
    insert pst;
//Create parking units
            List<Units__c> parkingUnit = new List<Units__c>{
      new Units__c(
        Name = 'Unit 1',
        Status__c = 'Available',
        Country__c = country.Id,
        Project__c = project.Id,
        Properties__c = properties.Id,
        Batch_Handover_Flag__c = false,
        View__c = 'Palm View',
        Type__c = 'Parking',
        Parking_Type__c = 'Open Parking',
        Parking_Area__c = 123,
        Current_Selling_Price__c = 123,
        Unit_Price__c = 123,
        UOM__c = 'Sq. Meter',
        Total_Area__c = 123,
        RecordTypeId = '012QH000000koBcYAI',
        Post_Sale_Transaction__c = pst.Id
      ),
      new Units__c(
        Name = 'Unit 1',
        Status__c = 'Available',
        Country__c = country.Id,
        Project__c = project.Id,
        Properties__c = properties.Id,
        Batch_Handover_Flag__c = false,
        View__c = 'Palm View',
        Type__c = 'Parking',
        Parking_Type__c = 'Open Parking',
        Parking_Area__c = 123,
        Current_Selling_Price__c = 123,
        Unit_Price__c = 123,
        UOM__c = 'Sq. Meter',
        Total_Area__c = 123,
        RecordTypeId = '012QH000000koBcYAI',
        Post_Sale_Transaction__c = pst.Id
      ),
      new Units__c(
        Name = 'Unit 1',
        Status__c = 'Available',
        Country__c = country.Id,
        Project__c = project.Id,
        Properties__c = properties.Id,
        Batch_Handover_Flag__c = false,
        View__c = 'Palm View',
        Type__c = 'Parking',
        Parking_Type__c = 'Open Parking',
        Parking_Area__c = 123,
        Current_Selling_Price__c = 123,
        Unit_Price__c = 123,
        UOM__c = 'Sq. Meter',
        Total_Area__c = 123,
        RecordTypeId = '012QH000000koBcYAI',
        Post_Sale_Transaction__c = pst.Id
      )
    };
    insert parkingUnit;
    List<Post_Sale_Transactions__c> parkingUnitPstApproved = new List<Post_Sale_Transactions__c>();
    parkingUnitPstApproved.add(pst);
    List<Id> parkingUnitPstApprovedId = new List<Id>();
    parkingUnitPstApprovedId.add(pst.Id);
    Set<Id> unitSaleIds = new Set<Id>();
    unitSaleIds.add(unitSale.Id);
    List<Id> parkingPaymentPlanSelected = new List<Id>();
    parkingPaymentPlanSelected.add(ppTemplate.Id);
        Test.startTest();
        PSTAdditionOfParkingUnitsHelper.additionOfParkingUnits(parkingUnitPstApproved, parkingUnitPstApprovedId, unitSaleIds, parkingPaymentPlanSelected);
                pst.Status__c = 'Complete';
        update pst;
        PSTAdditionOfParkingUnitsHelper.additionOfParkingUnits(parkingUnitPstApproved, parkingUnitPstApprovedId, unitSaleIds, parkingPaymentPlanSelected);
        Test.stopTest();
        
    }
}