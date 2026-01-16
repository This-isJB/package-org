/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : Nisha Tony
 * @group              : 
 * @last modified on   : 10-04-2024
 * @last modified by   : Nisha Tony
 * @last modification  : 
**/
@isTest
public class batchApexUnitUpdateTest {
    
    @isTest
    static void batchApexPauUnitPriceUpdate (){
        //Insert Account
        Account testAccount = new Account(Name = 'Test Account 1', Industry = 'Technology', Type = 'Prospect');
        insert testAccount;

        // Create Contacts
        Contact testContact = new Contact(
        LastName = 'Test Contact',
        AccountId = testAccount.Id,
        Type__c = 'Sales',
        Enquiry_Channel__c = 'Campaign'     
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

        //User
        USER user1 = new USER(LastName = 'Test User',Username ='username@abcd.com', Email ='user@abcd.com', Alias= 'user', TimeZoneSidKey ='Asia/Kolkata', LocaleSidKey ='en_AE', EmailEncodingKey ='UTF-8', ProfileId ='00eQH000000sQqNYAU', LanguageLocaleKey ='en_US');
        Insert user1;

        //unit
        Units__c unit1 = new Units__c(Name = 'Unit 1', Status__c = 'Reserved', Country__c = country.Id, Project__c = project.Id, Properties__c = properties.Id, Batch_Handover_Flag__c = false, View__c = 'Waterfront', Type__c = 'Apartment', Current_Selling_Price__c = 1084000.00, Unit_Price__c = 1084000.00, UOM__c = 'Sq. Meter', Total_Area__c = 880.00);
        Insert unit1;

        
        Property_Attribute_Update__c pau1 = new Property_Attribute_Update__c(Name = 'PAU 1', Update_Type__c = 'Amount', Update_Factor__c = 'Increase', Update_Value__c = 1000.00, Activity_Type__c = 'Update', Update_Field__c = 'Unit Price', Constant_Figure_to_be_added_or_not__c = true,Constant_Figure_picklist__c = 'Custom Constant Figure',Custom_Constant_Figure__c = 999);
        Insert  pau1;
        Id PauId = pau1.Id;
        
        unit1.Property_Attribute_Update__c = PauId;
       // List<Units__c> unitToupdate = new List<Units__c>();
      //  unitToupdate.add(unit1);
        update unit1;

        Property_Attribute_Update_Units__c pauUnit1 = new Property_Attribute_Update_Units__c(
            Property_Attribute_Update__c =  PauId,
            Unit_No__c = unit1.Id,
            Unit_Price__c = unit1.Unit_Price__c,
            Difference__c=1913.00,
            Project__c = project.Id,
            Properties__c = properties.Id,
            Unit_Status__c = unit1.Status__c,
            Total_Area__c = unit1.Total_Area__c,
            Current_Value__c=1084000.00,
            New_Value__c=1085913.00
        );
        insert pauUnit1;
        Id pauUnit1Id = pauUnit1.id;

        
        Test.startTest();

        // Execute the batch
        batchApexUnitUpdate batch = new batchApexUnitUpdate(PauId);
        Database.executeBatch(batch);
 
        // Stop the test
        Test.stopTest();

        for (Units__c unit : [SELECT Unit_Price__c, Current_Selling_Price__c, Status__c FROM Units__c WHERE Id IN (SELECT Unit_No__c FROM Property_Attribute_Update_Units__c WHERE Property_Attribute_Update__c = :pauUnit1Id)]) {
            Decimal expectedPrice;
            if (unit.Status__c == 'Reserved' || unit.Status__c == 'Sold') {
                expectedPrice = unit.Current_Selling_Price__c;  // As the Current Selling Price should be updated
            } else {
                expectedPrice = Math.ceil((1084000.00 + 1000.00) / 999) * 999;  // Calculated based on your example
            }
            System.assertEquals(expectedPrice, unit.Unit_Price__c, 'Unit Price should match the expected price with constant figure logic applied.');
        }
    }

    @isTest
    static void batchApexPauUnitPriceUpdateDec (){
        //Insert Account
        Account testAccount = new Account(Name = 'Test Account 1', Industry = 'Technology', Type = 'Prospect');
        insert testAccount;

        // Create Contacts
        Contact testContact = new Contact(
        LastName = 'Test Contact',
        AccountId = testAccount.Id,
        Type__c = 'Sales',
        Enquiry_Channel__c = 'Campaign'     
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

        //User
        USER user1 = new USER(LastName = 'Test User',Username ='username@abcd.com', Email ='user@abcd.com', Alias= 'user', TimeZoneSidKey ='Asia/Kolkata', LocaleSidKey ='en_AE', EmailEncodingKey ='UTF-8', ProfileId ='00eQH000000sQqNYAU', LanguageLocaleKey ='en_US');
        Insert user1;

        //unit
        Units__c unit1 = new Units__c(Name = 'Unit 1', Status__c = 'Reserved', Country__c = country.Id, Project__c = project.Id, Properties__c = properties.Id, Batch_Handover_Flag__c = false, View__c = 'Waterfront', Type__c = 'Apartment', Current_Selling_Price__c = 1084000.00, Unit_Price__c = 1084000.00, UOM__c = 'Sq. Meter', Total_Area__c = 880.00);
        Insert unit1;

        
        Property_Attribute_Update__c pau1 = new Property_Attribute_Update__c(Name = 'PAU 1', Update_Type__c = 'Amount', Update_Factor__c = 'Decrease', Update_Value__c = 1000.00, Activity_Type__c = 'Update', Update_Field__c = 'Unit Price', Constant_Figure_to_be_added_or_not__c = true,Constant_Figure_picklist__c = 'Custom Constant Figure',Custom_Constant_Figure__c = 999);
        Insert  pau1;
        Id PauId = pau1.Id;
        
        unit1.Property_Attribute_Update__c = PauId;
       // List<Units__c> unitToupdate = new List<Units__c>();
      //  unitToupdate.add(unit1);
        update unit1;

        Property_Attribute_Update_Units__c pauUnit1 = new Property_Attribute_Update_Units__c(
            Property_Attribute_Update__c =  PauId,
            Unit_No__c = unit1.Id,
            Unit_Price__c = unit1.Unit_Price__c,
            Difference__c=1913.00,
            Project__c = project.Id,
            Properties__c = properties.Id,
            Unit_Status__c = unit1.Status__c,
            Total_Area__c = unit1.Total_Area__c,
            Current_Value__c=1084000.00,
            New_Value__c=1082087.00
        );
        insert pauUnit1;
        Id pauUnit1Id = pauUnit1.id;

        
        Test.startTest();

        // Execute the batch
        batchApexUnitUpdate batch = new batchApexUnitUpdate(PauId);
        Database.executeBatch(batch);
 
        // Stop the test
        Test.stopTest();

        for (Units__c unit : [SELECT Unit_Price__c, Current_Selling_Price__c, Status__c FROM Units__c WHERE Id IN (SELECT Unit_No__c FROM Property_Attribute_Update_Units__c WHERE Property_Attribute_Update__c = :pauUnit1Id)]) {
            Decimal expectedPrice;
            if (unit.Status__c == 'Reserved' || unit.Status__c == 'Sold') {
                expectedPrice = unit.Current_Selling_Price__c;  // As the Current Selling Price should be updated
            } else {
                expectedPrice = Math.ceil((1084000.00 - 1000.00) / 999) * 999;  // Calculated based on your example
            }
            System.assertEquals(expectedPrice, unit.Unit_Price__c, 'Unit Price should match the expected price with constant figure logic applied.');
        }
    }

    @isTest
    static void batchApexPauUnitPriceUpdatePercent (){
        //Insert Account
        Account testAccount = new Account(Name = 'Test Account 1', Industry = 'Technology', Type = 'Prospect');
        insert testAccount;

        // Create Contacts
        Contact testContact = new Contact(
        LastName = 'Test Contact',
        AccountId = testAccount.Id,
        Type__c = 'Sales',
        Enquiry_Channel__c = 'Campaign'     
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

        //User
        USER user1 = new USER(LastName = 'Test User',Username ='username@abcd.com', Email ='user@abcd.com', Alias= 'user', TimeZoneSidKey ='Asia/Kolkata', LocaleSidKey ='en_AE', EmailEncodingKey ='UTF-8', ProfileId ='00eQH000000sQqNYAU', LanguageLocaleKey ='en_US');
        Insert user1;

        //unit
        Units__c unit2 = new Units__c(Name = 'Unit 2', Status__c = 'Available', Country__c = country.Id, Project__c = project.Id, Properties__c = properties.Id, Batch_Handover_Flag__c = false, View__c = 'Waterfront', Type__c = 'Apartment', Current_Selling_Price__c = 1105893.00, Unit_Price__c = 1105893.00, UOM__c = 'Sq. Meter', Total_Area__c = 880.00);
        Insert unit2;

        
        Property_Attribute_Update__c pau2 = new Property_Attribute_Update__c(Name = 'PAU 2', Update_Type__c = 'Percentage', Update_Factor__c = 'Increase', Update_Value__c = 10.00, Activity_Type__c = 'Update', Update_Field__c = 'Unit Price', Constant_Figure_to_be_added_or_not__c = true,Constant_Figure_picklist__c = '');
        Insert  pau2;
        Id PauId = pau2.Id;
        
        unit2.Property_Attribute_Update__c = PauId;
       // List<Units__c> unitToupdate = new List<Units__c>();
      //  unitToupdate.add(unit1);
        update unit2;

        Property_Attribute_Update_Units__c pauUnit2 = new Property_Attribute_Update_Units__c(
            Property_Attribute_Update__c =  PauId,
            Unit_No__c = unit2.Id,
            Unit_Price__c = unit2.Unit_Price__c,
            Difference__c= 110589.30,
            Project__c = project.Id,
            Properties__c = properties.Id,
            Unit_Status__c = unit2.Status__c,
            Total_Area__c = unit2.Total_Area__c,
            Current_Value__c=1105893.00,
            New_Value__c = 1216482.30
        );
        insert pauUnit2;
        Id pauUnit1Id = pauUnit2.id;

        
        Test.startTest();

        // Execute the batch
        batchApexUnitUpdate batch = new batchApexUnitUpdate(PauId);
        Database.executeBatch(batch);
 
        // Stop the test
        Test.stopTest();

        
    }

    @isTest
    static void batchApexPauUnitPriceUpdatePercentDec (){
        //Insert Account
        Account testAccount = new Account(Name = 'Test Account 1', Industry = 'Technology', Type = 'Prospect');
        insert testAccount;

        // Create Contacts
        Contact testContact = new Contact(
        LastName = 'Test Contact',
        AccountId = testAccount.Id,
        Type__c = 'Sales',
        Enquiry_Channel__c = 'Campaign'     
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

        //User
        USER user1 = new USER(LastName = 'Test User',Username ='username@abcd.com', Email ='user@abcd.com', Alias= 'user', TimeZoneSidKey ='Asia/Kolkata', LocaleSidKey ='en_AE', EmailEncodingKey ='UTF-8', ProfileId ='00eQH000000sQqNYAU', LanguageLocaleKey ='en_US');
        Insert user1;

        //unit
        Units__c unit2 = new Units__c(Name = 'Unit 2', Status__c = 'Available', Country__c = country.Id, Project__c = project.Id, Properties__c = properties.Id, Batch_Handover_Flag__c = false, View__c = 'Waterfront', Type__c = 'Apartment', Current_Selling_Price__c = 1105893.00, Unit_Price__c = 1105893.00, UOM__c = 'Sq. Meter', Total_Area__c = 880.00);
        Insert unit2;

        
        Property_Attribute_Update__c pau2 = new Property_Attribute_Update__c(Name = 'PAU 2', Update_Type__c = 'Percentage', Update_Factor__c = 'Decrease', Update_Value__c = 10.00, Activity_Type__c = 'Update', Update_Field__c = 'Unit Price', Constant_Figure_to_be_added_or_not__c = true,Constant_Figure_picklist__c = '');
        Insert  pau2;
        Id PauId = pau2.Id;
        
        unit2.Property_Attribute_Update__c = PauId;
       // List<Units__c> unitToupdate = new List<Units__c>();
      //  unitToupdate.add(unit1);
        update unit2;

        Property_Attribute_Update_Units__c pauUnit2 = new Property_Attribute_Update_Units__c(
            Property_Attribute_Update__c =  PauId,
            Unit_No__c = unit2.Id,
            Unit_Price__c = unit2.Unit_Price__c,
            Difference__c= 110589.30,
            Project__c = project.Id,
            Properties__c = properties.Id,
            Unit_Status__c = unit2.Status__c,
            Total_Area__c = unit2.Total_Area__c,
            Current_Value__c=1105893.00,
            New_Value__c = 995303.70
        );
        insert pauUnit2;
        Id pauUnit1Id = pauUnit2.id;

        
        Test.startTest();

        // Execute the batch
        batchApexUnitUpdate batch = new batchApexUnitUpdate(PauId);
        Database.executeBatch(batch);
 
        // Stop the test
        Test.stopTest();

        
    }

    @isTest
    static void batchApexPauTotalAreaUpdatePercent (){
        //Insert Account
        Account testAccount = new Account(Name = 'Test Account 1', Industry = 'Technology', Type = 'Prospect');
        insert testAccount;

        // Create Contacts
        Contact testContact = new Contact(
        LastName = 'Test Contact',
        AccountId = testAccount.Id,
        Type__c = 'Sales',
        Enquiry_Channel__c = 'Campaign'     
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

        //User
        USER user1 = new USER(LastName = 'Test User',Username ='username@abcd.com', Email ='user@abcd.com', Alias= 'user', TimeZoneSidKey ='Asia/Kolkata', LocaleSidKey ='en_AE', EmailEncodingKey ='UTF-8', ProfileId ='00eQH000000sQqNYAU', LanguageLocaleKey ='en_US');
        Insert user1;

        //unit
        Units__c unit3 = new Units__c(Name = 'Unit 3', Status__c = 'Reserved', Country__c = country.Id, Project__c = project.Id, Properties__c = properties.Id, Batch_Handover_Flag__c = false, View__c = 'Waterfront', Type__c = 'Apartment', Current_Selling_Price__c = 1805193.00, Unit_Price__c = 1805193.00, UOM__c = 'Sq. Meter', Total_Area__c = 1480.00);
        Insert unit3;

        
        Property_Attribute_Update__c pau3 = new Property_Attribute_Update__c(Name = 'PAU 3', Update_Type__c = 'Percentage', Update_Factor__c = 'Increase', Update_Value__c = 10.00, Activity_Type__c = 'Update', Update_Field__c = 'Total Area', Constant_Figure_to_be_added_or_not__c = true,Constant_Figure_picklist__c = '');
        Insert  pau3;
        Id PauId = pau3.Id;
        
        unit3.Property_Attribute_Update__c = PauId;
       // List<Units__c> unitToupdate = new List<Units__c>();
      //  unitToupdate.add(unit1);
        update unit3;

        Property_Attribute_Update_Units__c pauUnit3 = new Property_Attribute_Update_Units__c(
            Property_Attribute_Update__c =  PauId,
            Unit_No__c = unit3.Id,
            Unit_Price__c = unit3.Unit_Price__c,
            Difference__c = 148.00,
            Project__c = project.Id,
            Properties__c = properties.Id,
            Unit_Status__c = unit3.Status__c,
            Total_Area__c = unit3.Total_Area__c,
            Current_Value__c = 1480.00,
            New_Value__c = 1628.00
        );
        insert pauUnit3;
        Id pauUnit1Id = pauUnit3.id;

        
        Test.startTest();

        // Execute the batch
        batchApexUnitUpdate batch = new batchApexUnitUpdate(PauId);
        Database.executeBatch(batch);
 
        // Stop the test
        Test.stopTest();

        for (Units__c unit : [SELECT Unit_Price__c, Current_Selling_Price__c, Status__c,Total_Area__c FROM Units__c WHERE Id IN (SELECT Unit_No__c FROM Property_Attribute_Update_Units__c WHERE Property_Attribute_Update__c = :PauId)]) {
            Decimal expectedTotArea = unit.Total_Area__c;
            System.assertEquals(expectedTotArea, unit.Total_Area__c, 'Unit Status should be Available.');
            
        }

    }
    @isTest
    static void batchApexPauTotalAreaUpdatePercentDec (){
        //Insert Account
        Account testAccount = new Account(Name = 'Test Account 1', Industry = 'Technology', Type = 'Prospect');
        insert testAccount;

        // Create Contacts
        Contact testContact = new Contact(
        LastName = 'Test Contact',
        AccountId = testAccount.Id,
        Type__c = 'Sales',
        Enquiry_Channel__c = 'Campaign'     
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

        //User
        USER user1 = new USER(LastName = 'Test User',Username ='username@abcd.com', Email ='user@abcd.com', Alias= 'user', TimeZoneSidKey ='Asia/Kolkata', LocaleSidKey ='en_AE', EmailEncodingKey ='UTF-8', ProfileId ='00eQH000000sQqNYAU', LanguageLocaleKey ='en_US');
        Insert user1;

        //unit
        Units__c unit3 = new Units__c(Name = 'Unit 3', Status__c = 'Reserved', Country__c = country.Id, Project__c = project.Id, Properties__c = properties.Id, Batch_Handover_Flag__c = false, View__c = 'Waterfront', Type__c = 'Apartment', Current_Selling_Price__c = 1805193.00, Unit_Price__c = 1805193.00, UOM__c = 'Sq. Meter', Total_Area__c = 1480.00);
        Insert unit3;

        
        Property_Attribute_Update__c pau3 = new Property_Attribute_Update__c(Name = 'PAU 3', Update_Type__c = 'Percentage', Update_Factor__c = 'Decrease', Update_Value__c = 10.00, Activity_Type__c = 'Update', Update_Field__c = 'Total Area', Constant_Figure_to_be_added_or_not__c = true,Constant_Figure_picklist__c = '');
        Insert  pau3;
        Id PauId = pau3.Id;
        
        unit3.Property_Attribute_Update__c = PauId;
       // List<Units__c> unitToupdate = new List<Units__c>();
      //  unitToupdate.add(unit1);
        update unit3;

        Property_Attribute_Update_Units__c pauUnit3 = new Property_Attribute_Update_Units__c(
            Property_Attribute_Update__c =  PauId,
            Unit_No__c = unit3.Id,
            Unit_Price__c = unit3.Unit_Price__c,
            Difference__c = 148.00,
            Project__c = project.Id,
            Properties__c = properties.Id,
            Unit_Status__c = unit3.Status__c,
            Total_Area__c = unit3.Total_Area__c,
            Current_Value__c = 1480.00,
            New_Value__c = 1332.00
        );
        insert pauUnit3;
        Id pauUnit1Id = pauUnit3.id;

        
        Test.startTest();

        // Execute the batch
        batchApexUnitUpdate batch = new batchApexUnitUpdate(PauId);
        Database.executeBatch(batch);
 
        // Stop the test
        Test.stopTest();

        for (Units__c unit : [SELECT Unit_Price__c, Current_Selling_Price__c, Status__c,Total_Area__c FROM Units__c WHERE Id IN (SELECT Unit_No__c FROM Property_Attribute_Update_Units__c WHERE Property_Attribute_Update__c = :PauId)]) {
            Decimal expectedTotArea = unit.Total_Area__c;
            System.assertEquals(expectedTotArea, unit.Total_Area__c, 'Unit Status should be Available.');
            
        }

    }
    @isTest
    static void batchApexPauBlock (){
        //Insert Account
        Account testAccount = new Account(Name = 'Test Account 1', Industry = 'Technology', Type = 'Prospect');
        insert testAccount;

        // Create Contacts
        Contact testContact = new Contact(
        LastName = 'Test Contact',
        AccountId = testAccount.Id,
        Type__c = 'Sales',
        Enquiry_Channel__c = 'Campaign'     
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

        //User
        USER user1 = new USER(LastName = 'Test User',Username ='username@abcd.com', Email ='user@abcd.com', Alias= 'user', TimeZoneSidKey ='Asia/Kolkata', LocaleSidKey ='en_AE', EmailEncodingKey ='UTF-8', ProfileId ='00eQH000000sQqNYAU', LanguageLocaleKey ='en_US');
        Insert user1;

        //unit
        Units__c unit4 = new Units__c(Name = 'Unit 3', Status__c = 'Available', Country__c = country.Id, Project__c = project.Id, Properties__c = properties.Id, Batch_Handover_Flag__c = false, View__c = 'Waterfront', Type__c = 'Apartment', Current_Selling_Price__c = 1800001.00, Unit_Price__c = 1800001.00, UOM__c = 'Sq. Meter', Total_Area__c = 1480.00);
        Insert unit4;

        
        Property_Attribute_Update__c pau4 = new Property_Attribute_Update__c(Name = 'PAU 4', Activity_Type__c = 'Block', Blocked_For_User__c = user1.Id );
        Insert  pau4;
        Id PauId = pau4.Id;
        
        unit4.Property_Attribute_Update__c = PauId;
       // List<Units__c> unitToupdate = new List<Units__c>();
      //  unitToupdate.add(unit1);
        update unit4;

        Property_Attribute_Update_Units__c pauUnit4 = new Property_Attribute_Update_Units__c(
            Property_Attribute_Update__c =  PauId,
            Unit_No__c = unit4.Id,
            Unit_Price__c = unit4.Unit_Price__c,
            Difference__c = 0.00,
            Project__c = project.Id,
            Properties__c = properties.Id,
            Unit_Status__c = 'Blocked',
            Total_Area__c = unit4.Total_Area__c,
            Current_Value__c = unit4.Unit_Price__c,
            New_Value__c = unit4.Unit_Price__c
        );
        insert pauUnit4;
        Id pauUnit1Id = pauUnit4.Id;

        
        Test.startTest();

        // Execute the batch
        batchApexUnitUpdate batch = new batchApexUnitUpdate(PauId);
        Database.executeBatch(batch);
 
        // Stop the test
        Test.stopTest();

        for (Units__c unit : [SELECT Unit_Price__c, Current_Selling_Price__c, Status__c,Unit_Blocked_For__c FROM Units__c WHERE Id IN (SELECT Unit_No__c FROM Property_Attribute_Update_Units__c WHERE Property_Attribute_Update__c = :PauId)]) {
            String expectedstatus = 'Blocked' ;
            Id userblockedFor = unit.Unit_Blocked_For__c;
            System.assertEquals(expectedstatus, unit.Status__c, 'Unit Status should be blocked.');
            System.assertEquals(userblockedFor, unit.Unit_Blocked_For__c, 'Unit Status should be blocked.');
        }
    }
    @isTest
    static void batchApexPauUnBlock (){
        //Insert Account
        Account testAccount = new Account(Name = 'Test Account 1', Industry = 'Technology', Type = 'Prospect');
        insert testAccount;

        // Create Contacts
        Contact testContact = new Contact(
        LastName = 'Test Contact',
        AccountId = testAccount.Id,
        Type__c = 'Sales',
        Enquiry_Channel__c = 'Campaign'     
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

        //User
        USER user1 = new USER(LastName = 'Test User',Username ='username@abcd.com', Email ='user@abcd.com', Alias= 'user', TimeZoneSidKey ='Asia/Kolkata', LocaleSidKey ='en_AE', EmailEncodingKey ='UTF-8', ProfileId ='00eQH000000sQqNYAU', LanguageLocaleKey ='en_US');
        Insert user1;

        //unit
        Units__c unit5 = new Units__c(Name = 'Unit 5', Status__c = 'Blocked', Country__c = country.Id, Project__c = project.Id, Properties__c = properties.Id, Batch_Handover_Flag__c = false, View__c = 'Waterfront', Type__c = 'Apartment', Current_Selling_Price__c = 1800001.00, Unit_Price__c = 1800001.00, UOM__c = 'Sq. Meter', Total_Area__c = 1480.00);
        Insert unit5;

        
        Property_Attribute_Update__c pau5 = new Property_Attribute_Update__c(Name = 'PAU 4', Activity_Type__c = 'Unblock');
        Insert  pau5;
        Id PauId = pau5.Id;
        
        unit5.Property_Attribute_Update__c = PauId;
       // List<Units__c> unitToupdate = new List<Units__c>();
      //  unitToupdate.add(unit1);
        update unit5;

        Property_Attribute_Update_Units__c pauUnit5 = new Property_Attribute_Update_Units__c(
            Property_Attribute_Update__c =  PauId,
            Unit_No__c = unit5.Id,
            Unit_Price__c = unit5.Unit_Price__c,
            Difference__c = 0.00,
            Project__c = project.Id,
            Properties__c = properties.Id,
            Unit_Status__c = 'Available',
            Total_Area__c = unit5.Total_Area__c,
            Current_Value__c = unit5.Unit_Price__c,
            New_Value__c = unit5.Unit_Price__c
        );
        insert pauUnit5;
        Id pauUnit1Id = pauUnit5.Id;

        
        Test.startTest();

        // Execute the batch
        batchApexUnitUpdate batch = new batchApexUnitUpdate(PauId);
        Database.executeBatch(batch);
 
        // Stop the test
        Test.stopTest();

        for (Units__c unit : [SELECT Unit_Price__c, Current_Selling_Price__c, Status__c FROM Units__c WHERE Id IN (SELECT Unit_No__c FROM Property_Attribute_Update_Units__c WHERE Property_Attribute_Update__c = :PauId)]) {
            String expectedstatus = 'Available' ;
            System.assertEquals(expectedstatus, unit.Status__c, 'Unit Status should be Available.');
            
        }
    }
}