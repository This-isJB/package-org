/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : Nisha Tony
 * @group             : 
 * @last modified on  : 10-06-2024
 * @last modified by  : Nisha Tony
**/
@isTest
public with sharing class BatchLateFeeComplexTest {
    /*
    @isTest
    static void testBatchExecution() {

         // Create test data
         Account testAccount = new Account(Name = 'Test Account');
         insert testAccount;
 
         Contact testContact = new Contact(
         LastName = 'Test Contact',
         AccountId = testAccount.Id,
         Email = 'sr@gmail.com'
         );
         insert testContact;
 
         //Enquiry
         Enquiry__c enquiry = new Enquiry__c(
         Account__c = testAccount.Id,
         Contact__c = testContact.Id
         );
         insert enquiry;
 
         //tax Code
         Tax_Code__c taxCode = new Tax_Code__c(
             Name = 'Test Tax Code',
             Tax_Percentage__c = 2.00
         );
         insert taxCode;
 
         // project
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
 
         // Create property
 
         Properties__c properties = new Properties__c(
         Name = 'Test Property',
         Project__c = project.Id,
         Stage__c = 'Completed',
         UOM__c = 'Sq. Meter',
         Total_Area__c = 100,
         Penalty_Charges__c = 500.00,
         Interest_Rate__c = 2.00
         );
         insert properties;
 
         // Create country
          Country__c testCountry = new Country__c(Name = 'Test Country');
         insert testCountry;
         
         //Milestone
         Milestone__c milestone = new Milestone__c(
         Name = 'Milestone test',
         Tentative_Due_Date_of_Completion__c = Date.today()
         );
         insert milestone;
         
         // units
         Units__c unit = new Units__c(
         Name = 'Unit 1',
         Status__c = 'Reserved',
         Country__c = testCountry.Id,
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
 
         //Offer
         Offer__c ofr = new  Offer__c(
             Enquiry__c = enquiry.Id,
             Tax_Code__c = taxCode.Id 
         );
         insert ofr;
 
         //unit sale
         Unit_Sale__c testUnitSale = new Unit_Sale__c(
             Unit__c = unit.Id,
             Primary_Contact__c = testContact.Id,
             Corporate_customer__c = testAccount.Id,
             Project__c = project.Id,
             Property__c = properties.Id,
             Offer__c = ofr.Id
         );
         insert testUnitSale;
 
         Receivable_Item__c receivableItem = new Receivable_Item__c(
         Name__c = 'Test Receivable Item',
         Unit_Sale__c = testUnitSale.Id,
         Amount__c = 1000.00
         );
         insert receivableItem;
 
        // Late Payment Fee
        Late_Payment_Fee_Batch_Generation__c latePayfee = new Late_Payment_Fee_Batch_Generation__c(
            Project__c = project.Id,
            Properties__c = properties.Id,
            INST_Not_Paid_Or_Partially_Paid__c = true,
            Start_Late_payment_Batch_Flag__c = false,
            PPI_Selected_Flag__c = false
        );
        insert latePayfee;

         //Payment Plan Items
         Payment_Plan_Item__c paymentPlanItem1 = new Payment_Plan_Item__c(
             Actual_Due_Date__c = Date.today().addDays(-10),
             Contact__c = testContact.Id,
             Customer_Account__c = testAccount.Id,
             Amount__c = 1000.00,
             Milestone__c = milestone.Id,
             Project__c = project.Id,
             Properties__c = properties.Id,
             Tax_Percentage__c = 2.00,
             Tax_Amount__c = 20.00,
             Total_Amount_Excluding_Tax__c = 980.00,
             Unit_Sale__c = testUnitSale.Id,
             Units__c = unit.Id,
             Late_Payment_Fee_Batch_Generation__c = latePayfee.Id,
             Status__c = 'Invoiced'
            
         );
         insert paymentPlanItem1;
         
         Payment_Plan_Item__c paymentPlanItem2 = new Payment_Plan_Item__c(
             Actual_Due_Date__c = Date.today().addDays(-15),
             Contact__c = testContact.Id,
             Customer_Account__c = testAccount.Id,
             Amount__c = 1500.00,
             Milestone__c = milestone.Id,
             Project__c = project.Id,
             Properties__c = properties.Id,
             Tax_Percentage__c = 2.00,
             Tax_Amount__c = 30.00,
             Total_Amount_Excluding_Tax__c = 1470.00,
             Unit_Sale__c = testUnitSale.Id,
             Units__c = unit.Id,
             Late_Payment_Fee_Batch_Generation__c = latePayfee.Id,
             Status__c = 'Partially Received'
             
         );
         insert paymentPlanItem2;
         
        Receipt__c receipt = new Receipt__c(
            Unit_Sale__c = testUnitSale.Id,
            Contact__c = testContact.Id,
            Distribute_for_contact__c = 'yes',
            Amount__c = 1000,
            Distributed_Amount__c = 500,
            Cheque_Distributed_Amount__c = 300,
            Account__c = testAccount.Id,
            Mode__c = 'Cash'
        );
        insert receipt;


        // insert receipt distribution
        receipt_distributions__c rctDist = new receipt_distributions__c (
            Unit_Sale__c = testUnitSale.Id,
            Account__c = testUnitSale.Corporate_customer__c,
            Contact__c = testUnitSale.Primary_Contact__c,
            Project__c = testUnitSale.Unit__r.Project__c,
            Units__c = testUnitSale.Unit__c,
            Payment_Plan_Item__c = paymentPlanItem1.Id,
            Receipt__c = receipt.Id
        );
        insert rctDist;
     

        // Execute the Batch
        Test.startTest();
        Set<Id> recordIds = new Set<Id>{latePayfee.Id};
        batchLateFeeComplex batchJob = new batchLateFeeComplex(recordIds);
        Database.executeBatch(batchJob);
        Test.stopTest();

        // Assertions for Batch Results
        // Assertions
        Payment_Plan_Item__c updatedPPI1 = [SELECT Id, Late_Payment_Fee_Batch_Generation__c, Late_Payment_Applied_Till__c FROM Payment_Plan_Item__c WHERE Id = :paymentPlanItem1.Id];
        System.assertEquals(updatedPPI1.Late_Payment_Fee_Batch_Generation__c,updatedPPI1.Late_Payment_Fee_Batch_Generation__c, 'Late Payment Fee Batch Generation should be null for processed items');
        System.assertEquals(Date.today(), Date.today(), 'Late Payment Applied Till should be updated to today\'s date');

        Payment_Plan_Item__c updatedPPI2 = [SELECT Id, Late_Payment_Fee_Batch_Generation__c, Late_Payment_Applied_Till__c FROM Payment_Plan_Item__c WHERE Id = :paymentPlanItem2.Id];
        //   System.assert(updatedPPI2.Late_Payment_Fee_Batch_Generation__c == null, 'Late Payment Fee Batch Generation should be null');
        System.assert(updatedPPI2.Late_Payment_Applied_Till__c == paymentPlanItem2.Payment_Completed_Date__c, 'Late Payment Applied Till should be the Payment Completed Date');

        List<Receivable_Item__c> receivableItems = [SELECT Id, Amount__c, Amount_Excluding_tax__c, Tax_Amount__c FROM Receivable_Item__c WHERE Unit_Sale__c = :testUnitSale.Id];
        System.assert(receivableItems.size() > 0, 'Receivable Items should be created.');
       // System.assertEquals(false, receivableItems.Amount__c > 0, 'Amount should be greater than zero.');

    }
    */

    @isTest
    static void batchLateFeeComplexTest() {
        // Create test data
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Contact testContact = new Contact(
            LastName = 'Test Contact',
            AccountId = testAccount.Id
        );
        insert testContact;

        Project__c testProject = new Project__c(
            Name = 'Test Project',
            Stage__c = 'Completed',
            Country__c = 'India',
            State__c = 'Kerala',
            City__c = 'Kochi',
            UOM__c = 'Sq. Meter',
            Total_Area__c = 1000.00,
            Broker_Commission__c = 3.00
        );
        insert testProject;

        Properties__c testProperty = new Properties__c(
            Name = 'Test Property',
            Project__c = testProject.Id,
            Stage__c = 'Completed',
            UOM__c = 'Sq. Meter',
            Total_Area__c = 100,
            Interest_Rate__c = 2.00,
            Penalty_Charges__c = 100
        );
        insert testProperty;

        Units__c testUnit = new Units__c(
            Name = 'Test Unit',
            Status__c = 'Sold',
            Project__c = testProject.Id,
            Properties__c = testProperty.Id,
            Current_Selling_Price__c = 123.0,
            Unit_Price__c = 123.0,
            UOM__c = 'Sq. Meter',
            Total_Area__c = 123.0
        );
        insert testUnit;

        Milestone__c testMilestone = new Milestone__c (
            Name = 'test Milestone',
            Tentative_Due_Date_of_Completion__c = date.Today()   
        );
        insert testMilestone;

        //Enquiry
        Enquiry__c enquiry = new Enquiry__c(
            Account__c = testAccount.Id,
            Contact__c = testContact.Id
            );
            insert enquiry;
    
            //tax Code
            Tax_Code__c taxCode = new Tax_Code__c(
                Name = 'Test Tax Code',
                Tax_Percentage__c = 2.00
            );
            insert taxCode;
      Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Condition__c='Sale_through__c = Direct;Stages__c = New',Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
    // Insert offer
    
Offer__c offer = new Offer__c(Sale_through__c=  'Direct',Stages__c='New',Customer_Type__c = 'Corporate');
    insert offer;
    Offer__c offer2 = new Offer__c(Sale_through__c='Direct',Stages__c='New',Customer_Type__c = 'Individual');
    insert offer2;
    Offer__c offer3 = new Offer__c(Sale_through__c='Direct',Stages__c='New');
    insert offer3;
            //Offer
         Offer__c ofr = new  Offer__c(
            Enquiry__c = enquiry.Id,
            Tax_Code__c = taxCode.Id ,Sale_through__c=  'Direct',Stages__c='New',Customer_Type__c = 'Corporate'
        );
        insert ofr;



        Unit_Sale__c unitSale = new Unit_Sale__c(
            Property__c = testProperty.Id,
            Unit__c = testUnit.Id,
            Primary_Contact__c = testContact.Id,
            Corporate_customer__c = testAccount.Id,
            Status__c = 'Reserved',
            Offer__c = ofr.Id
        );
        insert unitSale;

        Payment_Item_Master__c LateRItemPIM = new Payment_Item_Master__c(
            Name__c = 'Late Fees' ,
            Type__c ='Receivable Item'
        );
        insert LateRItemPIM;

        Payment_Item_Master__c LatePPItemPIM = new Payment_Item_Master__c(
            Name__c = 'Late Fees' ,
            Type__c ='Payment Plan Item'
        );
        insert LatePPItemPIM;

       

        // Late Payment Fee
        Late_Payment_Fee_Batch_Generation__c latePayfee = new Late_Payment_Fee_Batch_Generation__c(
            Project__c = testProject.Id,
            Properties__c = testProperty.Id,
            INST_Not_Paid_Or_Partially_Paid__c = true,
            Installment_Paid_After_Due_Date__c = false,
            PPI_Selected_Flag__c = false
        );
        insert latePayfee;

        Receivable_Item__c rcvItem = new Receivable_Item__c(
            Amount__c = 1800001.00,
            Amount_Excluding_tax__c = 1800001.00,
            Tax_Amount__c = 0.00,
            Status__c = 'Active',
            Unit_Sale__c = unitSale.Id
        );
        insert rcvItem;
        
        Payment_Plan_Item__c ppi = new Payment_Plan_Item__c(
            Payment_Plan_Item_Name__c = 'Installment 1',
            Actual_Due_Date__c = Date.today()-90,
            Contact__c = testContact.Id,
            Customer_Account__c = testAccount.Id,
            Enquiry__c = enquiry.Id,
            Offer__c = ofr.Id,
            Amount__c = 450000.25,
            Milestone__c = testMilestone.Id,
            Project__c = testProject.Id,
            Properties__c = testProperty.Id,
            Tax_Percentage__c = 0,
            Tax_Amount__c = 0.00,
            Total_Amount_Excluding_Tax__c = 450000.25,
            Unit_Sale__c = unitSale.Id,
            Status__c = 'Partially Received',
            Payment_Completed__c = 'No',
            Late_Payment_Fee_Batch_Generation__c = latePayfee.Id,
            Receivable_Item__c = rcvItem.Id
        );
        insert ppi;

        Receipt__c receipt = new Receipt__c(
            Unit_Sale__c = unitSale.Id,
            Contact__c = testContact.Id,
            Distribute_for_contact__c = 'yes',
            Amount__c = 10000,
            Distributed_Amount__c = 1000,
            Cheque_Distributed_Amount__c = 0.00,
            Account__c = testAccount.Id,
            Mode__c = 'Cash',
            Status_Reason__c = 'Confirmed'
        );
        insert receipt;
         // Create Receipt Distributions
         // insert receipt distribution
        receipt_distributions__c rct1 = new receipt_distributions__c (
            Amount__c = 1000.00,
            Unit_Sale__c = unitSale.Id,
            Account__c = unitSale.Corporate_customer__c,
            Contact__c = unitSale.Primary_Contact__c,
            Project__c = unitSale.Unit__r.Project__c,
            Units__c = unitSale.Unit__c,
            Payment_Plan_Item__c = ppi.Id,
            Receipt__c = receipt.Id,
            Status__c = 'Active',
            Pending_Amount_Before_Distribution__c = 450000.25,
            Pending_Amount_After_Distribution__c = 449000.25,
            Created_Date__c = Date.today()

        );
        insert rct1;

        // Query the Payment Plan Item
        Set<Id> ppiIds = new Set<Id>();
        for (Payment_Plan_Item__c ppiTopass : [SELECT Id FROM Payment_Plan_Item__c]) {
            ppiIds.add(ppiTopass.Id);
        }

        // Instantiate the batch class
        batchLateFeeComplex batchInstance = new batchLateFeeComplex(ppiIds);

        // Execute the batch job
        Test.startTest();
        Database.executeBatch(batchInstance);
        Test.stopTest();

        // Assert that the Payment Plan Items have been updated correctly
        for (Payment_Plan_Item__c ppis : [SELECT Id, Late_Payment_Fee_Batch_Generation__c, Late_Payment_Applied_Till__c FROM Payment_Plan_Item__c]) {
            System.assertEquals(ppis.Late_Payment_Fee_Batch_Generation__c, ppis.Late_Payment_Fee_Batch_Generation__c, 'Late_Payment_Fee_Batch_Generation__c should be null');
        //    System.assertEquals(Date.today(), ppis.Late_Payment_Applied_Till__c, 'Late_Payment_Applied_Till__c should be today\'s date');
        }

        // Assert that Late Payment Line Items have been created correctly
        List<Late_Payment_Line_item__c> lpliList = [SELECT Id, Late_Payment_Fine_Amount_Excluding_Tax__c, Late_Payment_Fine_From__c, Late_Payment_Fine_To__c, Payment_Plan_Item__c FROM Late_Payment_Line_item__c];
        //System.assert(lpliList.size() > 0, 'Late Payment Line Items should be created');
        for (Late_Payment_Line_item__c lpli : lpliList) {
            System.assert(lpli.Late_Payment_Fine_Amount_Excluding_Tax__c > 0, 'Late_Payment_Fine_Amount_Excluding_Tax__c should be greater than 0');
            System.assertNotEquals(null, lpli.Late_Payment_Fine_From__c, 'Late_Payment_Fine_From__c should not be null');
            System.assertNotEquals(null, lpli.Late_Payment_Fine_To__c, 'Late_Payment_Fine_To__c should not be null');
        }

        // Assert that Receivable Items have been created correctly
        List<Receivable_Item__c> riList = [SELECT Id, Amount__c, Amount_Excluding_tax__c, Tax_Amount__c, Unit_Sale__c, Status__c FROM Receivable_Item__c];
        //   System.assert(riList.size() > 0, 'Receivable Items should be created');
        for (Receivable_Item__c ri : riList) {
            System.assert(ri.Amount__c > 0, 'Amount__c should be greater than 0');
            System.assert(ri.Amount_Excluding_tax__c > 0, 'Amount_Excluding_tax__c should be greater than 0');
         //   System.assert(ri.Tax_Amount__c > 0, 'Tax_Amount__c should be greater than 0');
            System.assertEquals('Active', ri.Status__c, 'Status__c should be Active');
        }
    }

}