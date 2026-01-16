global class offerCancellationSchedule implements Schedulable {

    global void execute(SchedulableContext sc) {
        List<Offer__c> offers = [SELECT Id,Unit__c FROM Offer__c WHERE Valid_to__c = TODAY AND Convert_to_Unit_Sale__c != 'Yes'];
        Set<Id> offersExpiredIds = new Set<Id>();
        Set<Id> unitIds = new Set<Id>();
        if(offers != null && offers.size() > 0){
            for(Offer__c varOffer : offers){
                offersExpiredIds.add(varOffer.Id);
                unitIds.add(varOffer.Unit__c);
            }
            List<Units__c> unitList = [SELECT Id FROM Units__c WHERE Id IN :unitIds OR Parent_Unit__c IN :unitIds];
            Set<Id> offerdUnitsIds = new Set<Id>();
            for(Units__c unit : unitList){
                offerdUnitsIds.add(unit.Id);
            }
            List<Offer__c> deactivatedOffers = new List<Offer__c>();
            List<Units__c> units = new List<Units__c>();
            for(Id offerId : offersExpiredIds){
                Offer__c offer = new Offer__c();
                offer.Id = offerId;
                offer.Status__c = 'Inactive';
                deactivatedOffers.add(offer);
            }
            for(Id unitId : offerdUnitsIds){
                Units__c unit = new Units__c();
                unit.Id = unitId;
                unit.Status__c = 'Available';
                units.add(unit);
            }
            SavePoint sp =  Database.setSavePoint();
            try{
                Update deactivatedOffers;
                Update units;
            } catch(Exception e){
                Database.rollback(sp);
                throw e;
            }
        }
    }

}