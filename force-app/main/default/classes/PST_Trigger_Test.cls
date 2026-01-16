/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-09-2024
 * @last modified by  : SREERAM.R
**/@istest
public with sharing class PST_Trigger_Test {
@TestSetup
static void makeData(){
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
        //Create unit
    Units__c unit2 = new Units__c(
      Name = 'Unit 1',
      Status__c = 'Available',
      Country__c = country.Id,
      Project__c = project.Id,
      Properties__c = properties.Id,
      Batch_Handover_Flag__c = false,
      View__c = 'Palm View',
      Current_Selling_Price__c = 123,
      Unit_Price__c = 123,
      UOM__c = 'Sq. Meter',
      Total_Area__c = 123
    );
    insert unit2;
            //Create unit
    Units__c unit3 = new Units__c(
      Name = 'Unit 1',
      Status__c = 'Available',
      Country__c = country.Id,
      Project__c = project.Id,
      Properties__c = properties.Id,
      Batch_Handover_Flag__c = false,
      View__c = 'Palm View',
      Current_Selling_Price__c = 123,
      Unit_Price__c = 123,
      UOM__c = 'Sq. Meter',
      Total_Area__c = 123
    );
    insert unit3;
        //Create unit sale


    Unit_Sale__c unitSale = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id,
      Status__c = 'Sold'
    );
    insert unitSale;
        //receivable item
    Receivable_Item__c receivableItem = new Receivable_Item__c(
      Name__c = 'Test Receivable Item',
      Unit_Sale__c = unitSale.Id
    );
    insert receivableItem;
        //Create milestone    
Milestone__c milestone = new Milestone__c(
      Name = 'Milestone test',
      Tentative_Due_Date_of_Completion__c = Date.today()
    );
    insert milestone;
        //Insert payment plan items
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
        Actual_Due_Date__c = Date.today(),
        Installment_Percentage__c = 10,
        Total_Amount_Excluding_Tax__c = 1000 * i,
        Receivable_Item__c = receivableItem.Id
      );
      ppis.add(ppi);
    }


    insert ppis;




        Unit_Sale__c unitSale2 = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id,
      Status__c = 'Sold'
    );
    insert unitSale2;
        //receivable item
    Receivable_Item__c receivableItem2 = new Receivable_Item__c(
      Name__c = 'Test Receivable Item',
      Unit_Sale__c = unitSale2.Id
    );
    insert receivableItem2;
        //Create milestone    
Milestone__c milestone2 = new Milestone__c(
      Name = 'Milestone test',
      Tentative_Due_Date_of_Completion__c = Date.today()
    );
    insert milestone2;
        //Insert payment plan items
        List<Payment_Plan_Item__c> ppisz = new List<Payment_Plan_Item__c>();
    for (Integer i = 0; i < 5; i++) {
      Payment_Plan_Item__c ppi = new Payment_Plan_Item__c(
        Amount__c = 1000 * i,
        Milestone__c = milestone2.Id,
        Customer_Account__c = testAccount.Id,
        Contact__c = testContact.Id,
        Units__c = unit.Id,
        Properties__c = properties.Id,
        Project__c = project.Id,
        Actual_Due_Date__c = Date.today(),
        Installment_Percentage__c = 10,
        Total_Amount_Excluding_Tax__c = 1000 * i,
        Receivable_Item__c = receivableItem2.Id,
        Status__c = 'Partially Received',
        Received_Amount__c = 100*i
      );
      ppisz.add(ppi);
    }


    insert ppisz;




    



