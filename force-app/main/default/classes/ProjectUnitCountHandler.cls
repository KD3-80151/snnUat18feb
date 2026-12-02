/**
 * Maintains Project__c.Total_Units__c.
 * Hierarchy: Unit__c.Floor__c -> Floor__c.Blocks__c (Tower__c / Block) -> Tower__c.Project__c
 * Called from TriggerOnUnit on after insert / update / delete / undelete.
 */
public without sharing class ProjectUnitCountHandler {

    public static void handle(List<Unit__c> newList, Map<Id, Unit__c> oldMap, System.TriggerOperation op) {
        Set<Id> floorIds = new Set<Id>();

        switch on op {
            when AFTER_INSERT, AFTER_UNDELETE {
                for (Unit__c u : newList) {
                    addIfNotNull(floorIds, u.Floor__c);
                }
            }
            when AFTER_UPDATE {
                for (Unit__c u : newList) {
                    Unit__c oldU = oldMap.get(u.Id);
                    if (u.Floor__c != oldU.Floor__c) {
                        addIfNotNull(floorIds, u.Floor__c);
                        addIfNotNull(floorIds, oldU.Floor__c);
                    }
                }
            }
            when AFTER_DELETE {
                for (Unit__c u : oldMap.values()) {
                    addIfNotNull(floorIds, u.Floor__c);
                }
            }
        }

        if (floorIds.isEmpty()) {
            return;
        }

        Set<Id> projectIds = new Set<Id>();
        for (Floor__c f : [SELECT Blocks__r.Project__c FROM Floor__c WHERE Id IN :floorIds]) {
            addIfNotNull(projectIds, f.Blocks__r?.Project__c);
        }
        recalculate(projectIds);
    }

    /** Recounts Units for the given Projects and updates Total_Units__c where it differs. */
    public static void recalculate(Set<Id> projectIds) {
        if (projectIds == null || projectIds.isEmpty()) {
            return;
        }

        Map<Id, Integer> countByProject = new Map<Id, Integer>();
        for (AggregateResult ar : [
            SELECT Floor__r.Blocks__r.Project__c projId, COUNT(Id) cnt
            FROM Unit__c
            WHERE Floor__r.Blocks__r.Project__c IN :projectIds
            GROUP BY Floor__r.Blocks__r.Project__c
        ]) {
            countByProject.put((Id) ar.get('projId'), (Integer) ar.get('cnt'));
        }

        List<Project__c> toUpdate = new List<Project__c>();
        for (Project__c p : [SELECT Id, Total_Units__c FROM Project__c WHERE Id IN :projectIds]) {
            Integer cnt = countByProject.containsKey(p.Id) ? countByProject.get(p.Id) : 0;
            if (p.Total_Units__c == null || p.Total_Units__c != cnt) {
                toUpdate.add(new Project__c(Id = p.Id, Total_Units__c = cnt));
            }
        }
        if (!toUpdate.isEmpty()) {
            update toUpdate;
        }
    }

    private static void addIfNotNull(Set<Id> ids, Id value) {
        if (value != null) {
            ids.add(value);
        }
    }
}
