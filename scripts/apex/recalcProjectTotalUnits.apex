// Recalculate Project__c.Total_Units__c for legacy data.
// Path: Unit__c.Floor__c -> Floor__c.Blocks__c (Tower__c / Block) -> Tower__c.Project__c
Map<Id, Integer> unitCountByProject = new Map<Id, Integer>();
for (AggregateResult ar : [
    SELECT Floor__r.Blocks__r.Project__c projId, COUNT(Id) cnt
    FROM Unit__c
    WHERE Floor__r.Blocks__r.Project__c != null
    GROUP BY Floor__r.Blocks__r.Project__c
]) {
    unitCountByProject.put((Id) ar.get('projId'), (Integer) ar.get('cnt'));
}

List<Project__c> toUpdate = new List<Project__c>();
for (Project__c p : [SELECT Id, Total_Units__c FROM Project__c]) {
    Integer cnt = unitCountByProject.containsKey(p.Id) ? unitCountByProject.get(p.Id) : 0;
    if (p.Total_Units__c == null || p.Total_Units__c != cnt) {
        p.Total_Units__c = cnt;
        toUpdate.add(p);
    }
}

Integer ok = 0;
List<Database.SaveResult> results = Database.update(toUpdate, false);
for (Integer i = 0; i < results.size(); i++) {
    if (results[i].isSuccess()) {
        ok++;
    } else {
        System.debug(LoggingLevel.ERROR, 'Failed ' + toUpdate[i].Id + ': ' + results[i].getErrors());
    }
}
System.debug('Projects needing update: ' + toUpdate.size() + ' | Updated OK: ' + ok);
