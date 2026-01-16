@isTest
public class AccountTriggerTest {
     @isTest
    static void testBeforeInsertTrigger() {
        List<Account> testAccounts = new List<Account>();
        for(Integer i=0; i<5; i++) {
            testAccounts.add(new Account(Name = 'Test Account ' + i));
        }

        Test.startTest();
        insert testAccounts;
        Test.stopTest();

        for(Account acc : testAccounts) {
            System.assertNotEquals(null, acc.Id, 'Account Id should not be null after insert');
        }
    }

    @isTest
    static void testBeforeUpdateTrigger() {
        List<Account> testAccounts = new List<Account>();
        for(Integer i=0; i<5; i++) {
            testAccounts.add(new Account(Name = 'Test Account ' + i));
        }
        insert testAccounts;

        for(Account acc : testAccounts) {
            acc.Name = 'Updated Name';
        }

        Test.startTest();
        update testAccounts;
        Test.stopTest();

        for(Account acc : testAccounts) {
            System.assertEquals('Updated Name', acc.Name, 'Account name should be updated');
        }
    }

    @isTest
    static void testBeforeDeleteTrigger() {
        List<Account> testAccounts = new List<Account>();
        for(Integer i=0; i<5; i++) {
            testAccounts.add(new Account(Name = 'Test Account ' + i));
        }
        insert testAccounts;

        Test.startTest();
        delete testAccounts;
        Test.stopTest();

        List<Account> deletedAccounts = [SELECT Id FROM Account WHERE Id IN :testAccounts];
        System.assertEquals(0, deletedAccounts.size(), 'All accounts should be deleted');
    }

    @isTest
    static void testAfterInsertTrigger() {
        List<Account> testAccounts = new List<Account>();
        for(Integer i=0; i<5; i++) {
            testAccounts.add(new Account(Name = 'Test Account ' + i));
        }

        Test.startTest();
        insert testAccounts;
        Test.stopTest();

        // Add assertions here if applicable
    }

    @isTest
    static void testAfterUpdateTrigger() {
        List<Account> testAccounts = new List<Account>();
        for(Integer i=0; i<5; i++) {
            testAccounts.add(new Account(Name = 'Test Account ' + i));
        }
        insert testAccounts;

        for(Account acc : testAccounts) {
            acc.Name = 'Updated Name';
        }

        Test.startTest();
        update testAccounts;
        Test.stopTest();

        // Add assertions here if applicable
    }

    @isTest
    static void testAfterDeleteTrigger() {
        List<Account> testAccounts = new List<Account>();
        for(Integer i=0; i<5; i++) {
            testAccounts.add(new Account(Name = 'Test Account ' + i));
        }
        insert testAccounts;

        Test.startTest();
        delete testAccounts;
        Test.stopTest();

        // Add assertions here if applicable
    }

    @isTest
    static void testAfterUndeleteTrigger() {
        List<Account> testAccounts = new List<Account>();
        for(Integer i=0; i<5; i++) {
            testAccounts.add(new Account(Name = 'Test Account ' + i));
        }
        insert testAccounts;

        delete testAccounts;

        Test.startTest();
        undelete testAccounts;
        Test.stopTest();

        // Add assertions here if applicable
    }
}