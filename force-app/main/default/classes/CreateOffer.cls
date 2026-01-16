/**
 * @module            : Real_Estate_Module
 * @description       : Create Offer
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : Unit Search
 * @last modified on  : 07-22-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class CreateOffer {
  /**
   * @description get filter class
   * @return CreateOfferSalesProposalData returns filter class
   */
  @AuraEnabled(cacheable=true)
  public static CreateOfferSalesProposalData getFormData() {
    return new CreateOfferSalesProposalData();
  }

  /**
   * @description Method used to create offer
   * @param createOfferSalesProposalData createOfferSalesProposalData is the wrapper class to create sales proposal an offer
   * @return newOfferIds offer ids
   */
	@AuraEnabled
	public static List<String> createOfferWithSelectedUnits(
    	CreateOfferSalesProposalData createOfferSalesProposalData
	) {
    	List<String> newOfferIds = new List<String>();
    	try {

        	License_Expiry_Control__mdt licenseConfig = [
            	SELECT License_Expiry_Date__c
            	FROM License_Expiry_Control__mdt
            	WHERE DeveloperName = 'License_Expiry_Date_Value'
            	LIMIT 1
        	];

        	if (licenseConfig == null || licenseConfig.pfxisvs__License_Expiry_Date__c == null) {
            	throw new AuraHandledException('License configuration is missing or invalid.');
        	}
        	if (licenseConfig.pfxisvs__License_Expiry_Date__c < Date.today()) {
            	throw new AuraHandledException('License has expired. Please contact admin.');
        	}

        	List<Offer__c> offers = new List<Offer__c>();
        	offers = newOffer(createOfferSalesProposalData);
        	if (offers != null && offers.size() > 0) {
            	insert offers;
        	}

        	List<Units__c> parkingUnits = new List<Units__c>();
        	if (offers != null && offers.size() > 0) {
            	if (
                	updateParkingUnits(offers, createOfferSalesProposalData).parkingUnits != null &&
                	updateParkingUnits(offers, createOfferSalesProposalData).parkingUnits.size() > 0
            	) {
                	parkingUnits = updateParkingUnits(
                    	offers,
                    	createOfferSalesProposalData
                	).parkingUnits;
            	}
            	newOfferIds = updateParkingUnits(offers, createOfferSalesProposalData)
            	    .newOfferIds;
        	}

        	List<Offer__c> offerForUpdate = new List<Offer__c>();
        	if (parkingUnits != null & parkingUnits.size() > 0) {
            	update parkingUnits;
        	}
        	offerForUpdate = updateOffer(offers);
        	if (offerForUpdate != null & offerForUpdate.size() > 0) {
            	update offerForUpdate;
        	}
    	} catch (Exception e) {
        	throw e;
    	}
    	return newOfferIds;
	}


  /**
   * @description
   * @param createOfferSalesProposalData createOfferSalesProposalData is the wrapper class to create sales proposal an offer
   * @return newOffers
   */
  private static List<Offer__c> newOffer(
    CreateOfferSalesProposalData createOfferSalesProposalData
  ) {
    Country__c country = [
      SELECT id
      FROM Country__c
      WITH USER_MODE
      LIMIT 1
    ];
    List<Offer__c> newOffers = new List<Offer__c>();

    if (createOfferSalesProposalData.enqRecordId != null) {
      Enquiry__c enquiry = [
        SELECT
          Id,
          Account__c,
          Stage__c,
          Contact__c,
          Contact__r.Email,
          Customer_Type__c
        FROM Enquiry__c
        WHERE Id = :createOfferSalesProposalData.enqRecordId
        WITH SECURITY_ENFORCED
      ];

      for (Units__c unit : [
        SELECT Id, Name, Unit_Price__c, Tax_Code__c, Default_Payment_Plan__c,Project__r.Id,Properties__r.Id,Payment_Plan_Filter__c
        FROM Units__c
        WHERE Id IN :createOfferSalesProposalData.selectedIds
        WITH SECURITY_ENFORCED
      ]) {
        Offer__c newOffer = new Offer__c();
        newOffer.Unit__c = unit.Id;
        newOffer.Enquiry__c = enquiry.Id;
        newOffer.Account__c = enquiry.Account__c;
        newOffer.Contact__c = enquiry.Contact__c;
        newOffer.Tax_Code__c = unit.Tax_Code__c;
        newOffer.Country__c = country.Id;
        newOffer.Payment_Plan_Template__c = unit.Default_Payment_Plan__c;
        newOffer.Customer_Type__c = enquiry.Customer_Type__c;
        newOffer.Valid_from__c = Date.today();
        newOffer.pfxisvs__Payment_Plan_Filter__c = unit.Payment_Plan_Filter__c;
        if (newOffer.Valid_from__c != null) {
          newOffer.Valid_to__c = newOffer.Valid_from__c.addDays(7);
        }
        newOffers.add(newOffer);
      }
      enquiry.Stage__c = 'Offer';
      update enquiry;
    }

    if (createOfferSalesProposalData.opportunity != null) {
      Opportunity opp = [
        SELECT Id, AccountId , Customer_Type__c
        FROM Opportunity
        WHERE Id = :createOfferSalesProposalData.opportunity
        WITH SECURITY_ENFORCED
      ];

      for (Units__c unit : [
        SELECT Id, Name, Unit_Price__c, Tax_Code__c, Default_Payment_Plan__c,Project__r.Id,Properties__r.Id
        FROM Units__c
        WHERE Id IN :createOfferSalesProposalData.selectedIds
        WITH SECURITY_ENFORCED
      ]) {
        Offer__c newOffer = new Offer__c();
        newOffer.Unit__c = unit.Id;
        newOffer.Opportunity__c = createOfferSalesProposalData.opportunity;
        newOffer.Account__c = opp.AccountId;
        newOffer.Tax_Code__c = unit.Tax_Code__c;
        newOffer.Country__c = country.Id;
        newOffer.Payment_Plan_Template__c = unit.Default_Payment_Plan__c;
        newOffer.Customer_Type__c = opp.Customer_Type__c;
        newOffer.Valid_from__c = Date.today();
        if (newOffer.Valid_from__c != null) {
          newOffer.Valid_to__c = newOffer.Valid_from__c.addDays(7);
        }
        if(unit.Project__r.Id != null){
		  	newOffer.Project__c = unit.Project__r.Id;           
         }
        if(unit.Project__r.Id != null){
        	newOffer.Properties__c = unit.Properties__r.Id;              
         } 
        newOffers.add(newOffer);
      }
    }

    return newOffers;
  }

  /**
   * @description
   * @param offers
   * @param createOfferSalesProposalData
   * @return UpdateParkingUnitsResult
   */
  private static UpdateParkingUnitsResult updateParkingUnits(
    List<Offer__c> offers,
    CreateOfferSalesProposalData createOfferSalesProposalData
  ) {
    List<Units__c> parkingUnits = new List<Units__c>();
    List<String> newOfferIds = new List<String>();

    for (Offer__c offerCreated : offers) {
      String offerId = offerCreated.Id;
      String unitId = offerCreated.Unit__c;
      newOfferIds.add(offerId);

      List<String> parkingUnitsIds = new List<String>();
      if (
        createOfferSalesProposalData.selectedUnitsParkingUnitsMap != null &&
        createOfferSalesProposalData.selectedUnitsParkingUnitsMap.size() > 0
      ) {
        parkingUnitsIds = createOfferSalesProposalData.selectedUnitsParkingUnitsMap.get(
          unitId
        );
      }

      if (parkingUnitsIds != null && parkingUnitsIds.size() > 0) {
        for (String id : parkingUnitsIds) {
          Units__c parkingUnit = new Units__c();
          parkingUnit.Id = id;
          parkingUnit.Parent_Unit__c = offerCreated.Unit__c;
          parkingUnit.Status__c = 'Under Offer';
          parkingUnits.add(parkingUnit);
        }
      }
    }

    return new UpdateParkingUnitsResult(parkingUnits, newOfferIds);
  }

  /**
   * @description
   * @param offers
   * @return offerForUpdate
   */
  private static List<Offer__c> updateOffer(List<Offer__c> offers) {
    Set<Id> parentUnits = new Set<Id>();
    for (Offer__c offer : offers) {
      parentUnits.add(offer.Unit__c);
    }
    List<Units__c> relatedParkingUnitsList = [
      SELECT Id, Unit_Price__c, Parent_Unit__c
      FROM Units__c
      WHERE Parent_Unit__c IN :parentUnits
      WITH USER_MODE
    ];
    Map<Id, List<Units__c>> parentUnitParkingUnitsMap = new Map<Id, List<Units__c>>();
    if (relatedParkingUnitsList != null & relatedParkingUnitsList.size() > 0) {
      for (Units__c unit : relatedParkingUnitsList) {
        if (!parentUnitParkingUnitsMap.containsKey(unit.Parent_Unit__c)) {
          parentUnitParkingUnitsMap.put(
            unit.Parent_Unit__c,
            new List<Units__c>()
          );
        }
        parentUnitParkingUnitsMap.get(unit.Parent_Unit__c).add(unit);
      }
    }
    List<Offer__c> offerForUpdate = new List<Offer__c>();
    for (Offer__c offer : offers) {
      Decimal parkingUnitAmount = 0;
      List<Units__c> relatedParkingUnits = new List<Units__c>();
      if (
        parentUnitParkingUnitsMap.get(offer.Unit__c) != null &&
        parentUnitParkingUnitsMap.get(offer.Unit__c).size() > 0
      ) {
        relatedParkingUnits = parentUnitParkingUnitsMap.get(offer.Unit__c);
      }
      if (relatedParkingUnits != null && relatedParkingUnits.size() > 0) {
        for (Units__c parkUnt : relatedParkingUnits) {
          parkingUnitAmount += parkUnt.Unit_Price__c;
        }
      }
      Offer__c newOffer = new Offer__c();
      newOffer.Id = offer.Id;
      newOffer.Total_Parking_Units_Price_Excluding_Tax__c = parkingUnitAmount;
      offerForUpdate.add(newOffer);
    }
    return offerForUpdate;
  }
}