@isTest
public class offerTriggerPSTBrokerManagementTest {
    @isTest
static void testBrokerAccounts() {
     Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
      Insert documentMaster3;
            Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
      Insert documentMaster10;
            Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
      Insert documentMaster11;
      Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
      Insert eventMaster3;   
   // Create Account
    Account testAccount = new Account(Name = 'Test Account 1', Industry = 'Technology', Type = 'Broker');
    insert testAccount;
    // Create Contacts
    Contact testContact = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount.Id
     // Type__c = 'Broker'
    );
    insert testContact;
    // Tax code
     Tax_Code__c taxCode = new Tax_Code__c(Name = 'Test Tax Code',Tax_Percentage__c = 2.00);
     insert taxCode;
    // Enquiry
     
    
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
    Enquiry__c enq = new Enquiry__c (Units__c = unit.Id);
     insert enq;
     // Broker Account
         Account brokerAccount1 = new Account (
             Name = 'Test Broker Account 1',
             RecordTypeId = '012QH000000koBVYAY',
             Type = 'Broker',
             Broker_Tax_Code__c = taxCode.Id,
            Enquiry__c = enq.Id,
            Status__c = 'Approved'
        );
        insert brokerAccount1;
    
		 Account brokerAccount2 = new Account (
             Name = 'Test Broker Account 2',
             RecordTypeId = '012QH000000koBVYAY',
             Type = 'Broker',
             Broker_Tax_Code__c = taxCode.Id,
            Enquiry__c = enq.Id,
            Status__c = 'Approved'
        );
        insert brokerAccount2;    
 
        // Broker Contaact
        Contact brokerContact1 = new Contact (
            LastName = 'Test Broker Contact 1',
            RecordTypeId = '012QH000000koBXYAY',
            Type__c = 'Broker',
            Email = 'testbroker@abcd.com',
            Enquiry__c = enq.Id,
            Status__c = 'Approved'      
        );
        insert brokerContact1;
    Contact brokerContact2 = new Contact (
            LastName = 'Test Broker Contact 2',
            RecordTypeId = '012QH000000koBXYAY',
            Type__c = 'Broker',
            Email = 'testbroker@abcd.com',
            Enquiry__c = enq.Id,
            Status__c = 'Approved'      
        );
        insert brokerContact2;
    
    
    
    Unit_Sale__c unitSale = new Unit_Sale__c(
      Property__c = properties.Id,
      Unit__c = unit.Id,
      Primary_Contact__c = brokerContact1.Id,
      Corporate_customer__c = brokerAccount1.Id,
      Status__c = 'Sold'
    );
    insert unitSale;
    
    //Joint Owner
    Joint_Owner__c jointowner =  new Joint_Owner__c(
    	Customer_Type__c = 'Individual',
        Customer_Name__c = testContact.Id,
        Unit_Sale__c = unitSale.Id
        );
    	insert jointowner;

     Post_Sale_Transactions__c pst1 = new Post_Sale_Transactions__c(
            Unit_Sale__c = unitSale.Id, 
            Type__c = 'Downgrade', 
        	Customer_Account__c =  brokerAccount1.Id, 
            Customer_Contact__c = brokerContact1.Id
        );
    insert pst1;
    // create offer
    List < Offer__c> offerlist = new List < Offer__c>();
    for (Integer i = 0; i < 3; i++) {
            Offer__c ofr = new Offer__c(
					Unit__c =unit.Id,
                	Account__c =brokerAccount1.Id,
    				Contact__c = brokerContact1.Id,
                	Type__c= 'New',
                	Country__c= country.Id,
                	Joint_Owner__c = jointowner.Id, 
					Post_Sale_Transaction__c =pst1.Id
                	//Sale_through__c = 'Direct'
                	);
                	offerlist.add(ofr);
            }
        insert offerlist;

          Test.startTest();

        // Create an instance of the class
		OfferTriggerPSTBrokerManagement offerTriggerHelper = new OfferTriggerPSTBrokerManagement();

			// Call the instance method
			offerTriggerHelper.afterInsert(offerlist);

        Test.stopTest();

        // Assertions
        

        System.assertEquals(3, offerlist.size(), '5 offers should be created.');
              


    
}
    
}