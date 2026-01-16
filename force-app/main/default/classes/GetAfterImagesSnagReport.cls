/**
 * @module             : Real_Estate_Module
 * @description        : get images from related unit handover
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Snag Report
 * @last modified on   : 05-30-2024
 * @last modified by   : SREERAM.R
 **/
public with sharing class GetAfterImagesSnagReport {
  /**
   * @description Get images attached to the snag record
   * @param recordId snag record id
   * @return returns LatestPublishedVersion.VersionDataUrl of the images related to record id passed
   */
  @AuraEnabled(cacheable=true)
  public static List<ContentDocument> relatedProblems(String recordId) {
    List<ContentDocumentLink> imagesLink = [
      SELECT
        Id,
        ContentDocumentId,
        ContentDocument.Title,
        LinkedEntity.Name,
        LinkedEntityId,
        ContentDocument.Id
      FROM ContentDocumentLink
      WHERE LinkedEntityId = :recordId
      WITH USER_MODE
    ];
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