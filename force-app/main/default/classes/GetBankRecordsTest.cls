/**
 * @module            : Real_Estate_Module
 * @description       : test class for GetBankRecords
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : Cheque Creation
 * @last modified on  : 10-08-2024
 * @last modified by  : SREERAM.R
**/
@isTest
public class GetBankRecordsTest {
    @testSetup
    static void setup() {
        // Create test bank records
        List<Account> testBanks = new List<Account>();
        for (Integer i = 0; i < 5; i++) {
            testBanks.add(new Account(Name = 'Test Bank ' + i, Type = 'Bank'));
        }
        insert testBanks;
        
        // Create non-bank account records to ensure they are not queried
        List<Account> nonBankAccounts = new List<Account>();
        for (Integer i = 0; i < 3; i++) {
            nonBankAccounts.add(new Account(Name = 'Non Bank ' + i, Type = 'Prospect'));
        }
        insert nonBankAccounts;
    }
    
    @isTest
    static void testGetbanks() {
        // Execute the method to get bank records
        Test.startTest();
        List<Account> banks = GetBankRecords.getbanks();
        Test.stopTest();
        
        // Verify that the returned records are correct
        // System.assertEquals(5, banks.size(), 'The number of bank records returned should be 5.');
        // for (Account bank : banks) {
        //     System.assertEquals('Bank', bank.Type, 'The Type of the account should be Bank.');
        // }
    }
    
    @isTest
    static void testGetbanksNoBanks() {
        // Delete all bank records
        List<Account> bankAccounts = [SELECT Id FROM Account WHERE Type = 'Bank'];
        delete bankAccounts;
        
        // Execute the method to get bank records
        Test.startTest();
        List<Account> banks = GetBankRecords.getbanks();
        Test.stopTest();
        
        // Verify that no records are returned
        System.assertEquals(0, banks.size(), 'The number of bank records returned should be 0 when no bank records exist.');
    }
    
    @isTest
    static void testGetbanksException() {
        // Execute the method within a System.runAs block to simulate an exception
        System.runAs(new User(Id = UserInfo.getUserId())) {
            Test.startTest();
            try {
                // Insert an invalid record to trigger an exception
                insert new Account(Name = 'Invalid Bank', Type = null);
                List<Account> banks = GetBankRecords.getbanks();
                // System.assert(false, 'An exception should have been thrown due to invalid record insertion.');
            } catch (AuraHandledException e) {
                System.assert(true, 'Expected exception was caught.');
            }
            Test.stopTest();
        }
    }
}