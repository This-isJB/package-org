/**
 * @module            : Real_Estate_Module
 * @description       : get images to be displayed in the carousel
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : Carousel
 * @last modified on  : 06-27-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class GetImagesForUnitCarousel {
  /**
   * @description Get images from project and property related to the unit
   * @param recordId unit id
   * @return returns LatestPublishedVersion.VersionDataUrl of the images related to project and property related to the id passes
   */
  @AuraEnabled(cacheable=true)
  public static List<ContentDocument> getImages(String recordId) {
    Units__c unit = [
      SELECT Id, Project__c, Properties__c
      FROM Units__c
      WHERE Id = :recordId
      WITH USER_MODE 
      LIMIT 1
    ];
    String projectId = unit.Project__c;
    String propertyId = unit.Properties__c;
    List<ContentDocumentLink> projectImagesLink = [
      SELECT
        Id,
        ContentDocumentId,
        ContentDocument.Title,
        LinkedEntity.Name,
        LinkedEntityId,
        ContentDocument.Id
      FROM ContentDocumentLink
      WHERE LinkedEntityId = :projectId
      WITH USER_MODE
    ];
    List<ContentDocumentLink> propertyImagesLink = [
      SELECT
        Id,
        ContentDocumentId,
        ContentDocument.Title,
        LinkedEntity.Name,
        LinkedEntityId,
        ContentDocument.Id
      FROM ContentDocumentLink
      WHERE LinkedEntityId = :propertyId
      WITH USER_MODE
    ];
    List<ContentDocumentLink> imagesLink = new List<ContentDocumentLink>();
    imagesLink.addAll(propertyImagesLink);
    imagesLink.addAll(projectImagesLink);
    List<String> contentDocuments = new List<String>();
    for (ContentDocumentLink contentDocumentLink : imagesLink) {
      contentDocuments.add(contentDocumentLink.ContentDocument.Id);
    }
    List<ContentDocument> images = [
      SELECT LatestPublishedVersion.VersionDataUrl
      FROM ContentDocument
      WHERE Id IN :contentDocuments
      WITH USER_MODE
    ];
    return images;
  }
}