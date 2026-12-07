trigger TriggerOnOpportunity on Opportunity (before insert,before update,after insert,after update) {
    
    DocumentCreationHandler dCH = new DocumentCreationHandler();

    if (Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)) {
        // Next Action = Not Interested -> Closed Lost
        opportunityTriggerHandler.closeLostWhenNotInterested(Trigger.new, Trigger.oldMap);
    }

    if(Trigger.isAfter && Trigger.isInsert) {
        
        // dCH.CreateDocuments(Trigger.new);
        opportunityTriggerHandler.afterInsert(Trigger.new);
        // Sales Team Member gets Read access when not the owner
        OpportunitySalesTeamSharing.handle(Trigger.new, null);
    }
    
    
    if (Trigger.isAfter && Trigger.isUpdate) {
        OpportunityTriggerHandler.afterUpdate(Trigger.new, Trigger.oldMap);
        OpportunityTriggerHandler.deleteRelatedRecords(Trigger.new, Trigger.oldMap);
        opportunityTriggerHandler.deleteRelatedRecordsOnSalesRejection(Trigger.new, Trigger.oldMap);
        opportunityTriggerHandler.finalizeCostSheetOnApproval(Trigger.new, Trigger.oldMap);
        // Re-create Sales Team Member Read share (owner change deletes Manual shares)
        OpportunitySalesTeamSharing.handle(Trigger.new, Trigger.oldMap);
    }
    
}