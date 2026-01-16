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
public class offerTaxSetupTest {
    @testSetup
    static void setup() {
    // Insert test data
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
      Total_Area__c = 100,
        BCC_Date__c = Date.newInstance(2020, 9, 2)
    );
    insert properties;
    
     //Create country


     Country__c country = new Country__c(Name = 'Test Country');
        Insert country;
             Country__c country2 = new Country__c(Name = 'Test Country');
        Insert country2;
                     Country__c country3 = new Country__c(Name = 'Test Country');
        Insert country3;
                             Country__c country4 = new Country__c(Name = 'Test Country');
        Insert country4;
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
      Total_Area__c = 123,
        Use_Permit__c = 'Residential',
        First_Supply_Completed__c = True
    );
    insert unit;
        //Tax code
        Tax_Code__c taxCode = new Tax_Code__c(Status__c='Active',Name='Tax code',Tax_Percentage__c=0);
        insert taxCode;
        
        Tax_Code__c taxCode2 = new Tax_Code__c(Status__c='Active',Name='Tax code2',Tax_Percentage__c=0);
        insert taxCode2;
        
                Tax_Code__c taxCode3= new Tax_Code__c(Status__c='Active',Name='Tax code3',Tax_Percentage__c=0);
        insert taxCode3;
            //Tax rule master
    Tax_Rule_Master__c taxRuleMaster = new Tax_Rule_Master__c(Country__c=country.Id,Name='Tax Rule Master',Order__c=1,Status__c='Active',Tax_Code__c=taxCode.Id,Transaction_Type__c='Sales');
        insert taxRuleMaster;
    //Tax rule
    Tax_Rules__c taxRule5 = new Tax_Rules__c(Entity__c='Properties__c',Field_Name__c='BCC_Date__c',Field_Type__c='Date',Name='Rule for Year',Operator__c='EQ',Primary_Field__c='Id',Rule_Order__c=5,Status__c='Active',Tax_Rule_Master__c=taxRuleMaster.Id,Value__c='4',Related_Rule__c=null);
                                insert taxRule5;
    Tax_Rules__c taxRule4 = new Tax_Rules__c(Entity__c='Properties__c',Field_Name__c='BCC_Date__c',Field_Type__c='Date',Name='Rule for Year',Operator__c='LT',Primary_Field__c='Id',Rule_Order__c=4,Status__c='Active',Tax_Rule_Master__c=taxRuleMaster.Id,Value__c='7',Related_Rule__c=taxRule5.Id);
                                insert taxRule4;
    Tax_Rules__c taxRule3 = new Tax_Rules__c(Entity__c='Properties__c',Field_Name__c='BCC_Date__c',Field_Type__c='Date',Name='Rule for Year',Operator__c='GT',Primary_Field__c='Id',Rule_Order__c=3,Status__c='Active',Tax_Rule_Master__c=taxRuleMaster.Id,Value__c='3',Related_Rule__c=taxRule4.Id);
                                insert taxRule3;
            Tax_Rules__c taxRule2 = new Tax_Rules__c(Entity__c='Units__c',Field_Name__c='First_Supply_Completed__c',Field_Type__c='Boolean',Name='Tax Rule for First Sale',Operator__c='EQ',Primary_Field__c='Id',Rule_Order__c=2,Status__c='Active',Tax_Rule_Master__c=taxRuleMaster.Id,Value__c='1',Related_Rule__c=taxRule3.Id,Condition_Type__c = 'AND');
                        insert taxRule2;
    Tax_Rules__c taxRule1 = new Tax_Rules__c(Entity__c='Units__c',Field_Name__c='Use_Permit__c',Field_Type__c='Picklist',Name='Zero Rated Tax Rule for Use Permit Residential',Operator__c='EQ',Primary_Field__c='Id',Rule_Order__c=1,Status__c='Active',Tax_Rule_Master__c=taxRuleMaster.Id,Value__c='Residential',Related_Rule__c=taxRule2.Id);
                insert taxRule1;

    Tax_Rule_Master__c taxRuleMaster2 = new Tax_Rule_Master__c(Country__c=country2.Id,Name='Tax Rule Master 2',Order__c=2,Status__c='Active',Tax_Code__c=taxCode2.Id,Transaction_Type__c='Sales');
        insert taxRuleMaster2;
                    Tax_Rules__c taxRule6 = new Tax_Rules__c(Entity__c='Units__c',Field_Name__c='First_Supply_Completed__c',Field_Type__c='Boolean',Name='Tax Rule for First Sale',Operator__c='EQ',Primary_Field__c='Id',Rule_Order__c=1,Status__c='Active',Tax_Rule_Master__c=taxRuleMaster2.Id,Value__c='1');
                        insert taxRule6;
    Tax_Rule_Master__c taxRuleMaster3 = new Tax_Rule_Master__c(Country__c=country3.Id,Name='Tax Rule Master 2',Order__c=3,Status__c='Active',Tax_Code__c=taxCode2.Id,Transaction_Type__c='Sales');
        insert taxRuleMaster3;
            Tax_Rules__c taxRule7 = new Tax_Rules__c(Entity__c='Units__c',Field_Name__c='Use_Permit__c',Field_Type__c='Picklist',Name='Zero Rated Tax Rule for Use Permit Residential',Operator__c='EQ',Primary_Field__c='Id',Rule_Order__c=1,Status__c='Active',Tax_Rule_Master__c=taxRuleMaster3.Id,Value__c='Residential');
                insert taxRule7;
       Tax_Rule_Master__c taxRuleMaster4= new Tax_Rule_Master__c(Country__c=country4.Id,Name='Tax Rule Master 2',Order__c=4,Status__c='Active',Tax_Code__c=taxCode2.Id,Transaction_Type__c='Sales');
        insert taxRuleMaster4;
    Tax_Rules__c taxRule8= new Tax_Rules__c(Entity__c='Properties__c',Field_Name__c='BCC_Date__c',Field_Type__c='Date',Name='Rule for Year',Operator__c='GT',Primary_Field__c='Id',Rule_Order__c=3,Status__c='Active',Tax_Rule_Master__c=taxRuleMaster4.Id,Value__c='3');
    insert taxRule8;
    //Insert offer
    
            Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Condition__c='Sale_through__c = Direct;Stages__c = New',Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
    // Insert offer
    
