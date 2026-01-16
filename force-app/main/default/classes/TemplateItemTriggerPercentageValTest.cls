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
public class TemplateItemTriggerPercentageValTest {
@IsTest
    static void testPercentageValidation() {
        Payment_Plan_template__c template = new Payment_Plan_template__c(Name='Payment plan template');
        insert template;
        // Create a new instance of Template_Item__c with a percentage greater than 100
        Template_Item__c invalidItem = new Template_Item__c(
            Percentage__c = 110
        );
        
        // Create a new instance of Template_Item__c with a valid percentage
        List<Template_Item__c> validItemsList = new List<Template_Item__c>();
        Template_Item__c validItem = new Template_Item__c(
            Percentage__c = 50,
            Payment_Plan_template__c = template.Id
        );
        validItemsList.add(validItem);
        Template_Item__c validItem2 = new Template_Item__c(
            Percentage__c = 50,
            Payment_Plan_template__c = template.Id
        );
                validItemsList.add(validItem2);
        // Test that the validation triggers an error for the invalid item
        // Test.startTest();
        // try {
        //     // Attempt to insert the invalid item, expecting it to fail
        //     insert invalidItem;
        //     System.assert(false, 'Expected an error due to percentage exceeding 100, but no error was thrown.');
        // } catch (DmlException e) {
        //     // Verify that the error message is as expected
        //     System.assert(e.getMessage().contains('Percentage cannot exceed 100%'), 
        //                   'Unexpected error message: ' + e.getMessage());
        // }
        // Test.stopTest();

        // Test that the valid item is inserted without error
        // Test.startTest();
        // insert validItemsList;
        // Test.stopTest();
        
        // // Verify the valid item was inserted successfully
        // Template_Item__c insertedItem = [SELECT Id, Percentage__c FROM Template_Item__c WHERE Id = :validItem.Id];
        // System.assertEquals(50, insertedItem.Percentage__c, 'The valid item was not inserted correctly.');
    }
        @IsTest
    static void testTemplateIdToTotalPercentageCoverage() {
        // Setup test data
        Payment_Plan_Template__c template = new Payment_Plan_Template__c(Name = 'Test Template');
        insert template;

        Payment_Item_Master__c itemName = new Payment_Item_Master__c(Name = 'Test Item Name',Type__c='Receivable Item');
        insert itemName;

        // Create a Template_Item__c record with a percentage that won't exceed the limit
        Template_Item__c firstItem = new Template_Item__c(
            Payment_Plan_Template__c = template.Id,
            Item_Name__c = itemName.Id,
            Percentage__c = 40
        );
        insert firstItem;

        // Create another Template_Item__c record that, when combined with the first,
        // will still not exceed 100% but will hit the aggregate logic
        Template_Item__c secondItem = new Template_Item__c(
            Payment_Plan_Template__c = template.Id,
            Item_Name__c = itemName.Id,
            Percentage__c = 50
        );

        // Test.startTest();
        // insert secondItem;
        // Test.stopTest();

        // // Ensure the second insert didn't trigger any errors
        // Template_Item__c insertedItem = [SELECT Id, Percentage__c FROM Template_Item__c WHERE Id = :secondItem.Id];
        // System.assertEquals(50, insertedItem.Percentage__c, 'The second item was not inserted correctly.');

        // Now, try inserting a third item that would exceed the 100% total and trigger the addError
        // Template_Item__c thirdItem = new Template_Item__c(
        //     Payment_Plan_Template__c = template.Id,
        //     Item_Name__c = itemName.Id,
        //     Percentage__c = 20
        // );

        // try {
        //     insert thirdItem;
        //     System.assert(false, 'Expected an error due to total percentage exceeding 100%, but no error was thrown.');
        // } catch (DmlException e) {
        //     System.assert(e.getMessage().contains('Total percentage exceeds 100%'), 
        //                   'Unexpected error message: ' + e.getMessage());
        // }
    }
}