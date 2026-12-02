trigger TriggerOnUnit on Unit__c (before insert, before update, after insert, after update, after delete, after undelete) {
    
    // DocumentCreationHandler dCH = new DocumentCreationHandler();
   
//    if(Trigger.isAfter && Trigger.isInsert) {
//        dCH.CreateDocuments(Trigger.new);
//    }
   if(Trigger.isBefore && Trigger.isUpdate){
      // UnitTriggerHandler.preventEditsOnSoldUnits(Trigger.new, Trigger.oldMap);
   }

   // Maintain Project__c.Total_Units__c (Unit -> Floor -> Block -> Project)
   if(Trigger.isAfter){
      ProjectUnitCountHandler.handle(Trigger.new, Trigger.oldMap, Trigger.operationType);
   }

}
