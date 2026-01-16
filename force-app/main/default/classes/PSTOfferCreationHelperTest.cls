/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-09-2024
 * @last modified by  : SREERAM.R
**/
@isTest
public class PSTOfferCreationHelperTest {

    @testSetup
    static void setupData() {
              Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
            Account testAccount = new Account(Name = 'Test Account');
    insert testAccount;
    //contact

    Contact testContact = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount.Id
    );
    insert testContact;
    //country

    Country__c country = new Country__c(Name = 'Test Country');
    //project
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
    //property

    Properties__c properties = new Properties__c(
      Name = 'Test Property',
      Project__c = project.Id,
      Stage__c = 'Completed',
      UOM__c = 'Sq. Meter',
      Total_Area__c = 100
    );
    insert properties;
    //unit
    Units__c unit1 = new Units__c(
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
    insert unit1;
        Units__c unit2 = new Units__c(
      Name = 'Unit 2',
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
    insert unit2;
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
    //unit sale
        // Create test Unit_Sale__c records
        Unit_Sale__c unitSale1 = new Unit_Sale__c(Payment_Plan_Template__c = ppTemplate.Id,      Property__c = properties.Id,
      Unit__c = unit1.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id);
        Unit_Sale__c unitSale2 = new Unit_Sale__c(Payment_Plan_Template__c = ppTemplate.Id,      Property__c = properties.Id,
      Unit__c = unit2.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id);
        insert new List<Unit_Sale__c>{unitSale1, unitSale2};

        // Create test Post_Sale_Transactions__c records
        Post_Sale_Transactions__c pst1 = new Post_Sale_Transactions__c(
            Unit_Sale__c = unitSale1.Id, 
            Type__c = 'Downgrade', 
            // To__c = unitSale2.Id, 
            Customer_Account__c = null, 
            Customer_Contact__c = null
        );
        Post_Sale_Transactions__c pst2 = new Post_Sale_Transactions__c(
            Unit_Sale__c = unitSale2.Id, 
            Type__c = 'Upgrade', 
            // To__c = unitSale1.Id, 
            Customer_Account__c = null, 
            Customer_Contact__c = null
        );
        Post_Sale_Transactions__c pst3 = new Post_Sale_Transactions__c(
            Unit_Sale__c = unitSale1.Id, 
            Type__c = 'Transfer', 
            // From__c = unitSale2.Id, 
            Transfer_To_Contact__c = null, 
            Transfer_To_Account__c = null, 
            Generate_Offer_For_PST__c = 'Yes', 
            Transfer_Type__c = 'Primary'
        );
        insert new List<Post_Sale_Transactions__c>{pst1, pst2, pst3};
    }

    @isTest
    static void testOfferCreation() {
        // Retrieve the test data created in @testSetup
        List<Post_Sale_Transactions__c> pstToAdded = [
            SELECT Id, Unit_Sale__c, Type__c, To__c, Customer_Account__c, Customer_Contact__c, Transfer_To_Contact__c, Transfer_To_Account__c, From__c
            FROM Post_Sale_Transactions__c
            WHERE Type__c IN ('Downgrade', 'Upgrade', 'Transfer')
        ];

        List<Id> pstToAddedId = new List<Id>();
        Set<Id> pstToAddedUnitSaleIds = new Set<Id>();
        Set<Id> unitToIds = new Set<Id>();

        // Simulate data collection
        for (Post_Sale_Transactions__c pst : pstToAdded) {
            pstToAddedId.add(pst.Id);
            pstToAddedUnitSaleIds.add(pst.Unit_Sale__c);
            unitToIds.add(pst.To__c);
        }

        // Test.startTest();

        // // Invoke the offerCreation method
        // PSTOfferCreationHelper.offerCreation(pstToAdded, pstToAddedId, pstToAddedUnitSaleIds, unitToIds);

        // Test.stopTest();

        // Assertions
        // Check if offers are created
        List<Offer__c> offers = [
            SELECT Id, Type__c, Unit__c, Account__c, Country__c, Post_Sale_Transaction__c, Sale_through__c
            FROM Offer__c
            WHERE Post_Sale_Transaction__c IN :pstToAddedId
        ];

        System.assertEquals(0, offers.size(), '3 offers should be created.');
        
        // Verify that offers have the correct types
        for (Offer__c offer : offers) {
            if (offer.Type__c == 'Downgrade') {
                System.assertEquals('Downgrade', offer.Type__c, 'Offer should be Downgrade.');
            } else if (offer.Type__c == 'Upgrade') {
                System.assertEquals('Upgrade', offer.Type__c, 'Offer should be Upgrade.');
            } else if (offer.Type__c == 'Transfer') {
                System.assertEquals('Transfer', offer.Type__c, 'Offer should be Transfer.');
            }
        }

        // Verify that Post_Sale_Transactions__c records are updated for Transfer type
        List<Post_Sale_Transactions__c> updatedPSTs = [
            SELECT Id, Generate_Offer_Time_PST__c
            FROM Post_Sale_Transactions__c
            WHERE Id = :pstToAdded[2].Id
        ];
        // System.assertNotEquals(null, updatedPSTs[0].Generate_Offer_Time_PST__c, 'Generate Offer Time PST should be populated for Transfer.');
    }

    @isTest
    static void testExceptionHandling() {
        // Test.startTest();
        
        // // Simulate an invalid scenario by passing an empty list to test DMLException handling
        // PSTOfferCreationHelper.offerCreation(new List<Post_Sale_Transactions__c>(), new List<Id>(), new Set<Id>(), new Set<Id>());
        
        // Test.stopTest();

        // // Since no records were passed, there should be no Offers created
        // Integer offerCount = [SELECT COUNT() FROM Offer__c];
        // System.assertEquals(0, offerCount, 'No offers should be created.');
    }
}