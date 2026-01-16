/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 07-17-2024
 * @last modified by  : SREERAM.R
**/
import { LightningElement,wire,track, api } from 'lwc';
import { FlowAttributeChangeEvent,FlowNavigationNextEvent, } from 'lightning/flowSupport';
//Apex class
import getunits from '@salesforce/apex/pauUnitSearchDataTable.getPAUunits';
import getAvailableunits from '@salesforce/apex/pauUnitSearchDataTable.getAvailableunits';
import getunitsforUnblock from '@salesforce/apex/pauUnitSearchDataTable.getunitsforUnblock';
import getunitsforBlock from '@salesforce/apex/pauUnitSearchDataTable.getunitsforBlock';
import createPAU from '@salesforce/apex/batchApexPAU.createPAU';
//Functions
import{refreshApex} from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import { CurrentPageReference } from 'lightning/navigation';
//data table columns
const colum = [
    {label: 'Property Picture',type: 'customPictureType',
    typeAttributes:{pictureUrl: {fieldName: 'propertyImage__c' }},
    cellAttributes: { alignment: 'center' }},
    { label: 'Unit', fieldName: 'Name' },
    { label: 'Unit Type', fieldName: 'Type__c' },
    { label: 'Unit View', fieldName: 'View__c' }, 
    { label: 'Status', fieldName: 'Status__c' },      
    { label: 'Bedrooms', fieldName: 'Bedrooms__c' },
    { label: 'Unit Price', fieldName: 'Unit_Price__c', type:'Currency'},
    { label: 'Property', fieldName: 'PropertyName__c' },
    { label: 'Total Area', fieldName: 'Total_Area__c' },
    { label: 'Tax Value', fieldName: 'Tax_Value__c', type:'Currency'},
    { label: 'Total Price', fieldName: 'Unit_Price_Including_Tax__c', type:'Currency'}
 ];
 
export default class pauUnitSearchTable extends NavigationMixin(LightningElement) {
    
    col = colum;
    property = null;
    type= null;
    view= null;
    pricemax= null;
    pricemin= null;
    areamax= null;
    areamin= null;
    floor= null;
    bedroom= null;
    furnish= null;
    unit= null;

    visibleProducts=[];
    @api selectedRecordIds = [];
    @api varSelectedRows=[];
    @api varPAUId;
    @api activityType;
    @api objectApiName;

    @track data;
    @track error;
    @track items = [];
    @track recordCount = 20;
    @track loadMoreStatus = '';
    @track totalRecountCount = 0;
    @track targetDatatable;
    @track allUnits=[];
    

    @wire(CurrentPageReference) pageRef;
    varPAUId;
    activityType;

    //wire adapter or another method that is called when the pageRef is available
    @wire(CurrentPageReference)
    currentPageReferenceHandler(pageRef) {
        if (pageRef) {
            
            console.log('pageRef:', pageRef);
            // Get the query parameters
            const { state } = pageRef;
            const { c__varPAUId,c__activityType,c__objectApiName } = state;
            // Log objectApiName to the console
            console.log('Object API Name:', c__objectApiName);
            if (c__varPAUId) {
                this.varPAUId = c__varPAUId;
                // Now, the c__varPAUId value in this.varPAUId
            }
            if(c__activityType){
                this.activityType= c__activityType;
            }
        }
    }    

