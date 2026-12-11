trigger TriggerOnTask on Task (before insert, before update, after insert, after update, after delete, after undelete) {

    if(Trigger.isBefore && Trigger.isUpdate){
        TaskTriggerHandler.handleActivitiesBeforeAnyUpdate(Trigger.NEW, Trigger.OldMap);
    }

    // must run after the completed-task check above, which would treat the stamp as an edit
    if(Trigger.isBefore){
        LeadResponseTimeService.stampClosedDateTime(Trigger.new, Trigger.oldMap);
    }

    if(Trigger.isAfter){
        LeadResponseTimeService.handleAfter(Trigger.new, Trigger.oldMap);
    }

    //for platform event
    if (Trigger.isAfter) {
        if (Trigger.isInsert || Trigger.isUpdate || Trigger.isDelete) {
            System.debug('trigger is fired for Task--');
            TaskTriggerHandler.processTaskEvents(Trigger.new, Trigger.old, Trigger.isInsert, Trigger.isUpdate, Trigger.isDelete);
             System.debug('again trigger is fired for Task--');
        }

        if (Trigger.isInsert || Trigger.isUpdate) {
            TaskTriggerHandler.authorizeCancellationAndTransferUnitBypass(Trigger.new, Trigger.oldMap);
            TaskTriggerHandler.createUnitTransferNotes(Trigger.new, Trigger.oldMap);
        }
    }
}