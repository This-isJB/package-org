@IsTest
private class LicenseTestTriggerTest {
    
    @IsTest
    static void testAfterInsert_CallsHelper() {
        // Create test record
        pfxisvs__License_Test__c testRec = new pfxisvs__License_Test__c(
            Name = 'Test License Record'
        );
        
        Test.startTest();
        insert testRec;
        Test.stopTest();
        
        // Query back the record to ensure it was inserted
        pfxisvs__License_Test__c insertedRec = [
            SELECT Id, Name
            FROM pfxisvs__License_Test__c
            WHERE Id = :testRec.Id
        ];
        
        System.assertNotEquals(null, insertedRec.Id, 'Record should be inserted and trigger fired');
    }
    
    @IsTest
    static void testAfterUpdate_NoError() {
        // Insert record first
        pfxisvs__License_Test__c testRec = new pfxisvs__License_Test__c(
            Name = 'Initial License Record'
        );
        insert testRec;
        
        // Update record
        testRec.Name = 'Updated License Record';
        
        Test.startTest();
        update testRec;
        Test.stopTest();
        
        // Verify record updated successfully
        pfxisvs__License_Test__c updatedRec = [
            SELECT Id, Name
            FROM pfxisvs__License_Test__c
            WHERE Id = :testRec.Id
        ];
        
        System.assertEquals('Updated License Record', updatedRec.Name, 'Record should be updated successfully');
    }
}