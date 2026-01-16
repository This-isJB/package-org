@isTest
public class queryTaxRuleTest {
    
    @testSetup
    static void setupTestData() {
        // Create test Tax_Rule_Master__c records
        Tax_Rule_Master__c taxRuleMaster1 = new Tax_Rule_Master__c(Name = 'Master Rule 1',Order__c = 1);
        Tax_Rule_Master__c taxRuleMaster2 = new Tax_Rule_Master__c(Name = 'Master Rule 2',Order__c = 2);
        insert new List<Tax_Rule_Master__c>{ taxRuleMaster1, taxRuleMaster2 };
        
        // Create test Tax_Rules__c records related to the Tax_Rule_Master__c records
        Tax_Rules__c taxRule1 = new Tax_Rules__c(
            Name = 'Rule 1',
            Tax_Rule_Master__c = taxRuleMaster1.Id,
            Rule_Order__c = 1
        );
        Tax_Rules__c taxRule2 = new Tax_Rules__c(
            Name = 'Rule 2',
            Tax_Rule_Master__c = taxRuleMaster1.Id,
            Rule_Order__c = 2
        );
        Tax_Rules__c taxRule3 = new Tax_Rules__c(
            Name = 'Rule 3',
            Tax_Rule_Master__c = taxRuleMaster2.Id,
            Rule_Order__c = 1
        );
        insert new List<Tax_Rules__c>{ taxRule1, taxRule2, taxRule3 };
    }

    @isTest
    static void testQueryTaxRules() {
        // Query the Tax_Rule_Master__c records created in @testSetup
        List<Tax_Rule_Master__c> taxRuleMasters = [
            SELECT Id, Name FROM Tax_Rule_Master__c
        ];
        
        // Call the method to test
        Map<Tax_Rule_Master__c, List<Tax_Rules__c>> taxRulesMap = queryTaxRule.queryTaxRules(taxRuleMasters);
        
        // Assert that the map is not null and contains the expected number of entries
        System.assertNotEquals(null, taxRulesMap, 'The taxRulesMap should not be null.');
        System.assertEquals(2, taxRulesMap.size(), 'The taxRulesMap should contain 2 entries.');
        
        // Assert that each Tax_Rule_Master__c has the correct number of related Tax_Rules__c
        System.assertEquals(2, taxRulesMap.get(taxRuleMasters[0]).size(), 'Master Rule 1 should have 2 related rules.');
        System.assertEquals(1, taxRulesMap.get(taxRuleMasters[1]).size(), 'Master Rule 2 should have 1 related rule.');
        
        // Assert that the rules are ordered by Rule_Order__c
        List<Tax_Rules__c> master1Rules = taxRulesMap.get(taxRuleMasters[0]);
        System.assertEquals('Rule 1', master1Rules[0].Name, 'The first rule for Master Rule 1 should be "Rule 1".');
        System.assertEquals('Rule 2', master1Rules[1].Name, 'The second rule for Master Rule 1 should be "Rule 2".');
    }
}