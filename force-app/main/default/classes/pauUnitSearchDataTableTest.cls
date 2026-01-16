/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-07-2024
 * @last modified by  : SREERAM.R
**/
@isTest
public class pauUnitSearchDataTableTest {
    
    @testSetup
    static void setupTestData() {
        //         // Create a Property record for test purposes
        // Properties__c testProperty1 = new Properties__c(
        //     Name = 'Test Property'
        // );
        // insert testProperty1;

        // // Create a Unit of type 'Parking' with 'Available' status
        // Units__c parkingUnit1 = new Units__c(
        //     Name = 'Parking Unit 1',
        //     Unit_Price__c = 100000,
        //     Parking_Type__c = 'Indoor',
        //     Type__c = 'Parking',
        //     Status__c = 'Available',
        //     Properties__c = testProperty1.Id
        // );
        // insert parkingUnit1;

        // // Create another Unit of type 'Parking' with 'Available' status
        // Units__c parkingUnit2 = new Units__c(
        //     Name = 'Parking Unit 2',
        //     Unit_Price__c = 120000,
        //     Parking_Type__c = 'Outdoor',
        //     Type__c = 'Parking',
        //     Status__c = 'Available',
        //     Properties__c = testProperty1.Id
        // );
        // insert parkingUnit2;

        // // Create a non-parking unit for testing purposes
        // Units__c regularUnit = new Units__c(
        //     Name = 'Regular Unit 1',
        //     Unit_Price__c = 300000,
        //     Type__c = 'Residential',
        //     Status__c = 'Available',
        //     Properties__c = testProperty1.Id
        // );
        // insert regularUnit1;
        //         // Create a Property record for test purposes
        // Properties__c testProperty2 = new Properties__c(
        //     Name = 'Test Property'
        // );
        // insert testProperty2;

        // // Create a Unit of type 'Parking' with 'Available' status
        // Units__c parkingUnit3 = new Units__c(
        //     Name = 'Parking Unit 1',
        //     Unit_Price__c = 100000,
        //     Parking_Type__c = 'Indoor',
        //     Type__c = 'Parking',
        //     Status__c = 'Available',
        //     Properties__c = testProperty2.Id
        // );
        // insert parkingUnit3;

        // // Create another Unit of type 'Parking' with 'Available' status
        // Units__c parkingUnit4 = new Units__c(
        //     Name = 'Parking Unit 2',
        //     Unit_Price__c = 120000,
        //     Parking_Type__c = 'Outdoor',
        //     Type__c = 'Parking',
        //     Status__c = 'Available',
        //     Properties__c = testProperty2.Id
        // );
        // insert parkingUnit4;

        // // Create a non-parking unit for testing purposes
        // Units__c regularUnit2 = new Units__c(
        //     Name = 'Regular Unit 1',
        //     Unit_Price__c = 300000,
        //     Type__c = 'Residential',
        //     Status__c = 'Available',
        //     Properties__c = testProperty2.Id
        // );
        // insert regularUnit2;
        // Create test properties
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

        Properties__c property1 = new Properties__c(Name = 'Property A',      Project__c = project.Id,
      Stage__c = 'Completed',
      UOM__c = 'Sq. Meter',
      Total_Area__c = 100);
        Properties__c property2 = new Properties__c(Name = 'Property B',      Project__c = project.Id,
      Stage__c = 'Completed',
      UOM__c = 'Sq. Meter',
      Total_Area__c = 100);
        insert new List<Properties__c>{property1, property2};
        
        // Create test units
        Units__c unit1 = new Units__c(
            Name = 'Unit A', 
            Type__c = 'Apartment', 
            Bedrooms__c = 2, 
            Unit_Price__c = 100000, 
            Properties__c = property1.Id,
            View__c = '	Garden View', 
            Status__c = 'Available', 
            Total_Area__c = 1500, 
            Floor__c = 5, 
            Furnishing_Status__c = 'Furnished',
            Project__c = project.Id
        );
        
        Units__c unit2 = new Units__c(
            Name = 'Unit B', 
            Type__c = 'Apartment', 
            Bedrooms__c = 3, 
            Unit_Price__c = 200000, 
            Properties__c = property2.Id,
            View__c = 'Palm View', 
            Status__c = 'Blocked', 
            Total_Area__c = 2000, 
            Floor__c = 10, 
            Furnishing_Status__c = 'Unfurnished',
            Project__c = project.Id
        );
        
        insert new List<Units__c>{unit1, unit2};
    }
    
    @isTest
    static void testGetPAUunits() {
        Test.startTest();
        
        List<Units__c> units = pauUnitSearchDataTable.getPAUunits(
            'Apartment', 
            2, 
            90000, 
            150000, 
            'Property A', 
            'Garden View', 
            1600, 
            1000, 
            5, 
            'Furnished', 
            'Available', 
            'Unit A'
        );
        
        System.assertEquals(1, units.size(), 'One unit should match the search criteria');
        System.assertEquals('Unit A', units[0].Name, 'The unit should be Unit A');
        
        Test.stopTest();
    }
    
    @isTest
    static void testGetAvailableunits() {
        Test.startTest();
        
        List<Units__c> availableUnits = pauUnitSearchDataTable.getAvailableunits(
            'Apartment', 
            2, 
            null, 
            null, 
            null, 
            null, 
            null, 
            null, 
            null, 
            null, 
            null, 
            null
        );
        
        System.assertEquals(1, availableUnits.size(), 'Only one unit should have status "Available"');
        System.assertEquals('Unit A', availableUnits[0].Name, 'The available unit should be Unit A');
        
        Test.stopTest();
    }
    
    @isTest
    static void testGetunitsforUnblock() {
        Test.startTest();
        
        List<Units__c> blockedUnits = pauUnitSearchDataTable.getunitsforUnblock(
            'Apartment', 
            3, 
            null, 
            null, 
            null, 
            null, 
            null, 
            null, 
            null, 
            null, 
            'Blocked', 
            'Unit B'
        );
        
        System.assertEquals(1, blockedUnits.size(), 'One unit should match the search criteria for blocked units');
        System.assertEquals('Unit B', blockedUnits[0].Name, 'The blocked unit should be Unit B');
        
        Test.stopTest();
    }
    
    @isTest
    static void testGetunitsforBlock() {
        Test.startTest();
        
        List<Units__c> availableOrBlockedUnits = pauUnitSearchDataTable.getunitsforBlock(
            'Apartment', 
            null, 
            null, 
            null, 
            null, 
            null, 
            null, 
            null, 
            null, 
            null, 
            null, 
            null
        );
        
        System.assertEquals(2, availableOrBlockedUnits.size(), 'Both available and blocked units should be returned');
        
        Test.stopTest();
    }
}