    //Initializing
    connectedCallback() {
    //    this.varPAUId = this.pageRef.state.c__varPAURecordId;

        
        this.loadInitialUnits();
    }
    loadInitialUnits() {
        // Replace this with Apex method for initial data retrieval
        const activityType = this.activityType;
        let loadMethod; // Variable to hold the appropriate Apex method
        if (activityType === 'Update'){
            loadMethod=getunits({
                unitType: this.type,
                bedrooms: this.bedroom,
                minPrice: this.pricemin,
                maxPrice: this.pricemax,
                property: this.property,
                view: this.view,
                maxArea: this.areamax,
                minArea: this.areamin,
                floorNumber: this.floor,
                furnishStatus: this.furnish,
                unitName: this.unit,
            });
        }
        else if (activityType === 'Block'){
            loadMethod=getunitsforBlock({
                unitType: this.type,
                bedrooms: this.bedroom,
                minPrice: this.pricemin,
                maxPrice: this.pricemax,
                property: this.property,
                view: this.view,
                maxArea: this.areamax,
                minArea: this.areamin,
                floorNumber: this.floor,
                furnishStatus: this.furnish,
                unitName: this.unit,
            });
        }
        else if (activityType === 'Unblock'){
            loadMethod=getunitsforUnblock({
                unitType: this.type,
                bedrooms: this.bedroom,
                minPrice: this.pricemin,
                maxPrice: this.pricemax,
                property: this.property,
                view: this.view,
                maxArea: this.areamax,
                minArea: this.areamin,
                floorNumber: this.floor,
                furnishStatus: this.furnish,
                unitName: this.unit,
            });
        }
        else if (activityType === 'Release'){
            loadMethod=getAvailableunits({
                unitType: this.type,
                bedrooms: this.bedroom,
                minPrice: this.pricemin,
                maxPrice: this.pricemax,
                property: this.property,
                view: this.view,
                maxArea: this.areamax,
                minArea: this.areamin,
                floorNumber: this.floor,
                furnishStatus: this.furnish,
                unitName: this.unit,
            });
        }
        if (loadMethod){
            loadMethod
            .then((result) => {
                if (result) {
                    // Process and update the data
                    this.allUnits = result; // Update allUnits with the filtered data
                    this.processData(result);
                }
            })
            .catch((error) => {
                console.error('Error retrieving Units:', error);
            });
        }
    }
    //Lazy Loading
    processData(data) {
        const result = JSON.parse(JSON.stringify(data));
        result.forEach((record) => {
            record.linkAccount = '/' + record.Id;
        });
        this.totalRecountCount = result.length;
        this.items = result;
        this.loadInitialData();
    }
    loadInitialData() {
        this.data = this.items.slice(0, this.recordCount);
        if (this.totalRecountCount > this.recordCount) {
            // More data is available, enable "Load More" action
            this.loadMoreStatus = 'Load More';
        }
    }
    handleLoadMore() {
        this.recordCount += 20; // Increase the record count
        this.loadMoreStatus = 'Loading'; // Show loading spinner

        // Check if there are more items to load
        if (this.recordCount <= this.totalRecountCount) {
            this.data = this.items.slice(0, this.recordCount);
        } else {
            // No more data to load
            this.loadMoreStatus = '';
        }
    }
    //Filtering process called from Filter page
    searchfilter(event){
        if(event.detail.property)
            {
            this.property = event.detail.property;
           // alert(this.property);
            }
            else
            {
                this.property = null;
            }
            if(event.detail.type)
            {
                this.type = event.detail.type;
            }
            else
            {
                this.type = null;
            }
            if(event.detail.view)
            {
                this.view = event.detail.view;
            }
            else
            {
                this.view = null;
            }
            if(event.detail.pricemax)
            {
                this.pricemax = event.detail.pricemax;
            }
            else
            {
                this.pricemax = 987456123;
            }
            if(event.detail.pricemin)
            {
                this.pricemin = event.detail.pricemin;
            }
          else
           {
                this.pricemin = 0;
            }
            if(event.detail.areamax)
            {
                this.areamax = event.detail.areamax;
            }
            else
            {
                this.areamax = 987456123;
            }
            if(event.detail.areamin)
            {
                this.areamin = event.detail.areamin;
            }
            else
            {
                this.areamin = 0;
            }
            if(event.detail.floor)
            {
                this.floor = event.detail.floor;
            }
            else
            {
                this.floor = null;
            }
            if(event.detail.bedroom)
            {
                this.bedroom = event.detail.bedroom;
            }
            else
            {
                this.bedroom = null;
            }
            if(event.detail.furnished)
            {
                this.furnish = event.detail.furnished;
            }
            else
            {
                this.furnish = null;
            }
            if(event.detail.name)
            {
                this.unit = event.detail.name;
            }
            else
            {
                this.unit = null;
            }
            // After updating filter criteria, reload the data
            this.loadInitialUnits();
            console.log(event.detail);

           }
    //Handling records which are selected by user       
    selectedRecordMap = {};
    selectedUnits;

    handleRowSelection(event) {
    const selectedRows = event.detail.selectedRows;
    switch (event.detail.config.action) {
        case 'selectAllRows':
           // alert('selectAllRows');
            this.selectedRecordMap = {};
            selectedRows.forEach((row) => {
                this.selectedRecordMap[row.Id] = true;
            });
           // alert(JSON.stringify(this.selectedRecordMap));
            break;
        case 'rowSelect':
          //  alert('rowSelect');                    
            selectedRows.forEach((row) => {
                this.selectedRecordMap[row.Id] = true;
            });
          //  alert(JSON.stringify(this.selectedRecordMap));
            break;
        case 'rowDeselect':
          //  alert('rowDeselect');
            for (const id in this.selectedRecordMap) {
                if (!selectedRows.find((selectedRow) => selectedRow.Id === id)) {
                    delete this.selectedRecordMap[id];
                }
            }
          //  alert(JSON.stringify(this.selectedRecordMap));
            break;
        case 'deselectAllRows':
           // alert('deselectAllRows');
                for (const id in this.selectedRecordMap) {
                    if (!selectedRows.find((selectedRow) => selectedRow.Id === id)) {
                        delete this.selectedRecordMap[id];
                    }
                }
                break;
        default:
                break;
        }
        //Assigning recordIds which are selected by user
        this.selectedRecordIds = Object.keys(this.selectedRecordMap);
       // alert(this.selectedRecordIds);
    }
        // Handling the action when 'Create PAU Units' button is clicked
        handleInvokeBatchJob() {
       
        //Navigating to newly created PAU record
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId:this.varPAUId,
                objectApiName: 'Property_Attribute_Update__c',
                actionName: 'view'
            }
        });
        //Calling the batchApexPau apex class and sending parameters
        this.callApexMethod(this.selectedRecordIds,this.varPAUId,this.activityType);
        }
        //Method to call apex class
        callApexMethod(selectedRecordIds, varPAUId,activityType) {
            createPAU({ selectedRecordIds, varPAUId,activityType })
                .then(result => {
                    console.log('result:' + result);
                })
                .catch(error => {
                    // Handle any errors
                });
        }

    Refresh()  
    {
        return refreshApex(this.mydata);
    }
   
    }