/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 06-27-2024
 * @last modified by  : SREERAM.R
**/
import { LightningElement, api, wire, track } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import { updateRecord } from 'lightning/uiRecordApi';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import getBeforeImages from '@salesforce/apex/GetBeforeImagesSnagReport.relatedProblems';
import getAfterImages from '@salesforce/apex/GetAfterImagesSnagReport.relatedProblems';

import INSPECTION_DETAIL_FIELD from '@salesforce/schema/Snag_Detail__c.Inspection_Detail__c';
import SNAG_ID_FIELD from '@salesforce/schema/Snag_Detail__c.Id';
import SNAG_PICTURE_CAPTURED_FIELD from '@salesforce/schema/Snag_Detail__c.Picture_Captured__c';
import SNAG_IMAGE_CONTENT_DOCUMENT_ID_FIELD from '@salesforce/schema/Snag_Detail__c.Snag_Image_Content_Document_Id__c';

const fields = [INSPECTION_DETAIL_FIELD, SNAG_IMAGE_CONTENT_DOCUMENT_ID_FIELD];

export default class SnapReportPage extends LightningElement {
    @api recordId;
    @track inspectionDetailId;
    acceptedFileFormats = ['.jpg', '.jpeg', '.png', '.pdf'];
    @track beforeImages = [];
    @track afterImages = [];
    @track contentDocuments = false;
    @track contentDocumentsList = false;
    wiredAfterImagesResult;

    @wire(getRecord, { recordId: '$recordId', fields })
    wiredSnagRecord({ error, data }) {
        if (data) {
            this.inspectionDetailId = getFieldValue(data, INSPECTION_DETAIL_FIELD);
        } else if (error) {
            console.error(error);
        }
    }

    @wire(getBeforeImages, { recordId: '$inspectionDetailId' })
    wiredBeforeImages(result) {
        if (result.data) {
            this.beforeImages = result.data.map(image => ({
                id: image.Id,
                url: image.LatestPublishedVersion.VersionDataUrl,
                altText: 'Before Images'
            }));
            this.contentDocuments = this.beforeImages.length > 0;
        } else if (result.error) {
            console.error('Error fetching before images', result.error);
        }
    }

    @wire(getAfterImages, { recordId: '$recordId' })
    wiredAfterImages(result) {
      this.wiredAfterImagesResult = result;
        if (result.data) {
            this.afterImages = result.data.map(image => ({
                id: image.Id,
                url: image.LatestPublishedVersion.VersionDataUrl,
                altText: 'After Images'
            }));
            this.contentDocumentsList = this.afterImages.length > 0;
        } else if (result.error) {
            console.error('Error fetching after images', result.error);
        }
    }

    handleUploadFinished = async () => {
        refreshApex(this.wiredAfterImagesResult);
        const fieldsForUpdate = {};
        fieldsForUpdate[SNAG_ID_FIELD.fieldApiName] = this.recordId;
        fieldsForUpdate[SNAG_PICTURE_CAPTURED_FIELD.fieldApiName] = 'Yes';
        const recordInput = { fields: fieldsForUpdate };

        try {
            await updateRecord(recordInput);
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Record updated successfully',
                    variant: 'success'
                })
            );
        } catch (error) {
            console.error('Error updating record: ', error);
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error updating record',
                    message: error.body.message,
                    variant: 'error'
                })
            );
        }
    };
}