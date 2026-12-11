// without sharing: the average must include every follow up task of the lead, whoever closes the last one
public without sharing class LeadResponseTimeService {

    private static final String SUBJECT_KEYWORD = 'Follow Up with Customer';

    // before insert / before update: capture when a lead follow up task is completed
    public static void stampClosedDateTime(List<Task> newTasks, Map<Id, Task> oldMap){
        for(Task t : newTasks){
            Boolean movedToCompleted = t.Status == 'Completed' && (oldMap == null || oldMap.get(t.Id).Status != 'Completed');
            if(movedToCompleted && isLeadFollowUp(t)){
                t.Task_Closed_Date_Time__c = System.now();
            }
        }
    }

    // after insert / update / delete / undelete: recalculate only the leads that are affected
    public static void handleAfter(List<Task> newTasks, Map<Id, Task> oldMap){
        Set<Id> leadIds = new Set<Id>();

        if(newTasks == null){ // delete
            for(Task t : oldMap.values()){
                if(isLeadFollowUp(t) && t.Status == 'Completed'){
                    leadIds.add(t.WhoId);
                }
            }
        } else {
            for(Task t : newTasks){
                Task oldTask = oldMap == null ? null : oldMap.get(t.Id);
                if(oldTask != null && t.Status == oldTask.Status && t.WhoId == oldTask.WhoId && t.Subject == oldTask.Subject){
                    continue;
                }
                if(isLeadFollowUp(t) && t.Status == 'Completed'){
                    leadIds.add(t.WhoId);
                }
                if(oldTask != null && isLeadFollowUp(oldTask) && oldTask.Status == 'Completed'){
                    leadIds.add(oldTask.WhoId);
                }
            }
        }

        recalculate(leadIds);
    }

    public static void recalculate(Set<Id> leadIds){
        if(leadIds.isEmpty()){
            return;
        }

        Map<Id, Lead> leads = new Map<Id, Lead>([SELECT Id, Average_Lead_Response_Time__c FROM Lead WHERE Id IN :leadIds AND IsConverted = false]);
        if(leads.isEmpty()){
            return;
        }

        Map<Id, Decimal> totalHours = new Map<Id, Decimal>();
        Map<Id, Integer> taskCount = new Map<Id, Integer>();
        String subjectFilter = '%' + SUBJECT_KEYWORD + '%';

        for(Task t : [SELECT WhoId, CreatedDate, CompletedDateTime, Task_Closed_Date_Time__c FROM Task
                      WHERE WhoId IN :leads.keySet() AND Subject LIKE :subjectFilter AND Status = 'Completed']){
            // tasks completed before this logic existed have only the standard CompletedDateTime
            Datetime closedAt = t.Task_Closed_Date_Time__c != null ? t.Task_Closed_Date_Time__c : t.CompletedDateTime;
            if(closedAt == null){
                continue;
            }
            Decimal hours = Decimal.valueOf(Math.max(0, closedAt.getTime() - t.CreatedDate.getTime())) / 3600000;
            totalHours.put(t.WhoId, (totalHours.containsKey(t.WhoId) ? totalHours.get(t.WhoId) : 0) + hours);
            taskCount.put(t.WhoId, (taskCount.containsKey(t.WhoId) ? taskCount.get(t.WhoId) : 0) + 1);
        }

        List<Lead> leadsToUpdate = new List<Lead>();
        for(Lead ld : leads.values()){
            Decimal average = taskCount.containsKey(ld.Id)
                ? (totalHours.get(ld.Id) / taskCount.get(ld.Id)).setScale(2, System.RoundingMode.HALF_UP)
                : null;
            if(average != ld.Average_Lead_Response_Time__c){
                leadsToUpdate.add(new Lead(Id = ld.Id, Average_Lead_Response_Time__c = average));
            }
        }

        // partial update: an invalid old lead must not stop the user from closing the task
        for(Database.SaveResult result : Database.update(leadsToUpdate, false)){
            if(!result.isSuccess()){
                System.debug(LoggingLevel.ERROR, 'Average response time not updated: ' + result.getErrors());
            }
        }
    }

    private static Boolean isLeadFollowUp(Task t){
        return t.WhoId != null
            && t.WhoId.getSObjectType() == Lead.SObjectType
            && t.Subject != null
            && t.Subject.containsIgnoreCase(SUBJECT_KEYWORD);
    }
}
