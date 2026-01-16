/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : 
 * @last modified on   : 05-18-2024
 * @last modified by   : SREERAM.R
 * @last modification  : 
**/
public interface TriggerHandler {
  void beforeInsert(List<SObject> newRecords);

  void beforeUpdate(
    List<SObject> oldRecords,
    List<SObject> newRecords,
    Map<ID, SObject> oldRecordMap,
    Map<ID, SObject> newRecordMap
  );

  void beforeDelete(List<SObject> oldRecords, Map<ID, SObject> oldRecordMap);

  void afterInsert(List<SObject> newRecords, Map<ID, SObject> newRecordMap);

  void afterUpdate(
    List<SObject> oldRecords,
    List<SObject> newRecords,
    Map<ID, SObject> oldRecordMap,
    Map<ID, SObject> newRecordMap
  );

  void afterDelete(List<SObject> oldRecords, Map<ID, SObject> oldRecordMap);

  void afterUndelete(List<SObject> newRecords, Map<ID, SObject> newRecordMap);
}