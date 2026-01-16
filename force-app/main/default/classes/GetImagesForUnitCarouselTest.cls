/**
 * @module            : Real_Estate_Module
 * @description       : test class for GetImagesForUnitCarousel
 * @namespace         : 
 * @author            : Nisha Tony
 * @group             : Carousel
 * @last modified on  : 07-02-2024
 * @last modified by  : Nisha Tony
**/
@IsTest
public class GetImagesForUnitCarouselTest {
  static Id unitId;
@TestSetup
    static void makeData() {
    // Create project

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
    // Create property

    Properties__c properties = new Properties__c(
      Name = 'Test Property',
      Project__c = project.Id,
      Stage__c = 'Completed',
      UOM__c = 'Sq. Meter',
      Total_Area__c = 100
    );
    insert properties;
    // Create Unit

    Units__c unit = new Units__c(
      Name = 'Unit 1',
      Status__c = 'Sold',
      Project__c = project.Id,
      Properties__c = properties.Id,
      Batch_Handover_Flag__c = false,
      View__c = 'Palm View',
      Type__c = '',
      Current_Selling_Price__c = 123,
      Unit_Price__c = 123,
      UOM__c = 'Sq. Meter',
      Total_Area__c = 123
    );
    insert unit;
    // Store unit Id for use in test methods
    unitId = unit.Id;
    // Debug to ensure correct Id is being passed
    System.debug('creating with Unit Id: ' + unitId);

    //create contentVersion
    ContentVersion contentVersion = new ContentVersion(
        Title          = 'a picture',
        PathOnClient   = 'Pic.jpg',
        VersionData    = Blob.valueOf('Test Content'),
        IsMajorVersion = true
    );
    insert contentVersion;

    List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];
   
    // Create ContentDocumentLink for property
    ContentDocumentLink cdlProperty = new ContentDocumentLink();
    cdlProperty.LinkedEntityId = properties.Id;
    cdlProperty.ContentDocumentId = documents[0].Id;
    cdlProperty.ShareType = 'V';
    cdlProperty.Visibility = 'AllUsers';
    insert cdlProperty;

    // Create ContentDocumentLink for project
    ContentDocumentLink cdlProject = new ContentDocumentLink();
    cdlProject.LinkedEntityId = project.Id;
    cdlProject.ContentDocumentId = documents[0].Id;
    cdlProject.ShareType = 'V';
    cdlProject.Visibility = 'AllUsers';
    insert cdlProject;
    
  }
  

  @IsTest
    static void testGetImagesWithValidUnit() {

      // Create project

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
    // Create property

    Properties__c properties = new Properties__c(
      Name = 'Test Property',
      Project__c = project.Id,
      Stage__c = 'Completed',
      UOM__c = 'Sq. Meter',
      Total_Area__c = 100
    );
    insert properties;
    // Create Unit

    Units__c unit = new Units__c(
      Name = 'Unit 1',
      Status__c = 'Sold',
      Project__c = project.Id,
      Properties__c = properties.Id,
      Batch_Handover_Flag__c = false,
      View__c = 'Palm View',
      Type__c = '',
      Current_Selling_Price__c = 123,
      Unit_Price__c = 123,
      UOM__c = 'Sq. Meter',
      Total_Area__c = 123
    );
    insert unit;
    // Store unit Id for use in test methods
    unitId = unit.Id;
    // Debug to ensure correct Id is being passed
    System.debug('creating with Unit Id: ' + unitId);

    //create contentVersion
    ContentVersion contentVersion = new ContentVersion(
        Title          = 'a picture',
        PathOnClient   = 'Pic.jpg',
        VersionData    = Blob.valueOf('Test Content'),
        IsMajorVersion = true
    );
    insert contentVersion;

    List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];
   
    // Create ContentDocumentLink for property
    ContentDocumentLink cdlProperty = new ContentDocumentLink();
    cdlProperty.LinkedEntityId = properties.Id;
    cdlProperty.ContentDocumentId = documents[0].Id;
    cdlProperty.ShareType = 'V';
    cdlProperty.Visibility = 'AllUsers';
    insert cdlProperty;

    // Create ContentDocumentLink for project
    ContentDocumentLink cdlProject = new ContentDocumentLink();
    cdlProject.LinkedEntityId = project.Id;
    cdlProject.ContentDocumentId = documents[0].Id;
    cdlProject.ShareType = 'V';
    cdlProject.Visibility = 'AllUsers';
    insert cdlProject;

    Test.startTest();
        List<ContentDocument> images = GetImagesForUnitCarousel.getImages(unitId);
    Test.stopTest();
        // Assert that images are returned
        System.assert(images.size() > 0, 'Expected images to be returned for a valid unit.');
    }

}