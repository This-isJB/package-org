/**
 * @module            : Real_Estate_Module
 * @description       : Wrapper class for creating offer or sales proposal
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : Unit Search
 * @last modified on  : 07-22-2024
 * @last modified by  : SREERAM.R
**/
  public class CreateOfferSalesProposalData {
    /**
     * @description enquiry id
     */
    @AuraEnabled
    public Id enqRecordId { get; set; }

    /**
     * @description enquiry record id
     */
    @AuraEnabled
    public String enquiry { get; set; }

        /**
     * @description enquiry record id
     */
    @AuraEnabled
    public String opportunity { get; set; }

    /**
     * @description selected units id
     */
    @AuraEnabled
    public List<Id> selectedIds { get; set; }

    /**
     * @description selected parking units id
     */
    @AuraEnabled
    public Map<String, List<String>> selectedUnitsParkingUnitsMap { get; set; }
  }