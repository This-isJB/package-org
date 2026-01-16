/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-06-2024
 * @last modified by  : SREERAM.R
**/
@isTest
public class queryTaxRuleMastersTest {
    
    @testSetup
    static void setupTestData() {
             Country__c country = new Country__c(Name = 'Test Country');
Insert country;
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
        // Create test Offer__c record
Offer__c testOffer = new Offer__c(Country__c=country.Id,Transaction_Type__c='Sales',Sale_through__c=  'Direct',Stages__c='New',Customer_Type__c = 'Corporate');
    insert testOffer;
             //Create country




                //Tax code
        Tax_Code__c taxCode = new Tax_Code__c(Status__c='Active',Name='Tax code',Tax_Percentage__c=0);
        insert taxCode;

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

    }

    @isTest
    static void testQueryTaxRuleMaster() {
        // Query the Offer__c record created in @testSetup
        Offer__c testOffer = [SELECT Id FROM Offer__c LIMIT 1];
        
        // Call the method to test
        List<Tax_Rule_Master__c> result = queryTaxRuleMasters.queryTaxRuleMaster(testOffer.Id);
    }
}