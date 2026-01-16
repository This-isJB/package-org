/**
 * @module            : Real_Estate_Module
 * @description       : get document records for document checklist lwc page
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : Document Checklist
 * @last modified on  : 12-23-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class DocumentRecordCollection {
  /**
   * @description get document records for document checklist
   * @param recordId record id of the record page in which component is used
   * @return docs document records
   */
  @AuraEnabled(cacheable=true)
  public static List<Document__c> documents(Id recordId) {
    List<Document__c> docs = new List<Document__c>();
    try {
      SObjectType objectType = recordId.getSObjectType();
      String objectApiName = objectType.getDescribe().getName();
      if (objectApiName == 'Account') {
        docs = [
          SELECT
            Id,
            Name,
            Name__c,
            Expiry_Date__c,
            Status__c,
            Document_Uploaded__c,
            Share_Point_File_Link__c,
            Digital_Sign__c,
			Signature_Status__c,
			Document_URL__c,
			Display_Order__c            
          FROM Document__c
          WHERE Account__c = :recordId
          WITH USER_MODE
          ORDER BY Display_Order__c ASC
        ];
      } else if (objectApiName == 'Contact') {
        docs = [
          SELECT
            Id,
            Name,
            Name__c,
            Expiry_Date__c,
            Status__c,
            Document_Uploaded__c,
            Share_Point_File_Link__c,
            Digital_Sign__c,
			Signature_Status__c,
			Document_URL__c,
            Display_Order__c
          FROM Document__c
          WHERE Contact__c = :recordId
          WITH USER_MODE
          ORDER BY Display_Order__c ASC
        ];
      } else if (objectApiName == 'pfxisvs__Offer__c') {
        docs = [
          SELECT
            Id,
            Name,
            Name__c,
            Expiry_Date__c,
            Status__c,
            Document_Uploaded__c,
            Share_Point_File_Link__c,
            Digital_Sign__c,
			Signature_Status__c,
			Document_URL__c,
            Display_Order__c
          FROM Document__c
          WHERE Offer__c = :recordId
          WITH USER_MODE
          ORDER BY Display_Order__c ASC
        ];
      } else if (objectApiName == 'pfxisvs__Post_Sale_Transactions__c') {
        docs = [
          SELECT
            Id,
            Name,
            Name__c,
            Expiry_Date__c,
            Status__c,
            Document_Uploaded__c,
            Share_Point_File_Link__c,
            Digital_Sign__c,
			Signature_Status__c,
			Document_URL__c,
            Display_Order__c
          FROM Document__c
          WHERE Post_Sale_Transaction__c = :recordId
          WITH USER_MODE
          ORDER BY Display_Order__c ASC
        ];
      } else if (objectApiName == 'pfxisvs__Inventory_Import__c') {
        docs = [
          SELECT
            Id,
            Name,
            Name__c,
            Expiry_Date__c,
            Status__c,
            Document_Uploaded__c,
            Share_Point_File_Link__c,
            Digital_Sign__c,
			Signature_Status__c,
			Document_URL__c,
            Display_Order__c
          FROM Document__c
          WHERE Inventory_Import__c = :recordId
          WITH USER_MODE
          ORDER BY Display_Order__c ASC
          LIMIT 1
        ];
      } else if (objectApiName == 'Lead') {
        docs = [
          SELECT
            Id,
            Name,
            Name__c,
            Expiry_Date__c,
            Status__c,
            Document_Uploaded__c,
            Share_Point_File_Link__c,
            Digital_Sign__c,
			Signature_Status__c,
			Document_URL__c,
            Display_Order__c
          FROM Document__c
          WHERE Lead__c = :recordId
          WITH USER_MODE
          ORDER BY Display_Order__c ASC
        ];
      } else if (objectApiName == 'pfxisvs__Receipt__c') {
        docs = [
          SELECT
            Id,
            Name,
            Name__c,
            Expiry_Date__c,
            Status__c,
            Document_Uploaded__c,
            Share_Point_File_Link__c,
            Digital_Sign__c,
			Signature_Status__c,
			Document_URL__c,
            Display_Order__c
          FROM Document__c
          WHERE Receipt__c = :recordId
          WITH USER_MODE
          ORDER BY Display_Order__c ASC
        ];
      } else if (objectApiName == 'pfxisvs__Joint_Owner__c') {
        docs = [
          SELECT
            Id,
            Name,
            Name__c,
            Expiry_Date__c,
            Status__c,
            Document_Uploaded__c,
            Share_Point_File_Link__c,
            Digital_Sign__c,
			Signature_Status__c,
			Document_URL__c,
            Display_Order__c
          FROM Document__c
          WHERE Joint_Owner__c = :recordId
          WITH USER_MODE
          ORDER BY Display_Order__c ASC
        ];
      } else if (objectApiName == 'pfxisvs__Invoice__c') {
        docs = [
          SELECT
            Id,
            Name,
            Name__c,
            Expiry_Date__c,
            Status__c,
            Document_Uploaded__c,
            Share_Point_File_Link__c,
            Digital_Sign__c,
			Signature_Status__c,
			Document_URL__c,
            Display_Order__c
          FROM Document__c
          WHERE Invoice__c = :recordId
          WITH USER_MODE
          ORDER BY Display_Order__c ASC
        ];
      } else if (objectApiName == 'pfxisvs__Unit_Sale__c') {
        docs = [
          SELECT
            Id,
            Name,
            Name__c,
            Expiry_Date__c,
            Status__c,
            Document_Uploaded__c,
            Share_Point_File_Link__c,
            Digital_Sign__c,
			Signature_Status__c,
			Document_URL__c,
            Display_Order__c
          FROM Document__c
          WHERE Unit_Sale__c = :recordId
          WITH USER_MODE
          ORDER BY Display_Order__c ASC
        ];
      } else if (objectApiName == 'SOA_Request__c') {
    String queryString = 'SELECT Id, Name, Name__c, Expiry_Date__c, Status__c, Document_Uploaded__c, ' +
                         'Share_Point_File_Link__c, Digital_Sign__c, Signature_Status__c, Document_URL__c, Display_Order__c ' +
                         'FROM Document__c' + ' ' +
                         'WHERE SOA_Request__c = :recordId ' +
                         'WITH USER_MODE ' +
                         'ORDER BY Display_Order__c ASC';
    docs = Database.query(queryString);
      }  else if (objectApiName == 'pfxisvs__Cheque__c') {
    String queryString = 'SELECT Id, Name, Name__c, Expiry_Date__c, Status__c, Document_Uploaded__c, ' +
                         'Share_Point_File_Link__c, Digital_Sign__c, Signature_Status__c, Document_URL__c, Display_Order__c ' +
                         'FROM Document__c' + ' ' +
                         'WHERE pfxisvs__Cheque__c = :recordId ' +
                         'WITH USER_MODE ' +
                         'ORDER BY Display_Order__c ASC';
    docs = Database.query(queryString);
      }
    } catch (Exception e) {
      throw e;
    }
    return docs;
  }
}