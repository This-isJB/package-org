/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : Nisha Tony
 * @group             : 
 * @last modified on  : 09-06-2024
 * @last modified by  : Nisha Tony
**/
@isTest
public with sharing class FilterValuesTest {
    @isTest
    static void testFilterValuesSettersAndGetters() {
        // Step 1: Instantiate the FilterValues class
        FilterValues filterValues = new FilterValues();
        
        // Step 2: Set the properties
        filterValues.unitType = 'Apartment';
        filterValues.bedrooms = 2;
        filterValues.minPrice = 100000.00;
        filterValues.maxPrice = 500000.00;
        filterValues.property = 'a0123456789XYZ';
        filterValues.view = 'Ocean View';
        filterValues.maxArea = 1500.00;
        filterValues.minArea = 800.00;
        filterValues.floorNumber = 5;
        filterValues.furnishStatus = 'Furnished';
        filterValues.unitStatus = 'Available';
        filterValues.unitName = 'Unit 101';

        // Step 3: Verify that the properties are set correctly
        System.assertEquals('Apartment', filterValues.unitType, 'unitType should be "Apartment".');
        System.assertEquals(2, filterValues.bedrooms, 'bedrooms should be 2.');
        System.assertEquals(100000.00, filterValues.minPrice, 'minPrice should be 100000.00.');
        System.assertEquals(500000.00, filterValues.maxPrice, 'maxPrice should be 500000.00.');
        System.assertEquals('a0123456789XYZ', filterValues.property, 'property should be "a0123456789XYZ".');
        System.assertEquals('Ocean View', filterValues.view, 'view should be "Ocean View".');
        System.assertEquals(1500.00, filterValues.maxArea, 'maxArea should be 1500.00.');
        System.assertEquals(800.00, filterValues.minArea, 'minArea should be 800.00.');
        System.assertEquals(5, filterValues.floorNumber, 'floorNumber should be 5.');
        System.assertEquals('Furnished', filterValues.furnishStatus, 'furnishStatus should be "Furnished".');
        System.assertEquals('Available', filterValues.unitStatus, 'unitStatus should be "Available".');
        System.assertEquals('Unit 101', filterValues.unitName, 'unitName should be "Unit 101".');
    }
}