// Offer__c offer = new Offer__c(Account__c = testAccount.Id,Contact__c = testContact.Id,Enquiry__c = testEnquiry.Id,Unit__c = unit.Id,Sale_through__c=  'Direct',Stages__c='New',Customer_Type__c = 'Corporate');
//     insert offer;
//     Offer__c offer2 = new Offer__c(Sale_through__c='Direct',Stages__c='New',Customer_Type__c = 'Individual');
//     insert offer2;
//     Offer__c offer3 = new Offer__c(Sale_through__c='Direct',Stages__c='New');
//     insert offer3;
Offer__c offer = new Offer__c(Account__c=testAccount.Id,Contact__c=testContact.Id,Country__c=country.Id,Unit__c=unit.Id,Transaction_Type__c='Sales',Sale_through__c='Direct',Stages__c='New',Customer_Type__c = 'Individual');
insert offer;
Offer__c offer2 = new Offer__c(Account__c=testAccount.Id,Contact__c=testContact.Id,Country__c=country2.Id,Unit__c=unit.Id,Transaction_Type__c='Sales',Sale_through__c='Direct',Stages__c='New',Customer_Type__c = 'Individual');
insert offer2;
Offer__c offer3 = new Offer__c(Account__c=testAccount.Id,Contact__c=testContact.Id,Country__c=country3.Id,Unit__c=unit.Id,Transaction_Type__c='Sales',Sale_through__c='Direct',Stages__c='New',Customer_Type__c = 'Individual');
insert offer3;
Offer__c offer4  = new Offer__c(Account__c=testAccount.Id,Contact__c=testContact.Id,Country__c=country4.Id,Unit__c=unit.Id,Transaction_Type__c='Sales',Sale_through__c='Direct',Stages__c='New',Customer_Type__c = 'Corporate');
insert offer4;
}
    
        @isTest
    static void testBatchExecution() {
        List<Offer__c> offer = [SELECT Id,Account__c,Contact__c,Country__c,Customer_Type__c,Unit__c,Transaction_Type__c,Tax_Code__c FROM Offer__c WHERE Tax_Code__r.Name = 'Tax code'];
         List<Offer__c> offers = [SELECT Id,Account__c,Contact__c,Country__c,Customer_Type__c,Unit__c,Transaction_Type__c,Tax_Code__c FROM Offer__c WHERE Tax_Code__r.Name = 'Tax code2'];
                 List<Offer__c> offe = [SELECT Id,Account__c,Contact__c,Country__c,Customer_Type__c,Unit__c,Transaction_Type__c FROM Offer__c WHERE Tax_Code__r.Name = 'Tax code3'];
                // Perform assertions to verify expected outcomes
        // System.assertEquals('Tax code', offer[0].Tax_Code__c, 'Tax Code should be set to Tax code');
        // System.assertEquals('Tax code2', offers[0].Tax_Code__c, 'Tax Code should be set to Tax code');
        //         System.assertEquals('Tax code3', offe[0].Tax_Code__c, 'Tax Code should be set to Tax code');
    }
}