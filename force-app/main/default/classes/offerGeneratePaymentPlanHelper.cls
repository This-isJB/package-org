/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : 
 * @last modified on   : 12-10-2024
 * @last modified by   : SREERAM.R
 * @last modification  : 
**/
public with sharing class offerGeneratePaymentPlanHelper {
  
    
    private class FriendlyLicenseException extends Exception {}

  public class OfferItemCreationInput {
    public List<Payment_Item_Master__c> mainReceivableItems;
    public List<Payment_Item_Master__c> nonMainReceivableItems;
    public Payment_Item_Master__c apartmentPriceReceivableItems;
    public Offer__c offer;
  }

  public static void GeneratePaymentPlanHelper(List<Offer__c> offerGeneratePaymentPlan) {
    system.debug(
      'Inside offerGeneratePaymentPlanHelper.GeneratePaymentPlanHelper'
    );

    /*  License module update
    LicenseFacade.LicenseResult res = LicenseFacade.validate(false); 
      if(!res.isValid){
          //ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, res.message));
           throw new FriendlyLicenseException(res.message);
          //throw new LicenseException(res.message);     
          }
    */  

    Set<Id> paymentPlanTemplatesIds = new Set<Id>();
    Set<Id> unitIds = new Set<Id>();
    for (Offer__c offer : offerGeneratePaymentPlan) {
      paymentPlanTemplatesIds.add(offer.Payment_Plan_Template__c);
      if (offer.Parking_Payment_Plan__c != null) {
        paymentPlanTemplatesIds.add(offer.Parking_Payment_Plan__c);
      }
      unitIds.add(offer.Unit__c);
    }
    List<Template_Item__c> templateItems = [
      SELECT
        Id,
        Item_Name__c,
        Payment_Plan_Template__c,
        Days__c,
        Percentage__c,
        Payment_Item_Master__c,
        Payment_Item_Master__r.Name,
        Payment_Based_On__c,
        Milestone__c,
        Order__c,
        Tentative_Due_Date__c,
        Milestone__r.Tentative_Due_Date_of_Completion__c,
        Milestone__r.Actual_Date_of_Completion__c
      FROM Template_Item__c
      WHERE Payment_Plan_Template__c IN :paymentPlanTemplatesIds
    ];
    Set<Id> templateItemIds = new Set<Id>();
    for(Template_Item__c templateItem : templateItems){
    	templateItemIds.add(templateItem.Id);
    }
    List<Template_Item__c> parentTemplateItem = [
      SELECT
        Id,
        Item_Name__c,
        Payment_Plan_Template__c,
        Days__c,
        Percentage__c,
        Payment_Item_Master__c,
        Payment_Item_Master__r.Name,
        Payment_Based_On__c,
        Milestone__c,
        Order__c,
        Tentative_Due_Date__c,
        Milestone__r.Tentative_Due_Date_of_Completion__c,
        Milestone__r.Actual_Date_of_Completion__c,
        Parent_Template_Item__c
      FROM Template_Item__c
      WHERE Parent_Template_Item__c IN :templateItemIds];
    Map<Id,List<Template_Item__c>> childTemplateItemMap = new Map<Id,List<Template_Item__c>>();
      for(Template_Item__c templateItem : parentTemplateItem){
          if(childTemplateItemMap.containsKey(templateItem.Parent_Template_Item__c)){
              childTemplateItemMap.get(templateItem.Parent_Template_Item__c).add(templateItem);
          } else{
              childTemplateItemMap.put(templateItem.Parent_Template_Item__c, new List<Template_Item__c>{ templateItem });
          }
      }
    List<Units__c> Units = [
      SELECT Id, Handover_on__c
      FROM Units__c
      WHERE Id IN :unitIds
    ];
    map<Id, Units__c> unitMap = new Map<Id, Units__c>();
    for (Units__c Unit : Units) {
      if (!unitMap.containsKey(Unit.Id)) {
        unitMap.put(Unit.Id, Unit);
      }
    }
    map<Id, Units__c> offerIdUnitMap = new Map<Id, Units__c>();
    for (Offer__c offer : offerGeneratePaymentPlan) {
      if (!offerIdUnitMap.containsKey(offer.Id)) {
        offerIdUnitMap.put(offer.Id, unitMap.get(offer.Unit__c));
      }
    }
    map<Id, List<Template_Item__c>> paymentPlanTemplateTemplateItemMap = new Map<Id, List<Template_Item__c>>();
    map<Id, Date> milestoneDateMap = new Map<Id, Date>();
    for (Template_Item__c templateItem : templateItems) {
      if (
        !paymentPlanTemplateTemplateItemMap.containsKey(
          templateItem.Payment_Plan_Template__c
        )
      ) {
        paymentPlanTemplateTemplateItemMap.put(
          templateItem.Payment_Plan_Template__c,
          new List<Template_Item__c>()
        );
      }
      if (!milestoneDateMap.containsKey(templateItem.Milestone__c)) {
        if (templateItem.Milestone__r.Actual_Date_of_Completion__c != null) {
          milestoneDateMap.put(
            templateItem.Milestone__c,
            templateItem.Milestone__r.Actual_Date_of_Completion__c
          );
        } else {
          if (
            templateItem.Milestone__r.Tentative_Due_Date_of_Completion__c !=
            null
          ) {
            milestoneDateMap.put(
              templateItem.Milestone__c,
              templateItem.Milestone__r.Tentative_Due_Date_of_Completion__c
            );
          }
        }
      }
      paymentPlanTemplateTemplateItemMap.get(
          templateItem.Payment_Plan_Template__c
        )
        .add(templateItem);
    }
    map<Offer__c, List<Template_Item__c>> offerTemplateItemMap = new Map<Offer__c, List<Template_Item__c>>();
    map<Offer__c, Set<Id>> offerPaymentItemMasterIdsMap = new Map<Offer__c, Set<Id>>();
    for (Offer__c offer : offerGeneratePaymentPlan) {
      List<Template_Item__c> templateItemList = new List<Template_Item__c>();
      templateItems = paymentPlanTemplateTemplateItemMap.get(
        offer.Payment_Plan_Template__c
      );
      if (offer.Parking_Payment_Plan__c != null) {
        templateItems.addAll(
          paymentPlanTemplateTemplateItemMap.get(offer.Parking_Payment_Plan__c)
        );
      }
      if (!offerTemplateItemMap.containsKey(offer)) {
        offerTemplateItemMap.put(offer, templateItems);
      }
      for (Template_Item__c templateItem : templateItems) {
        if (!offerPaymentItemMasterIdsMap.containsKey(offer)) {
          offerPaymentItemMasterIdsMap.put(offer, new Set<Id>());
        }
        offerPaymentItemMasterIdsMap.get(offer).add(templateItem.Item_Name__c);
      }
    }
    if (offerTemplateItemMap != null && offerTemplateItemMap.size() > 0) {
      generatePaymentPlan(
        offerTemplateItemMap,
        offerPaymentItemMasterIdsMap,
        milestoneDateMap,
        offerIdUnitMap,
        childTemplateItemMap
      );
    }
  }

  private static void generatePaymentPlan(
    map<Offer__c, List<Template_Item__c>> offerTemplateItemMap,
    map<Offer__c, Set<Id>> offerPaymentItemMasterIdsMap,
    map<Id, Date> milestoneDateMap,
    map<Id, Units__c> offerIdUnitMap,
    Map<Id,List<Template_Item__c>>  childTemplateItemMap
  ) {
    Set<ID> paymentItemMasterIds = new Set<Id>();
    for (Offer__c offer : (offerTemplateItemMap).keySet()) {
      List<Template_Item__c> templateItems = new List<Template_Item__c>();
      templateItems = offerTemplateItemMap.get(offer);
      for (Template_Item__c templateItem : templateItems) {
        paymentItemMasterIds.add(templateItem.Item_Name__c);
      }
    }
    List<Payment_Item_Master__c> paymentItemMasters = [
      SELECT
        Id,
        Added_To_Total_Deal_Value__c,
        Amount_Field__c,
        Amount_Percentage__c,
        Category__c,
        Display_Order__c,
        Main_item__c,
        Name__c,
        Name,
        Object_Name__c,
        Payment_Type__c,
        Type__c,
        Tax_Applicable_From__c,
        Tax_Code__c,
        Tax_Code__r.Tax_Percentage__c
      FROM Payment_Item_Master__c
      WHERE Id IN :paymentItemMasterIds
    ];
    map<Id, Payment_Item_Master__c> PaymentItemMastersMap = new Map<Id, Payment_Item_Master__c>();
    for (Payment_Item_Master__c paymentItemMaster : paymentItemMasters) {
      if (!PaymentItemMastersMap.containsKey(paymentItemMaster.Id)) {
        PaymentItemMastersMap.put(paymentItemMaster.Id, paymentItemMaster);
      }
    }
    system.debug('PaymentItemMastersMap : ' + PaymentItemMastersMap);
    List<OfferItemCreationInput> OfferItemCreationInputs = new List<OfferItemCreationInput>();
    for (Offer__c offer : (offerTemplateItemMap).keySet()) {
      system.debug('offer : ' + offer);
      OfferItemCreationInput input = new OfferItemCreationInput();
      input.offer = offer;
      input.offer = offer;
      input.nonMainReceivableItems = new List<Payment_Item_Master__c>();
      input.apartmentPriceReceivableItems = new Payment_Item_Master__c();
      input.mainReceivableItems = new List<Payment_Item_Master__c>();
      Set<Id> paymentItemMastersIds = new Set<Id>();
      paymentItemMastersIds = offerPaymentItemMasterIdsMap.get(offer);
      system.debug('paymentItemMastersIds : ' + paymentItemMastersIds);
      for (Id paymentItemMastersId : paymentItemMastersIds) {
        Payment_Item_Master__c paymentItemMaster = new Payment_Item_Master__c();
        paymentItemMaster = PaymentItemMastersMap.get(paymentItemMastersId);
        system.debug('paymentItemMaster : ' + paymentItemMaster);
        if (paymentItemMaster != null) {
          if (paymentItemMaster.Main_item__c == false) {
            if (offer.Type__c != 'Transfer') {
              input.nonMainReceivableItems.add(paymentItemMaster);
            }
          } else {
            if (paymentItemMaster.Name == 'Apartment Price') {
              input.apartmentPriceReceivableItems = paymentItemMaster;
            } else {
              input.mainReceivableItems.add(paymentItemMaster);
            }
          }
        }
      }
      OfferItemCreationInputs.add(input);
    }
    system.debug('OfferItemCreationInputs : ' + OfferItemCreationInputs);
    createOfferItem(
      OfferItemCreationInputs,
      offerTemplateItemMap,
      milestoneDateMap,
      offerIdUnitMap,
      childTemplateItemMap
    );
  }

  public static void createOfferItem(
    List<OfferItemCreationInput> OfferItemCreationInputs,
    map<Offer__c, List<Template_Item__c>> offerTemplateItemMap,
    map<Id, Date> milestoneDateMap,
    map<Id, Units__c> offerIdUnitMap,
    Map<Id,List<Template_Item__c>> childTemplateItemMap
  ) {
    List<Offer_Item__c> newOfferItems = new List<Offer_Item__c>();
    for (OfferItemCreationInput offerSet : OfferItemCreationInputs) {
      Id offerid = offerSet.offer.Id;
      Id unitid = offerSet.offer.Unit__c;
      Id propertyid;
if (offerSet.offer.property_id__c != null) {
    propertyid = Id.valueOf(offerSet.offer.property_id__c);
}   
      //Id propertyid = Id.valueOf(offerSet.offer.property_id__c);
      Id projectid = Id.valueOf(offerSet.offer.Project_Id_Formula__c);
      decimal taxpercentage = offerSet.offer.Tax_Percentage__c;
      Decimal nonMainTotalPercentage = 0;
      if (offerSet.nonMainReceivableItems != null) {
        for (
          Payment_Item_Master__c receivableItem : offerSet.nonMainReceivableItems
        ) {
          String objectName = receivableItem.Object_Name__c;
          String amountField = receivableItem.Amount_Field__c;
          Decimal percentage = receivableItem.Amount_Percentage__c;
          nonMainTotalPercentage += receivableItem.Amount_Percentage__c;
          if(receivableItem.Tax_Applicable_From__c == 'Payment Item Master'){
        taxpercentage = receivableItem.Tax_Code__r.Tax_Percentage__c;  
          }
          if(receivableItem.Tax_Applicable_From__c != 'Payment Item Master'){
            taxpercentage = offerSet.offer.Tax_Percentage__c;
           }
          if (objectName != null) {
            String objectId = '';
            String soqlQuery = '';
            switch on objectName {
              when 'Offer__c' {
                objectId = '\'' + offerid + '\'';
              }
              when 'Units__c' {
                objectId = '\'' + unitid + '\'';
              }
              when 'Properties__c' {
                objectId = '\'' + propertyid + '\'';
              }
              when 'Project__c' {
                objectId = '\'' + projectid + '\'';
              }
            }
            soqlQuery =
              'SELECT ' +
              amountField +
              ' FROM ' +
              objectName +
              ' WHERE ID = ' +
              objectId;
            System.debug('SOQL Query: ' + soqlQuery);
            List<SObject> records = Database.query(soqlQuery);
            Decimal amountValue = null;
            if (records != null && !records.isEmpty()) {
              SObject record = records[0];
              amountValue = (Decimal) record.get(amountField);
              amountValue = amountValue * (percentage / 100);
              decimal TaxValue = amountValue * (taxpercentage / 100);
              decimal totalAmount = amountValue + TaxValue;
              Offer_Item__c newOfferItem = new Offer_Item__c();
              newOfferItem.Amount_Excluding_Tax__c = amountValue.setScale(2)
                .round(System.RoundingMode.CEILING);
              newOfferItem.main_item__c = true;
              newOfferItem.Tax_Code__c = offerSet.offer.Tax_Code__c;
              newOfferItem.Offer__c = offerid;
              newOfferItem.Receivable_Item__c = receivableItem.Id;
              newOfferItem.Name__c = receivableItem.Name;
              newOfferItem.Tax_Value__c = TaxValue.setScale(2)
                .round(System.RoundingMode.CEILING);
              newOfferItem.Amount__c = totalAmount.setScale(2)
                .round(System.RoundingMode.CEILING);
              newOfferItem.Distributed_Amount__c = totalAmount.setScale(2)
                .round(System.RoundingMode.CEILING);
              newOfferItems.add(newOfferItem);
            }
          }
        }
      }
      if (offerSet.apartmentPriceReceivableItems != null) {
        Payment_Item_Master__c receivableItem = new Payment_Item_Master__c();
        receivableItem = offerSet.apartmentPriceReceivableItems;
        String objectName = receivableItem.Object_Name__c;
        String amountField = receivableItem.Amount_Field__c;
        Decimal percentage = (receivableItem.Amount_Percentage__c -
        nonMainTotalPercentage);
        if(receivableItem.Tax_Applicable_From__c == 'Payment Item Master'){
          taxpercentage = receivableItem.Tax_Code__r.Tax_Percentage__c;  
        }
        if(receivableItem.Tax_Applicable_From__c != 'Payment Item Master'){
          taxpercentage = offerSet.offer.Tax_Percentage__c;
        } 
        System.debug('ObjectName: ' + objectName);
        System.debug('AmountField: ' + amountField);
        System.debug('Percentage: ' + percentage);
        if (objectName != null) {
          String objectId = '';
          String soqlQuery = '';
          switch on objectName {
            when 'Offer__c' {
              objectId = '\'' + offerid + '\'';
            }
            when 'Units__c' {
              objectId = '\'' + unitid + '\'';
            }
            when 'Properties__c' {
              objectId = '\'' + propertyid + '\'';
            }
            when 'Project__c' {
              objectId = '\'' + projectid + '\'';
            }
          }
          soqlQuery =
            'SELECT ' +
            amountField +
            ' FROM ' +
            objectName +
            ' WHERE ID = ' +
            objectId;
          System.debug('SOQL Query: ' + soqlQuery);
          List<SObject> records = Database.query(soqlQuery);
          Decimal amountValue = null;
          if (records != null && !records.isEmpty()) {
            SObject record = records[0];
            amountValue = (Decimal) record.get(amountField);
            amountValue = amountValue * (percentage / 100);
            decimal TaxValue = amountValue * (taxpercentage / 100);
            decimal totalAmount = amountValue + TaxValue;
            Offer_Item__c newOfferItem = new Offer_Item__c();
            newOfferItem.Amount_Excluding_Tax__c = amountValue.setScale(2)
              .round(System.RoundingMode.CEILING);
            newOfferItem.main_item__c = true;
            newOfferItem.Offer__c = offerid;
            newOfferItem.Tax_Code__c = offerSet.offer.Tax_Code__c;
            newOfferItem.Receivable_Item__c = receivableItem.Id;
            newOfferItem.Name__c = receivableItem.Name;
            newOfferItem.Tax_Value__c = TaxValue.setScale(2)
              .round(System.RoundingMode.CEILING);
            newOfferItem.Amount__c = totalAmount.setScale(2)
              .round(System.RoundingMode.CEILING);
            newOfferItem.Distributed_Amount__c = totalAmount.setScale(2)
              .round(System.RoundingMode.CEILING);
            newOfferItems.add(newOfferItem);
          }
        }
      }
      if (offerSet.mainReceivableItems != null) {
        for (
          Payment_Item_Master__c receivableItem : offerSet.mainReceivableItems
        ) {
        if(receivableItem.Tax_Applicable_From__c == 'Payment Item Master'){
          taxpercentage = receivableItem.Tax_Code__r.Tax_Percentage__c;  
        }
        if(receivableItem.Tax_Applicable_From__c != 'Payment Item Master'){
          taxpercentage = offerSet.offer.Tax_Percentage__c;
        }
          String objectName = receivableItem.Object_Name__c;
          String amountField = receivableItem.Amount_Field__c;
          Decimal percentage = receivableItem.Amount_Percentage__c;
          if (objectName != null) {
            String objectId = '';
            String soqlQuery = '';
            switch on objectName {
              when 'Offer__c' {
                objectId = '\'' + offerid + '\'';
              }
              when 'Units__c' {
                objectId = '\'' + unitid + '\'';
              }
              when 'Properties__c' {
                objectId = '\'' + propertyid + '\'';
              }
              when 'Project__c' {
                objectId = '\'' + projectid + '\'';
              }
            }
            soqlQuery =
              'SELECT ' +
              amountField +
              ' FROM ' +
              objectName +
              ' WHERE ID = ' +
              objectId;
            List<SObject> records = Database.query(soqlQuery);
            Decimal amountValue = null;
            if (records != null && !records.isEmpty()) {
              SObject record = records[0];
              amountValue = (Decimal) record.get(amountField);
              amountValue = amountValue * (percentage / 100);
              decimal TaxValue = amountValue * (taxpercentage / 100);
              decimal totalAmount = amountValue + TaxValue;
              Offer_Item__c newOfferItem = new Offer_Item__c();
              // newOfferItem.Amount_Excluding_Tax__c = amountValue;
              Decimal roundedAmount = amountValue.setScale(2)
                .round(System.RoundingMode.CEILING);
              newOfferItem.Amount_Excluding_Tax__c = roundedAmount;
              newOfferItem.main_item__c = true;
              newOfferItem.Offer__c = offerid;
              newOfferItem.Receivable_Item__c = receivableItem.Id;
              newOfferItem.Name__c = receivableItem.Name;
              // newOfferItem.Tax_Value__c = TaxValue;
              Decimal roundedTaxValue = TaxValue.setScale(2)
                .round(System.RoundingMode.CEILING);
              newOfferItem.Tax_Value__c = roundedTaxValue;
              newOfferItem.Tax_Code__c = offerSet.offer.Tax_Code__c;
              // newOfferItem.Amount__c = totalAmount;
              Decimal roundedTotalAmount = totalAmount.setScale(2)
                .round(System.RoundingMode.CEILING);
              newOfferItem.Amount__c = roundedTotalAmount;
              newOfferItem.Distributed_Amount__c = roundedTotalAmount;
              newOfferItems.add(newOfferItem);
            }
          }
        }
      }
    }
    insert newOfferItems;
    offerPaymentPlanItemsGeneration(
      newOfferItems,
      offerTemplateItemMap,
      milestoneDateMap,
      offerIdUnitMap,
      childTemplateItemMap
    );
  }

  private static void offerPaymentPlanItemsGeneration(
    List<Offer_Item__c> newOfferItems,
    map<Offer__c, List<Template_Item__c>> offerTemplateItemMap,
    map<Id, Date> milestoneDateMap,
    map<Id, Units__c> offerIdUnitMap,
    Map<Id,List<Template_Item__c>> childTemplateItemMap
  ) {
    system.debug(
      'Inside offerGeneratePaymentPlanHelper.offerPaymentPlanItemsGeneration'
    );
    map<Id, Set<Offer_Item__c>> offerIdOfferItemMap = new Map<Id, Set<Offer_Item__c>>();
    for (Offer_Item__c newOfferItem : newOfferItems) {
      if (!offerIdOfferItemMap.containsKey(newOfferItem.Offer__c)) {
        offerIdOfferItemMap.put(
          newOfferItem.Offer__c,
          new Set<Offer_Item__c>()
        );
      }
      offerIdOfferItemMap.get(newOfferItem.Offer__c).add(newOfferItem);
    }
    map<Id, List<Template_Item__c>> offerIdTemplateItemMap = new Map<Id, List<Template_Item__c>>();
    for (Offer__c offer : offerTemplateItemMap.keySet()) {
      List<Template_Item__c> templateItems = new List<Template_Item__c>();
      templateItems = offerTemplateItemMap.get(offer);
      if (!offerIdTemplateItemMap.containsKey(offer.Id)) {
        offerIdTemplateItemMap.put(offer.Id, templateItems);
      }
    }
    Set<Id> offerIds = new Set<Id>();
    offerIds = offerIdOfferItemMap.keySet();
    map<Offer_Item__c, List<Template_Item__c>> offerItemTemplateItemMap = new Map<Offer_Item__c, List<Template_Item__c>>();
    Set<Offer_Item__c> offerItems = new Set<Offer_Item__c>();
    List<Template_Item__c> templateItems = new List<Template_Item__c>();
    for (Id offerId : offerIds) {
      offerItems = offerIdOfferItemMap.get(offerId);
      templateItems = offerIdTemplateItemMap.get(offerId);
    }
    for (Offer_Item__c offerItem : offerItems) {
      for (Template_Item__c templateItem : templateItems) {
        if (offerItem.Receivable_Item__c == templateItem.Item_Name__c) {
          if (!offerItemTemplateItemMap.containsKey(offerItem)) {
            offerItemTemplateItemMap.put(
              offerItem,
              new List<Template_Item__c>()
            );
          }
          offerItemTemplateItemMap.get(offerItem).add(templateItem);
        }
      }
    }
    List<Offer_Payment_Plan_Item__c> offerPaymentPlanItems = new List<Offer_Payment_Plan_Item__c>();
    List<Offer_Payment_Plan_Line_Item__c> offerPaymentPlanLineItems = new List<Offer_Payment_Plan_Line_Item__c>();
    for (Offer_Item__c offerItem : offerItemTemplateItemMap.keySet()) {
      List<Template_Item__c> templateItemsList = new List<Template_Item__c>();
      templateItemsList = offerItemTemplateItemMap.get(offerItem);
      for (Template_Item__c templateItem : templateItemsList) {
        Offer_Payment_Plan_Item__c offerPaymentPlanItem = new Offer_Payment_Plan_Item__c();
        offerPaymentPlanItem.Days__c = templateItem.Days__c;
        // offerPaymentPlanItem.Amount__c = (offerItem.Amount__c * (templateItem.Percentage__c/100));
        Decimal amount =
          offerItem.Amount__c * (templateItem.Percentage__c / 100);
        offerPaymentPlanItem.Amount__c = amount.setScale(2);
        offerPaymentPlanItem.Offer__c = offerItem.Offer__c;
        offerPaymentPlanItem.Offer_Item__c = offerItem.Id;
        offerPaymentPlanItem.validation__c = true;
        // offerPaymentPlanItem.Amount_Excl_Tax__c = (offerItem.Amount_Excluding_Tax__c * (templateItem.Percentage__c/100));
        Decimal amountExclTax =
          offerItem.Amount_Excluding_Tax__c *
          (templateItem.Percentage__c / 100);
        offerPaymentPlanItem.Amount_Excl_Tax__c = amountExclTax.setScale(2);
        offerPaymentPlanItem.Unit__c = offerIdUnitMap.get(offerItem.Offer__c)
          .Id;
        // offerPaymentPlanItem.Tax_Amount__c = (offerItem.Tax_Value__c * (templateItem.Percentage__c/100));
        Decimal taxAmount =
          offerItem.Tax_Value__c * (templateItem.Percentage__c / 100);
        offerPaymentPlanItem.Tax_Amount__c = taxAmount.setScale(2);
        offerPaymentPlanItem.Tax_Percentage__c =
          (offerItem.Tax_Value__c / offerItem.Amount_Excluding_Tax__c) * 100;
        offerPaymentPlanItem.Percentage__c = (templateItem.Percentage__c);
        offerPaymentPlanItem.Name__c = templateItem.Payment_Item_Master__r.Name;
        offerPaymentPlanItem.Main_item__c = offerItem.main_item__c;
        offerPaymentPlanItem.Payment_Item_Master__c = templateItem.Payment_Item_Master__c;
        offerPaymentPlanItem.Display_Order__c = templateItem.Order__c;
        offerPaymentPlanItem.Milestone__c = templateItem.Milestone__c;
        offerPaymentPlanItem.Template_Item__c = templateItem.Id; 
        offerPaymentPlanItems.add(offerPaymentPlanItem);
        if (templateItem.Payment_Based_On__c == 'Milestone') {
          offerPaymentPlanItem.Tentative_Due_Date__c = milestoneDateMap.get(
            templateItem.Milestone__c
          );
        }
        if (templateItem.Payment_Based_On__c == 'Due Days') {
          offerPaymentPlanItem.Tentative_Due_Date__c = Date.today()
            .addDays(Integer.valueOf(templateItem.Days__c));
        }
        if (templateItem.Payment_Based_On__c == 'Due date') {
          offerPaymentPlanItem.Tentative_Due_Date__c = templateItem.Tentative_Due_Date__c;
        }
        if (templateItem.Payment_Based_On__c == 'Post Date Handover') {
          if ((offerIdUnitMap.get(offerItem.Offer__c).Handover_on__c) != null) {
            offerPaymentPlanItem.Tentative_Due_Date__c = offerIdUnitMap.get(
                offerItem.Offer__c
              )
              .Handover_on__c.addDays(Integer.valueOf(templateItem.Days__c));
          }
        }
        if (childTemplateItemMap.containsKey(templateItem.Id)) {
    for (Template_Item__c childTemplateItem : childTemplateItemMap.get(templateItem.Id)) {
        Offer_Payment_Plan_Line_Item__c offerPaymentPlanLineItem = new Offer_Payment_Plan_Line_Item__c();
        //offerPaymentPlanLineItem.Days__c = childTemplateItem.Days__c;
        //offerPaymentPlanLineItem.Amount__c = amount.setScale(2);
        offerPaymentPlanLineItem.Offer__c = offerItem.Offer__c;
        //offerPaymentPlanLineItem.Offer_Item__c = offerItem.Id;
        offerPaymentPlanLineItem.validation__c = true;
        offerPaymentPlanLineItem.Unit__c = offerIdUnitMap.get(offerItem.Offer__c).Id;
        offerPaymentPlanLineItem.Name__c = childTemplateItem.Payment_Item_Master__r.Name;
        //offerPaymentPlanLineItem.Main_item__c = offerItem.main_item__c;
        offerPaymentPlanLineItem.Payment_Item_Master__c = childTemplateItem.Payment_Item_Master__c;
        offerPaymentPlanLineItem.Display_Order__c = childTemplateItem.Order__c;
        offerPaymentPlanLineItem.Milestone__c = childTemplateItem.Milestone__c;
        //offerPaymentPlanLineItem.Template_Item__c = childTemplateItem.Id;
        offerPaymentPlanLineItem.Template_Item__c = templateItem.Id;
        //offerPaymentPlanLineItem.Parent_Offer_Payment_Plan_Item__c = 
        offerPaymentPlanLineItems.add(offerPaymentPlanLineItem);
        
        if (templateItem.Payment_Based_On__c == 'Milestone') {
            offerPaymentPlanLineItem.Tentative_Due_Date__c = milestoneDateMap.get(childTemplateItem.Milestone__c);
        }
        if (templateItem.Payment_Based_On__c == 'Due Days') {
            offerPaymentPlanLineItem.Tentative_Due_Date__c = Date.today().addDays(Integer.valueOf(childTemplateItem.Days__c));
        }
        if (templateItem.Payment_Based_On__c == 'Due date') {
            offerPaymentPlanLineItem.Tentative_Due_Date__c = childTemplateItem.Tentative_Due_Date__c;
        }
        //if (templateItem.Payment_Based_On__c == 'Post Date Handover') {
            //if (offerIdUnitMap.get(offerItem.Offer__c).Handover_on__c != null) {
                //offerPaymentPlanLineItem.Tentative_Due_Date__c = offerIdUnitMap.get(offerItem.Offer__c).Handover_on__c.addDays(Integer.valueOf(childTemplateItem.Days__c));
            //}
        //}
    }
}
  
      }
    }
    insert offerPaymentPlanItems;
    Map<Id, List<Offer_Payment_Plan_Item__c>> offerPaymentPlanItemMap = new Map<Id, List<Offer_Payment_Plan_Item__c>>();
    for (Offer_Payment_Plan_Item__c offerPaymentPlanItem : offerPaymentPlanItems) {
        if (offerPaymentPlanItemMap.containsKey(offerPaymentPlanItem.Template_Item__c)) {
            offerPaymentPlanItemMap.get(offerPaymentPlanItem.Template_Item__c).add(offerPaymentPlanItem);
        } else {
            offerPaymentPlanItemMap.put(offerPaymentPlanItem.Template_Item__c, new List<Offer_Payment_Plan_Item__c>{offerPaymentPlanItem});
        }
    }
    for (Offer_Payment_Plan_Line_Item__c offerPaymentPlanLineItem : offerPaymentPlanLineItems) {
        Id templateId = offerPaymentPlanLineItem.Template_Item__c;
        List<Offer_Payment_Plan_Item__c> offerPaymentPlanItemsList = offerPaymentPlanItemMap.get(templateId);
        if (offerPaymentPlanItemsList != null && !offerPaymentPlanItemsList.isEmpty()) {
            Offer_Payment_Plan_Item__c offerPaymentPlanItem = offerPaymentPlanItemsList[0];
            offerPaymentPlanLineItem.Parent_Offer_Payment_Plan_Item__c = offerPaymentPlanItem.Id;
        }
    }
    insert offerPaymentPlanLineItems;
  }

  public static void transferAdminFeeCreation(List<Id> offerId) {
    system.debug(
      'Inside offerGeneratePaymentPlanHelper.transferAdminFeeCreation'
    );
    List<Offer__c> offers = [
      SELECT Id, Post_Sale_Transaction__r.Admin_Fee__c, Unit__c
      FROM Offer__c
      WHERE ID IN :offerId
    ];
    List<Offer_Item__c> newOfferItems = new List<Offer_Item__c>();
    map<Id, Id> offerIdUnitIdmap = new Map<Id, Id>();
    for (Offer__c Offer : offers) {
      Offer_Item__c newOfferItem = new Offer_Item__c();
      newOfferItem.Amount_Excluding_Tax__c = Offer.Post_Sale_Transaction__r.Admin_Fee__c;
      newOfferItem.Due_On__c = System.Today();
      newOfferItem.Name__c = 'Transfer Admin Fee';
      newOfferItem.Receivable_Item__c = 'a0O8d000006JZUvEAO';
      newOfferItem.Offer__c = Offer.Id;
      newOfferItem.Amount__c = Offer.Post_Sale_Transaction__r.Admin_Fee__c;
      newOfferItems.add(newOfferItem);
      offerIdUnitIdmap.put(Offer.Id, Offer.Unit__c);
    }
    try {
      insert newOfferItems;
    } catch (Exception e) {
      system.debug('An exception has occured : ' + e.getMessage());
    }
    List<Offer_Payment_Plan_Item__c> offerPaymentPlanItems = new List<Offer_Payment_Plan_Item__c>();
    for (Offer_Item__c offerItem : newOfferItems) {
      Offer_Payment_Plan_Item__c offerPaymentPlanItem = new Offer_Payment_Plan_Item__c();
      offerPaymentPlanItem.Amount_Excl_Tax__c = offerItem.Amount_Excluding_Tax__c;
      offerPaymentPlanItem.Amount__c = offerItem.Amount__c;
      offerPaymentPlanItem.Name__c = 'Transfer Administration Fee';
      offerPaymentPlanItem.Offer_Item__c = offerItem.Id;
      offerPaymentPlanItem.Offer__c = offerItem.Offer__c;
      offerPaymentPlanItem.Payment_Item_Master__c = 'a0O8d000006JZUcEAO';
      offerPaymentPlanItem.Tentative_Due_Date__c = System.Today();
      offerPaymentPlanItem.Unit__c = offerIdUnitIdmap.get(offerItem.Offer__c);
      offerPaymentPlanItems.add(offerPaymentPlanItem);
    }
    try {
      insert offerPaymentPlanItems;
    } catch (Exception e) {
      system.debug('An exception has occured : ' + e.getMessage());
    }
  }
}