//Create pst
        Post_Sale_Transactions__c pst = new Post_Sale_Transactions__c(
      Unit_Sale__c = unitSale.Id,
      Type__c = 'Variation Agreement',
      Receivable_Item__c = receivableItem.Id
    );
    // insert pst;
    //     pst.Status__c = 'Confirmed';
    // update pst;
    // pst.Status__c = 'Complete';
    // update pst;
            Post_Sale_Transactions__c pst2 = new Post_Sale_Transactions__c(
      Unit_Sale__c = unitSale.Id,
      Type__c = 'Cancellation',
      Receivable_Item__c = receivableItem.Id
    );
    insert pst2;
    pst2.Status__c = 'Confirmed';
    update pst2;
        pst2.Status__c = 'Complete';
    update pst2;
                Post_Sale_Transactions__c pst3 = new Post_Sale_Transactions__c(
      Unit_Sale__c = unitSale2.Id,
      Type__c = 'Cancellation',
      Receivable_Item__c = receivableItem2.Id
    );
    insert pst3;
        pst3.Status__c = 'Confirmed';
    update pst3;
    pst3.Status__c = 'Complete';
    update pst3;
                    Post_Sale_Transactions__c pst4 = new Post_Sale_Transactions__c(
      Unit_Sale__c = unitSale2.Id,
      Type__c = 'Addition of Joint Owner',
      Receivable_Item__c = receivableItem2.Id
    );
    insert pst4;
            Joint_Owner__c jointOwner1  = new Joint_Owner__c(Company_Name__c=testAccount.Id,Customer_Name__c=testContact.Id,Post_Sale_Transaction__c=pst4.Id);
            insert jointOwner1;
        pst4.Status__c = 'Confirmed';
    update pst4;
    pst4.Status__c = 'Complete';
    update pst4;
                        Post_Sale_Transactions__c pst5 = new Post_Sale_Transactions__c(
      Unit_Sale__c = unitSale2.Id,
      Type__c = 'Removal of Joint Owner',
      Receivable_Item__c = receivableItem2.Id
    );
    insert pst5;
    Joint_Owner__c jointOwner2  = new Joint_Owner__c(Company_Name__c=testAccount.Id,Customer_Name__c=testContact.Id,Post_Sale_Transaction__c=pst5.Id,Unit_Sale__c = unitSale2.Id);
    insert jointOwner2;
        pst5.Status__c = 'Confirmed';
    update pst5;
    pst5.Status__c = 'Complete';
    update pst5;
                            Post_Sale_Transactions__c pst6 = new Post_Sale_Transactions__c(
      Unit_Sale__c = unitSale2.Id,
      Type__c = 'Transfer',
      Receivable_Item__c = receivableItem2.Id,
      Transfer_Type__c = 'Primary',
      To__c= unit2.Id
    );
    insert pst6;
    Joint_Owner__c jointOwner3  = new Joint_Owner__c(Company_Name__c=testAccount.Id,Customer_Name__c=testContact.Id,Post_Sale_Transaction__c=pst6.Id,Unit_Sale__c = unitSale2.Id);
    insert jointOwner3;
        pst6.Status__c = 'Confirmed';
                pst6.Generate_Offer_For_PST__c = 'Yes';
    update pst6;
    pst6.Status__c = 'Complete';
    update pst6;
                            Post_Sale_Transactions__c pst7 = new Post_Sale_Transactions__c(
      Unit_Sale__c = unitSale2.Id,
      Type__c = 'Transfer',
      Receivable_Item__c = receivableItem2.Id,
      Transfer_Type__c = 'Secondary',
      To__c= unit2.Id
    );
    insert pst7;
    Joint_Owner__c jointOwner4  = new Joint_Owner__c(Company_Name__c=testAccount.Id,Customer_Name__c=testContact.Id,Post_Sale_Transaction__c=pst7.Id,Unit_Sale__c = unitSale2.Id);
    insert jointOwner4;
        pst7.Status__c = 'Confirmed';
    update pst7;
    pst7.Status__c = 'Complete';
    // update pst7;
                                Post_Sale_Transactions__c pst8 = new Post_Sale_Transactions__c(
      Unit_Sale__c = unitSale2.Id,
      Type__c = 'Downgrade',
      Receivable_Item__c = receivableItem2.Id,
      To__c= unit2.Id 
    );
    // insert pst8;
    Joint_Owner__c jointOwner5  = new Joint_Owner__c(Company_Name__c=testAccount.Id,Customer_Name__c=testContact.Id,Post_Sale_Transaction__c=pst8.Id,Unit_Sale__c = unitSale2.Id);
    insert jointOwner5;
        pst8.Status__c = 'Confirmed';
                pst8.Generate_Offer_For_PST__c = 'Yes';
    // update pst8;
    pst8.Status__c = 'Complete';
    // update pst8;
                                Post_Sale_Transactions__c pst9 = new Post_Sale_Transactions__c(
      Unit_Sale__c = unitSale2.Id,
      Type__c = 'Upgrade',
      Receivable_Item__c = receivableItem2.Id,
      To__c= unit3.Id
    );
    // insert pst9;
    Joint_Owner__c jointOwner6  = new Joint_Owner__c(Company_Name__c=testAccount.Id,Customer_Name__c=testContact.Id,Post_Sale_Transaction__c=pst9.Id,Unit_Sale__c = unitSale2.Id);
    insert jointOwner6;
        pst9.Status__c = 'Confirmed';
        pst9.Generate_Offer_For_PST__c = 'Yes';
    // update pst9;
    pst9.Status__c = 'Complete';
    // update pst9;
                                    Post_Sale_Transactions__c pst10 = new Post_Sale_Transactions__c(
      Unit_Sale__c = unitSale2.Id,
      Type__c = 'Addition of Parking Units',
      Receivable_Item__c = receivableItem2.Id
    );
    // insert pst10;
    //     List<Units__c> parkingUnit = new List<Units__c>{
    //   new Units__c(
    //     Name = 'Unit 1',
    //     Status__c = 'Available',
    //     Country__c = country.Id,
    //     Project__c = project.Id,
    //     Properties__c = properties.Id,
    //     Batch_Handover_Flag__c = false,
    //     View__c = 'Palm View',
    //     Type__c = 'Parking',
    //     Parking_Type__c = 'Open Parking',
    //     Parking_Area__c = 123,
    //     Current_Selling_Price__c = 123,
    //     Unit_Price__c = 123,
    //     UOM__c = 'Sq. Meter',
    //     Total_Area__c = 123,
    //     Post_Sale_Transaction__c =pst10.Id,
    //     recordTypeId = '012QH000000koBcYAI'
    //   ),
    //   new Units__c(
    //     Name = 'Unit 1',
    //     Status__c = 'Available',
    //     Country__c = country.Id,
    //     Project__c = project.Id,
    //     Properties__c = properties.Id,
    //     Batch_Handover_Flag__c = false,
    //     View__c = 'Palm View',
    //     Type__c = 'Parking',
    //     Parking_Type__c = 'Open Parking',
    //     Parking_Area__c = 123,
    //     Current_Selling_Price__c = 123,
    //     Unit_Price__c = 123,
    //     UOM__c = 'Sq. Meter',
    //     Total_Area__c = 123,
    //     Post_Sale_Transaction__c =pst10.Id,
    //     recordTypeId = '012QH000000koBcYAI'
    //   ),
    //   new Units__c(
    //     Name = 'Unit 1',
    //     Status__c = 'Available',
    //     Country__c = country.Id,
    //     Project__c = project.Id,
    //     Properties__c = properties.Id,
    //     Batch_Handover_Flag__c = false,
    //     View__c = 'Palm View',
    //     Type__c = 'Parking',
    //     Parking_Type__c = 'Open Parking',
    //     Parking_Area__c = 123,
    //     Current_Selling_Price__c = 123,
    //     Unit_Price__c = 123,
    //     UOM__c = 'Sq. Meter',
    //     Total_Area__c = 123,
    //     Post_Sale_Transaction__c =pst10.Id,
    //     recordTypeId = '012QH000000koBcYAI'
    //   )
    // };
    // insert parkingUnit;
    // Joint_Owner__c jointOwner7  = new Joint_Owner__c(Company_Name__c=testAccount.Id,Customer_Name__c=testContact.Id,Post_Sale_Transaction__c=pst10.Id,Unit_Sale__c = unitSale2.Id);
    // insert jointOwner7;
    //         pst10.Status__c = 'Submitted For Approval';
    // update pst10;
    // pst10.Generate_PST_parking_flag__c = true;
    //     pst10.Status__c = 'Confirmed';
    // update pst10;
    // pst9.Status__c = 'Complete';
    // update pst10;
}
// @IsTest
// static void testMethodName() {
//     Post_Sale_Transactions__c pstvariationAgreement = [SELECT Id from Post_Sale_Transactions__c
// where Type__c = 'Variation Agreement'
// limit 1];
// pstvariationAgreement.Variation_Agreement_Complete_Flag__c  = True;
// update pstvariationAgreement;
// }
}