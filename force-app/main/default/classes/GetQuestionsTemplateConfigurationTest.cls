/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : Handover Template Configuration
 * @last modified on  : 10-08-2024
 * @last modified by  : SREERAM.R
 **/
@IsTest
public with sharing class GetQuestionsTemplateConfigurationTest {
  @TestSetup
  static void makeData() {
    //Create inspection template

    Inspection_Template__c testInspectionTemplate = new Inspection_Template__c(
      Name = 'Test Inspection Template'
    );
    insert testInspectionTemplate;
    //Create question

    List<Questions__c> testQuestion = new List<Questions__c>{
      new Questions__c(
        Question__c = 'test question',
        Inspection_Template__c = testInspectionTemplate.Id
      ),
      new Questions__c(
        Question__c = 'test question',
        Inspection_Template__c = testInspectionTemplate.Id
      ),
      new Questions__c(
        Question__c = 'test question',
        Inspection_Template__c = testInspectionTemplate.Id
      )
    };
  }
  @IsTest
  static void testGetQuestionsTemplateConfiguration() {
    Inspection_Template__c testInspectionTemplate = [
      SELECT Id
      FROM Inspection_Template__c
      LIMIT 1
    ];
    Test.startTest();
    List<Questions__c> questions = GetQuestionsTemplateConfiguration.getQuestions(
      testInspectionTemplate.Id
    );
    System.assertEquals(
      1,
      questions.size(),
      'There should be 3 questions returned'
    );
    Test.stopTest();
  }
}