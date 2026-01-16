/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 09-03-2024
 * @last modified by  : SREERAM.R
**/
@isTest
public with sharing class QuestionTriggerTest {
@TestSetup
static void makeData(){
          // Insert an Inspection Template
        Inspection_Template__c inspectionTemplate = new Inspection_Template__c(
            Bedrooms__c = 2,
            Status__c = 'Active',
            Unit_Type__c = 'Shop'
        );
        insert inspectionTemplate;
            //Insert question


    List<Questions__c> testQuestion = new List<Questions__c>{
      new Questions__c(
        Question__c = 'test question',
        Inspection_Template__c = inspectionTemplate.Id,
          Type__c = 'Rating'
      ),
      new Questions__c(
        Question__c = 'test question',
        Inspection_Template__c = inspectionTemplate.Id,
          Type__c = 'Rating'
      ),
      new Questions__c(
        Question__c = 'test question',
        Inspection_Template__c = inspectionTemplate.Id,
          Type__c = 'Rating'
      )
    };

    insert testQuestion;
}
    @isTest
    static void questionTest() {
        List<Questions__c> questions = [SELECT Id FROM Questions__c];
        Questions__c question = questions[0];
        question.Display_Order__c = 0;
        Update question;
        question.Display_Order__c = 2;
        Update question;
        Delete question;
    }
}