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
public class OfferConvertUnitSaleTest {
@testSetup
    public static void testData(){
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
            //Create milestone    
Milestone__c milestone = new Milestone__c(
      Name = 'Milestone test',
      Tentative_Due_Date_of_Completion__c = Date.today()
    );
    insert milestone;
        //Insert offer
    //Create enquiry
    Enquiry__c testEnquiry = new Enquiry__c(
      Account__c = testAccount.Id,
      Contact__c = testContact.Id);
      insert testEnquiry;
      Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;
Offer__c offer = new Offer__c(Account__c=testAccount.Id,Contact__c=testContact.Id,Country__c=country.Id,Customer_Type__c='Corporate',Document_Uploaded__c=True,Enquiry__c=testEnquiry.Id,Generate_Payment_Plan_Flag__c=True,Genrate_Offer_Payment_Plan__c='Yes',Unit__c=unit.Id);
    insert offer;
            // Create Accounts
            Account testAccount2 = new Account(Name = 'Test Account 1', Industry = 'Technology', Type = 'Prospect');
    insert testAccount2;
    // Create Contacts
    Contact testContact2 = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount2.Id
    );
    insert testContact2;
        //Insert joint owner
            Joint_Owner__c jointOwner = new Joint_Owner__c(Company_Name__c=testAccount2.Id,Customer_Name__c=testContact2.Id,Customer_Type__c='Corporate',Offer__c=offer.Id);
        insert jointOwner;
//Insert offer item
Offer_Item__c offerItem = new Offer_Item__c(Offer__c=offer.Id,Amount__c=500,Amount_Excluding_Tax__c=500);
        insert offerItem;
   //Insert offer payment plan item
    
Offer_Payment_Plan_Item__c offerItem1 = new Offer_Payment_Plan_Item__c(
      Offer__c = offer.Id,
      Name__c = 'Item 1',
      validation__c = true,
      Amount__c= 250,
    Offer_Item__c= offerItem.Id
    );
    Offer_Payment_Plan_Item__c offerItem2 = new Offer_Payment_Plan_Item__c(
      Offer__c = offer.Id,
      Name__c = 'Item 2',
      validation__c = true,
      Amount__c= 250,
      Offer_Item__c= offerItem.Id
    );
    insert new List<Offer_Payment_Plan_Item__c>{ offerItem1, offerItem2 };
    }
@IsTest
    public static void testMet(){
        Offer__c offer = [SELECT Id FROM Offer__c LIMIT 1];
        offer.Document_Uploaded__c = True;
        offer.Convert_to_Unit_Sale__c = 'Yes';
        // update offer;
    }
}