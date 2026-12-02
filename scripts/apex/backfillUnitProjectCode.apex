// Backfill Unit__c.Project_Code__c from Floor__c -> Blocks__c (Block) -> Project__c.
// Safe to re-run: only Units whose Project_Code__c differs from the Floor's Project are updated.
// Updates at most MAX_UPDATES per run (DML limit is 10,000 rows) - re-run until "Remaining: 0".
Integer MAX_UPDATES = 9000;

List<Unit__c> toUpdate = new List<Unit__c>();
Integer remaining = 0;
for (Unit__c u : [
    SELECT Id, Project_Code__c, Floor__r.Blocks__r.Project__c
    FROM Unit__c
    WHERE Floor__r.Blocks__r.Project__c != null
]) {
    Id floorProject = u.Floor__r.Blocks__r.Project__c;
    if (u.Project_Code__c != floorProject) {
        if (toUpdate.size() < MAX_UPDATES) {
            toUpdate.add(new Unit__c(Id = u.Id, Project_Code__c = floorProject));
        } else {
            remaining++;
        }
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
System.debug('Attempted: ' + toUpdate.size() + ' | Updated OK: ' + ok + ' | Remaining: ' + remaining);
