/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 10-08-2024
 * @last modified by  : SREERAM.R
 **/
@isTest
public class PstAmendmentPaymentPlanRetieveTest {
  @isTest
  static void testGetppitems() {
    //account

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
    //unit sale

    Unit_Sale__c unitSale = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id
    );
    insert unitSale;

    

    //receivable item
    Receivable_Item__c receivableItem = new Receivable_Item__c(
      Name__c = 'Test Receivable Item',
      Unit_Sale__c = unitSale.Id
    );
    insert receivableItem;

    //pst

    Post_Sale_Transactions__c pst = new Post_Sale_Transactions__c(
      Unit_Sale__c = unitSale.Id,
      Type__c = 'Variation Agreement',
      Receivable_Item__c = receivableItem.Id
    );
    insert pst;

    Payment_Plan_Item__c ppi = new Payment_Plan_Item__c(
      Unit_Sale__c = unitSale.Id,
      Receivable_Item__c = receivableItem.Id,
      Status__c = 'Not Invoiced',
      Post_Sale_Transaction__c = pst.Id
    );
    insert ppi;
    
    Test.startTest();
    List<Payment_Plan_Item__c> result = PstAmendmentPaymentPlanRetieve.getppitems(
      pst.Id
    );
    Test.stopTest();

    System.assertNotEquals(null, result);
    System.assertEquals(1, result.size());
    System.assertEquals(ppi.Id, result[0].Id);
  }

  @isTest
  static void testGetppitemsInvoiced() {
    // Create test data

    //account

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
    //unit sale

    Unit_Sale__c unitSale = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id
    );
    insert unitSale;

    

    //receivable item
    Receivable_Item__c receivableItem = new Receivable_Item__c(
      Name__c = 'Test Receivable Item',
      Unit_Sale__c = unitSale.Id
    );
    insert receivableItem;

    //pst

    Post_Sale_Transactions__c pst = new Post_Sale_Transactions__c(
      Unit_Sale__c = unitSale.Id,
      Type__c = 'Variation Agreement',
      Receivable_Item__c = receivableItem.Id
    );
    insert pst;

    Payment_Plan_Item__c ppi = new Payment_Plan_Item__c(
      Unit_Sale__c = unitSale.Id,
      Receivable_Item__c = receivableItem.Id,
      Status__c = 'Invoiced',
      Post_Sale_Transaction__c = pst.Id
    );
    insert ppi;


    Test.startTest();
    List<Payment_Plan_Item__c> result = PstAmendmentPaymentPlanRetieve.getppitemsInvoiced(
      pst.Id
    );
    Test.stopTest();

    System.assertNotEquals(null, result);
    System.assertEquals(1, result.size());
    System.assertEquals(ppi.Id, result[0].Id);
  }

  @isTest
  static void testGetmilestone() {
    // Create test data
    //account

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
    //unit sale

    Unit_Sale__c unitSale = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit.Id,
      Primary_Contact__c = testContact.Id,
      Corporate_customer__c = testAccount.Id
    );
    insert unitSale;

    

    //receivable item
    Receivable_Item__c receivableItem = new Receivable_Item__c(
      Name__c = 'Test Receivable Item',
      Unit_Sale__c = unitSale.Id
    );
    insert receivableItem;

    //pst

    Post_Sale_Transactions__c pst = new Post_Sale_Transactions__c(
      Unit_Sale__c = unitSale.Id,
      Type__c = 'Variation Agreement',
      Receivable_Item__c = receivableItem.Id
    );
    insert pst;
    
    
    

    Milestone__c milestone = new Milestone__c(
      Name = 'Milestone test',
      Tentative_Due_Date_of_Completion__c = Date.today()
    );
    insert milestone;

    Test.startTest();
    List<Milestone__c> result = PstAmendmentPaymentPlanRetieve.getmilestone(
      pst.Id
    );
    Test.stopTest();

    System.assertNotEquals(null, result);
    System.assertEquals(0, result.size());
  }

  @isTest
  static void testGetreceivableItems() {
    // Create test data
    Receivable_Item__c receivableItem = new Receivable_Item__c(
      Name__c = 'Test Receivable Item'
    );
    insert receivableItem;

    Post_Sale_Transactions__c pst = new Post_Sale_Transactions__c(
      Receivable_Item__c = receivableItem.Id
    );
    insert pst;

    Test.startTest();
    List<Receivable_Item__c> result = PstAmendmentPaymentPlanRetieve.getreceivableItems(
      pst.Id
    );
    Test.stopTest();

    System.assertNotEquals(null, result);
    System.assertEquals(1, result.size());
    System.assertEquals(receivableItem.Id, result[0].Id);
  }

  @isTest
  static void testGetPaymentPlanItems() {
    Test.startTest();
    List<Payment_Item_Master__c> result = PstAmendmentPaymentPlanRetieve.getPaymentPlanItems();
    Test.stopTest();

    System.assertNotEquals(null, result);
    // Add assertions based on expected data if needed
  }

  @isTest
  static void testSaveDraftValues() {
    // Create test data
    List<Payment_Plan_Item__c> items = new List<Payment_Plan_Item__c>();
    Payment_Plan_Item__c item = new Payment_Plan_Item__c();
    insert item;
    items.add(item);

    Test.startTest();
    PstAmendmentPaymentPlanRetieve.saveDraftValues(items);
    Test.stopTest();

    // Retrieve the item again to check if it was updated
    item = [SELECT Id FROM Payment_Plan_Item__c WHERE Id = :item.Id];
    System.assertNotEquals(null, item);
    // Add assertions based on expected data if needed
  }
}