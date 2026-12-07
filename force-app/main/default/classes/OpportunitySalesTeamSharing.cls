/**
 * Gives the Opportunity's Sales Team Member (Sales_Team_Member__c) READ access
 * through a Manual OpportunityShare whenever they are not the owner.
 *
 * Why: OWD on Opportunity is Private and Sales_Team_Member__c is only a lookup,
 * so once the Opportunity is moved to a CRM owner ("Assign to CRM") the Sales
 * Executive loses visibility. Salesforce deletes Manual shares on every owner
 * change, so the share is re-created on every owner change here.
 *
 * A share only ADDS access - it never lowers what a user already has. To stop a
 * Sales Executive editing CRM-owned Opportunities on Accounts they own, set the
 * Sales Executive role's "Opportunity Access" to View (Setup > Roles).
 *
 * Legacy records: run OpportunitySalesTeamShareBatch once.
 */
public without sharing class OpportunitySalesTeamSharing {

    public static final String ACCESS_LEVEL = 'Read';
    public static final String ROW_CAUSE    = 'Manual';

    /** After insert / after update entry point. oldMap is null on insert. */
    public static void handle(List<Opportunity> newList, Map<Id, Opportunity> oldMap) {
        List<Opportunity> toShare = new List<Opportunity>();
        Map<Id, Id> oldMemberByOppId = new Map<Id, Id>();

        for (Opportunity opp : newList) {
            Opportunity oldOpp = (oldMap != null) ? oldMap.get(opp.Id) : null;
            Boolean ownerChanged  = oldOpp != null && opp.OwnerId != oldOpp.OwnerId;
            Boolean memberChanged = oldOpp == null || opp.Sales_Team_Member__c != oldOpp.Sales_Team_Member__c;

            if (oldOpp == null || ownerChanged || memberChanged) {
                toShare.add(opp);
            }
            // Previous Sales Team Member replaced: remove their Manual share
            if (oldOpp != null && memberChanged
                && oldOpp.Sales_Team_Member__c != null
                && oldOpp.Sales_Team_Member__c != opp.OwnerId) {
                oldMemberByOppId.put(opp.Id, oldOpp.Sales_Team_Member__c);
            }
        }

        removeShares(oldMemberByOppId);
        createShares(toShare);
    }

    /** Creates a Read Manual share for each Opportunity's Sales Team Member (skips owner / blank). */
    public static List<Database.SaveResult> createShares(List<Opportunity> opps) {
        List<OpportunityShare> shares = new List<OpportunityShare>();
        for (Opportunity opp : opps) {
            if (opp.Sales_Team_Member__c != null && opp.Sales_Team_Member__c != opp.OwnerId) {
                shares.add(new OpportunityShare(
                    OpportunityId          = opp.Id,
                    UserOrGroupId          = opp.Sales_Team_Member__c,
                    OpportunityAccessLevel = ACCESS_LEVEL,
                    RowCause               = ROW_CAUSE
                ));
            }
        }
        if (shares.isEmpty()) {
            return new List<Database.SaveResult>();
        }
        // allOrNone = false: an inactive user must never block the Opportunity save
        List<Database.SaveResult> results = Database.insert(shares, false);
        for (Integer i = 0; i < results.size(); i++) {
            if (!results[i].isSuccess()) {
                System.debug(LoggingLevel.ERROR, 'OpportunitySalesTeamSharing: share failed for Opportunity '
                    + shares[i].OpportunityId + ' / user ' + shares[i].UserOrGroupId + ': '
                    + results[i].getErrors()[0].getMessage());
            }
        }
        return results;
    }

    private static void removeShares(Map<Id, Id> oldMemberByOppId) {
        if (oldMemberByOppId.isEmpty()) {
            return;
        }
        List<OpportunityShare> toDelete = new List<OpportunityShare>();
        for (OpportunityShare s : [
            SELECT Id, OpportunityId, UserOrGroupId
            FROM OpportunityShare
            WHERE OpportunityId IN :oldMemberByOppId.keySet()
              AND UserOrGroupId IN :oldMemberByOppId.values()
              AND RowCause = :ROW_CAUSE
        ]) {
            if (oldMemberByOppId.get(s.OpportunityId) == s.UserOrGroupId) {
                toDelete.add(s);
            }
        }
        if (!toDelete.isEmpty()) {
            Database.delete(toDelete, false);
        }
    }
}
