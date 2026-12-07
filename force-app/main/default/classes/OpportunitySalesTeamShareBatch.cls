/**
 * One-time backfill for legacy Opportunities: gives the Sales Team Member a Read
 * Manual share on every Opportunity they do not own. Safe to re-run (an existing
 * share is not duplicated).
 *
 * Run from Anonymous Apex:
 *   Database.executeBatch(new OpportunitySalesTeamShareBatch(), 200);
 */
public without sharing class OpportunitySalesTeamShareBatch
        implements Database.Batchable<SObject>, Database.Stateful {

    public Integer shared = 0;
    public Integer failed = 0;

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, OwnerId, Sales_Team_Member__c
            FROM Opportunity
            WHERE Sales_Team_Member__c != null
        ]);
    }

    public void execute(Database.BatchableContext bc, List<Opportunity> scope) {
        for (Database.SaveResult r : OpportunitySalesTeamSharing.createShares(scope)) {
            if (r.isSuccess()) { shared++; } else { failed++; }
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.debug(LoggingLevel.INFO, 'OpportunitySalesTeamShareBatch done. Shared: ' + shared + ', Failed: ' + failed);
    }
}
