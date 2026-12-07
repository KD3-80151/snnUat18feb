@isTest
private class OpportunitySalesTeamSharingTest {

    private static User makeUser(String alias) {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        String uniq = alias + System.currentTimeMillis() + Crypto.getRandomInteger();
        return new User(
            ProfileId = p.Id, Alias = alias, LastName = 'Test ' + alias,
            Email = alias + '@example.com', Username = uniq + '@snn.test',
            TimeZoneSidKey = 'Asia/Kolkata', LocaleSidKey = 'en_IN',
            EmailEncodingKey = 'UTF-8', LanguageLocaleKey = 'en_US'
        );
    }

    @testSetup
    static void setup() {
        User salesExec = makeUser('sexec');
        User crm1      = makeUser('crm1');
        User crm2      = makeUser('crm2');
        User salesExec2 = makeUser('sexec2');
        insert new List<User>{ salesExec, crm1, crm2, salesExec2 };
    }

    private static Map<String, User> users() {
        Map<String, User> m = new Map<String, User>();
        for (User u : [SELECT Id, Alias FROM User WHERE Alias IN ('sexec','crm1','crm2','sexec2') AND Username LIKE '%@snn.test']) {
            m.put(u.Alias, u);
        }
        return m;
    }

    private static List<OpportunityShare> manualShares(Id oppId, Id userId) {
        return [SELECT Id, OpportunityAccessLevel FROM OpportunityShare
                WHERE OpportunityId = :oppId AND UserOrGroupId = :userId AND RowCause = 'Manual'];
    }

    private static Opportunity newOpp(Id ownerId, Id memberId) {
        Account acc = new Account(Name = 'Share Test Acc');
        insert acc;
        Opportunity opp = new Opportunity(
            Name = 'Share Test Opp', StageName = 'Prospecting', CloseDate = Date.today(),
            AccountId = acc.Id, OwnerId = ownerId, Sales_Team_Member__c = memberId
        );
        insert opp;
        return opp;
    }

    @isTest
    static void ownerIsMember_noShare() {
        Map<String, User> u = users();
        Opportunity opp = newOpp(u.get('sexec').Id, u.get('sexec').Id);
        System.assertEquals(0, manualShares(opp.Id, u.get('sexec').Id).size(), 'Owner must not get a share');
    }

    @isTest
    static void assignToCrm_memberGetsRead() {
        Map<String, User> u = users();
        Opportunity opp = newOpp(u.get('sexec').Id, u.get('sexec').Id);

        Test.startTest();
        update new Opportunity(Id = opp.Id, OwnerId = u.get('crm1').Id);
        Test.stopTest();

        List<OpportunityShare> s = manualShares(opp.Id, u.get('sexec').Id);
        System.assertEquals(1, s.size(), 'Sales Team Member must get a share after Assign to CRM');
        System.assertEquals('Read', s[0].OpportunityAccessLevel);
    }

    @isTest
    static void crmToCrm_shareRecreated() {
        Map<String, User> u = users();
        Opportunity opp = newOpp(u.get('crm1').Id, u.get('sexec').Id);

        Test.startTest();
        update new Opportunity(Id = opp.Id, OwnerId = u.get('crm2').Id); // owner change wipes Manual shares
        Test.stopTest();

        System.assertEquals(1, manualShares(opp.Id, u.get('sexec').Id).size(), 'Share must survive CRM -> CRM owner change');
    }

    @isTest
    static void memberChanged_oldRemovedNewShared() {
        Map<String, User> u = users();
        Opportunity opp = newOpp(u.get('crm1').Id, u.get('sexec').Id);
        System.assertEquals(1, manualShares(opp.Id, u.get('sexec').Id).size());

        Test.startTest();
        update new Opportunity(Id = opp.Id, Sales_Team_Member__c = u.get('sexec2').Id);
        Test.stopTest();

        System.assertEquals(0, manualShares(opp.Id, u.get('sexec').Id).size(), 'Old member share removed');
        System.assertEquals(1, manualShares(opp.Id, u.get('sexec2').Id).size(), 'New member shared');
    }

    @isTest
    static void legacyBatch_backfills() {
        Map<String, User> u = users();
        Opportunity opp = newOpp(u.get('crm1').Id, u.get('sexec').Id);
        // Simulate a legacy record with no share
        delete [SELECT Id FROM OpportunityShare WHERE OpportunityId = :opp.Id AND RowCause = 'Manual'];
        System.assertEquals(0, manualShares(opp.Id, u.get('sexec').Id).size());

        Test.startTest();
        Database.executeBatch(new OpportunitySalesTeamShareBatch(), 200);
        Test.stopTest();

        System.assertEquals(1, manualShares(opp.Id, u.get('sexec').Id).size(), 'Batch must create the share');
    }
}
