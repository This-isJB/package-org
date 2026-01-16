/**
 * @module            : Real_Estate_Module
 * @description       : test class for GetProblemsTemplateConfiguration
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : GetProblemsTemplateConfiguration
 * @last modified on  : 06-07-2024
 * @last modified by  : SREERAM.R
 **/
@IsTest
public class GetProblemsTemplateConfigurationTest {
  @TestSetup
  static void makeData() {
    //Create inspection template
    Inspection_Template__c testInspectionTemplate = new Inspection_Template__c(
      Name = 'Test Inspection Template'
    );
    insert testInspectionTemplate;
    // Create problem

    List<Problem__c> testProblems = new List<Problem__c>{
      new Problem__c(
        Name = 'Test problem',
        Inspection_Template__c = testInspectionTemplate.Id
      ),
      new Problem__c(
        Name = 'Test problem',
        Inspection_Template__c = testInspectionTemplate.Id
      ),
      new Problem__c(
        Name = 'Test problem',
        Inspection_Template__c = testInspectionTemplate.Id
      )
    };
    insert testProblems;
  }
  @IsTest
  static void testMethodName() {
    Inspection_Template__c testInspectionTemplate = [
      SELECT Id
      FROM Inspection_Template__c
      LIMIT 1
    ];
    Test.startTest();
    List<Problem__c> problems = GetProblemsTemplateConfiguration.relatedProblems(
      testInspectionTemplate.Id
    );
    System.assertEquals(
      4,
      problems.size(),
      'There should be 3 problems returned'
    );
    Test.stopTest();
  }
}