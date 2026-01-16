@IsTest
public class offerGeneratePaymentPlanTest {
    @IsTest
    static void testMethodName() {
        Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
        Insert documentMaster3;
        Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
        Insert documentMaster10;
        Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
        Insert documentMaster11;
        Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Document_Master__c = documentMaster3.Id,Name='Identity Proof',Object__c='Offer__c',Required__c =True);
        Insert eventMaster3;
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
            Broker_Commission__c = 3.00,
            Administration_Fee__c = 1000  
            
        );
        insert project;
        //Create property
        
        
        Properties__c properties = new Properties__c(
            Name = 'Test Property',
            Project__c = project.Id,
            Stage__c = 'Completed',
            UOM__c = 'Sq. Meter',
            Total_Area__c = 100,
            Admin_Fee__c = 500 
            
        );
        insert properties;
        //Create country
        
        
        Country__c country = new Country__c(Name = 'Test Country');
        Insert country;
        //Create milestone    
        Milestone__c milestone = new Milestone__c(
            Name = 'Milestone test',
            Tentative_Due_Date_of_Completion__c = Date.today(),
            Actual_Date_of_Completion__c  = Date.today()
        );
        insert milestone;
        Milestone__c milestone2 = new Milestone__c(
            Name = 'Milestone test',
            Tentative_Due_Date_of_Completion__c = Date.today()
        );
        insert milestone2;
        //Create unit
        Units__c unit = new Units__c(
            Name = 'Unit 1',
            Status__c = 'Available',
            Country__c = country.Id,
            Project__c = project.Id,
            Properties__c = properties.Id,
            Batch_Handover_Flag__c = false,
            View__c = 'Palm View',
            Type__c = 'Shop',
            Current_Selling_Price__c = 123456,
            Unit_Price__c = 123456,
            UOM__c = 'Sq. Meter',
            Total_Area__c = 123,
            Use_Permit__c = 'Residential',
            Balconies__c = 1,
            Bathrooms__c = 1,
            Bedrooms__c = 1,
            Floor__c = 1,
            Internal_Area__c = 100
        );
        insert unit;
        //Insert receivable item
        Payment_Item_Master__c receivableItem= new Payment_Item_Master__c(Type__c = 'Receivable Item',Name = 'Apartment Price',Amount_Field__c='Total_amount_excluding_tax__c',Amount_Percentage__c=100,Category__c='Sales',Display_Order__c=1,Main_item__c=True,Object_Name__c='Offer__c');
        insert receivableItem;
        Payment_Item_Master__c receivableItem5= new Payment_Item_Master__c(Type__c = 'Receivable Item',Name = 'Apartment Price',Amount_Field__c='Total_amount_excluding_tax__c',Amount_Percentage__c=100,Category__c='Sales',Display_Order__c=1,Main_item__c=False,Object_Name__c='Offer__c');
        insert receivableItem5;
        //Insert payment plan item
        Payment_Item_Master__c paymentPlanItem= new Payment_Item_Master__c(Type__c = 'payment plan item',Name = 'Payment Plan Item');
        insert paymentPlanItem;
        //Insert receivable item
        Payment_Item_Master__c receivableItem2= new Payment_Item_Master__c(Type__c = 'Receivable Item',Name = 'Apartment Price',Amount_Field__c='Unit_Price__c',Amount_Percentage__c=100,Category__c='Sales',Display_Order__c=1,Main_item__c=False,Object_Name__c='Units__c');
        insert receivableItem2;
        Payment_Item_Master__c receivableItem6= new Payment_Item_Master__c(Type__c = 'Receivable Item',Name = 'Apartment Price',Amount_Field__c='Unit_Price__c',Amount_Percentage__c=100,Category__c='Sales',Display_Order__c=1,Main_item__c=True,Object_Name__c='Units__c');
        insert receivableItem6;
        
        //Insert receivable item
        Payment_Item_Master__c receivableItem3= new Payment_Item_Master__c(Type__c = 'Receivable Item',Name = 'Receivable Item',Amount_Field__c='Admin_Fee__c',Amount_Percentage__c=100,Category__c='Sales',Display_Order__c=1,Main_item__c=False,Object_Name__c='Properties__c');
        insert receivableItem3;
        Payment_Item_Master__c receivableItem7= new Payment_Item_Master__c(Type__c = 'Receivable Item',Name = 'Receivable Item',Amount_Field__c='Admin_Fee__c',Amount_Percentage__c=100,Category__c='Sales',Display_Order__c=1,Main_item__c=True,Object_Name__c='Properties__c');
        insert receivableItem7;
        
        //Insert receivable item
        Payment_Item_Master__c receivableItem4= new Payment_Item_Master__c(Type__c = 'Receivable Item',Name = 'Receivable Item',Amount_Field__c='Administration_Fee__c',Amount_Percentage__c=100,Category__c='Sales',Display_Order__c=1,Main_item__c=False,Object_Name__c='Project__c');
        insert receivableItem4;
        Payment_Item_Master__c receivableItem8= new Payment_Item_Master__c(Type__c = 'Receivable Item',Name = 'Receivable Item',Amount_Field__c='Administration_Fee__c',Amount_Percentage__c=100,Category__c='Sales',Display_Order__c=1,Main_item__c=True,Object_Name__c='Project__c');
        insert receivableItem8;
        //Insert payment plan item
        Payment_Item_Master__c paymentPlanItem2= new Payment_Item_Master__c(Type__c = 'payment plan item',Name = 'Payment Plan Item');
        insert paymentPlanItem2;
        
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
        Tax_Rules__c taxRule1 = new Tax_Rules__c(Entity__c='Units__c',Field_Name__c='Use_Permit__c',Field_Type__c='Picklist',Name='Zero Rated Tax Rule for Use Permit Residential',Operator__c='EQ',Primary_Field__c='Id',Rule_Order__c=1,Status__c='Active',Tax_Rule_Master__c=taxRuleMaster.Id,Value__c='Residential',Related_Rule__c=null);
        insert taxRule1;
        //Insert payment plan template
        Payment_Plan_template__c ppTemplate = new Payment_Plan_template__c(
            Name = 'Test Payment Plan Template',
            
            Project__c =project.Id,
            Properties__c =properties.Id,
            Status__c ='Approved'
        );
        insert ppTemplate;
        
        List<Template_Item__c> ppTemplateItems = new List<Template_Item__c>();
        Template_Item__c templateItem1 = new Template_Item__c(Item_Name__c = receivableItem.Id,Payment_Plan_Template__c = ppTemplate.Id,Days__c = null,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Due date',Milestone__c = null,Order__c = 1,Tentative_Due_Date__c = Date.newInstance(2024,9,20));
        ppTemplateItems.add(templateItem1);
        Template_Item__c templateItem2 = new Template_Item__c(Item_Name__c = receivableItem2.Id,Payment_Plan_Template__c = ppTemplate.Id,Days__c = 30,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Due Days',Milestone__c = null,Order__c = 2,Tentative_Due_Date__c = null);
        ppTemplateItems.add(templateItem2);
        Template_Item__c templateItem3 = new Template_Item__c(Item_Name__c = receivableItem3.Id,Payment_Plan_Template__c = ppTemplate.Id,Days__c = null,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Milestone',Milestone__c = milestone.Id,Order__c = 3,Tentative_Due_Date__c = null);
        ppTemplateItems.add(templateItem3);
        Template_Item__c templateItem4 = new Template_Item__c(Item_Name__c = receivableItem4.Id,Payment_Plan_Template__c = ppTemplate.Id,Days__c = 30,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Post Date Handover',Milestone__c = null,Order__c = 4,Tentative_Due_Date__c = null);
        ppTemplateItems.add(templateItem4);
        Template_Item__c templateItem5 = new Template_Item__c(Item_Name__c = receivableItem5.Id,Payment_Plan_Template__c = ppTemplate.Id,Days__c = 30,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Post Date Handover',Milestone__c = null,Order__c = 4,Tentative_Due_Date__c = null);
        ppTemplateItems.add(templateItem5);
        Template_Item__c templateItem6 = new Template_Item__c(Item_Name__c = receivableItem6.Id,Payment_Plan_Template__c = ppTemplate.Id,Days__c = 30,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Post Date Handover',Milestone__c = null,Order__c = 4,Tentative_Due_Date__c = null);
        ppTemplateItems.add(templateItem6);
        Template_Item__c templateItem7 = new Template_Item__c(Item_Name__c = receivableItem7.Id,Payment_Plan_Template__c = ppTemplate.Id,Days__c = 30,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Post Date Handover',Milestone__c = null,Order__c = 4,Tentative_Due_Date__c = null);
        ppTemplateItems.add(templateItem7);
        Template_Item__c templateItem8 = new Template_Item__c(Item_Name__c = receivableItem8.Id,Payment_Plan_Template__c = ppTemplate.Id,Days__c = 30,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Post Date Handover',Milestone__c = null,Order__c = 4,Tentative_Due_Date__c = null);
        ppTemplateItems.add(templateItem8);
        Insert ppTemplateItems;
        //Create payment plan template
        Payment_Plan_template__c Template = new Payment_Plan_template__c(
            Name = 'Test Payment Plan Template',
            Template_Type__c ='Main',
            Project__c =project.Id,
            Properties__c =properties.Id,
            Status__c ='Approved'
        );
        insert Template;
        List<Template_Item__c> ppTemplateItemss = new List<Template_Item__c>();
        Template_Item__c templateItem11 = new Template_Item__c(Item_Name__c = receivableItem.Id,Payment_Plan_Template__c = Template.Id,Days__c = null,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Due date',Milestone__c = null,Order__c = 1,Tentative_Due_Date__c = Date.newInstance(2024,9,20));
        ppTemplateItemss.add(templateItem11);
        Template_Item__c templateItem22 = new Template_Item__c(Item_Name__c = receivableItem.Id,Payment_Plan_Template__c = Template.Id,Days__c = 30,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Due Days',Milestone__c = null,Order__c = 2,Tentative_Due_Date__c = null);
        ppTemplateItemss.add(templateItem22);
        Template_Item__c templateItem33 = new Template_Item__c(Item_Name__c = receivableItem.Id,Payment_Plan_Template__c = Template.Id,Days__c = null,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Milestone',Milestone__c = milestone2.Id,Order__c = 3,Tentative_Due_Date__c = null);
        ppTemplateItemss.add(templateItem33);
        Template_Item__c templateItem44 = new Template_Item__c(Item_Name__c = receivableItem.Id,Payment_Plan_Template__c = Template.Id,Days__c = 30,Percentage__c = 25,Payment_Item_Master__c = paymentPlanItem.Id,Payment_Based_On__c = 'Post Date Handover',Milestone__c = null,Order__c = 4,Tentative_Due_Date__c = null);
        ppTemplateItemss.add(templateItem44);
        Template_Item__c templateItem55 = new Template_Item__c(Item_Name__c = receivableItem2.Id,Payment_Plan_Template__c = Template.Id,Days__c = 30,Percentage__c = 100,Payment_Item_Master__c = paymentPlanItem2.Id,Payment_Based_On__c = 'Post Date Handover',Milestone__c = null,Order__c = 5,Tentative_Due_Date__c = null);
        ppTemplateItemss.add(templateItem55);
        Insert ppTemplateItemss;
        //Create offer
        Offer__c offer = new Offer__c(Account__c=testAccount.Id,Contact__c=testContact.Id,Country__c=country.Id,Customer_Type__c='Corporate',Generate_Payment_Plan_Flag__c=False,Genrate_Offer_Payment_Plan__c = 'No',Payment_Plan_Template__c = Template.Id,Parking_Payment_Plan__c = ppTemplate.Id,Unit__c = unit.Id,Project__c = project.Id,Properties__c =properties.Id);
        insert offer;
        offer.Genrate_Offer_Payment_Plan__c = 'Yes';
        offer.Generate_Payment_Plan_Flag__c = True;
        update offer;
        /*
//Create offer
List < Offer__c> offerlist = new List < Offer__c>();
for (Integer i = 0; i < 3; i++) {
Offer__c ofr = new Offer__c(
Account__c=testAccount.Id,
Contact__c=testContact.Id,
Country__c=country.Id,
Customer_Type__c='Corporate',
Generate_Payment_Plan_Flag__c=False,
Genrate_Offer_Payment_Plan__c = 'No',
Payment_Plan_Template__c = Template.Id,
Parking_Payment_Plan__c = ppTemplate.Id,
Unit__c = unit.Id

);
offerlist.add(ofr);
}
insert offerlist;


// Update the Generate_Payment_Plan_Flag__c to true for all inserted records
for (Offer__c offer : offerlist) {
offer.Generate_Payment_Plan_Flag__c = true; // Set the flag to true
offer.Genrate_Offer_Payment_Plan__c= 'Yes'; 
}

// Perform the update operation
update offerlist;


// Call the static method directly on the class
Test.startTest();

offerGeneratePaymentPlanHelper.GeneratePaymentPlanHelper(offerlist);
Test.stopTest();   

// offerrate_Offer_Payment_Plan__c = 'Yes';
// offer.Generate_Payment_Plan_Flag__c = True;
// update offer;
*/
    }  
    
}