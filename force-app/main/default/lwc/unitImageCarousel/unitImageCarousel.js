/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 06-27-2024
 * @last modified by  : SREERAM.R
**/
import { LightningElement,api,wire,track } from 'lwc';

import getImages from '@salesforce/apex/GetImagesForUnitCarousel.getImages'


export default class UnitImageCarousel extends LightningElement {
    @api recordId;
    @track contentDocuments = false;
    @track beforeImages = [];
        @wire(getImages, { recordId: '$recordId' })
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
}