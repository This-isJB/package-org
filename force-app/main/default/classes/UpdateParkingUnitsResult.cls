/**
 * @module            : Real_Estate_Module
 * @description       : Wrapper class for unit search create offer class
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : Unit Search
 * @last modified on  : 05-29-2024
 * @last modified by  : SREERAM.R
**/
public class UpdateParkingUnitsResult {
      /**
   * @description
   */
    public List<Units__c> parkingUnits { get; set; }

      /**
   * @description
   */
    public List<String> newOfferIds { get; set; }

      /**
   * @description
   * @param parkingUnits
   * @param newOfferIds
   */
    public UpdateParkingUnitsResult(List<Units__c> parkingUnits, List<String> newOfferIds) {
        this.parkingUnits = parkingUnits;
        this.newOfferIds = newOfferIds;
    }
}