@isTest
private class ProjectUnitCountHandlerTest {

    @testSetup
    static void setup() {
        Company__c company = new Company__c(Name = 'Test Company');
        insert company;

        List<Project__c> projects = new List<Project__c>{
            new Project__c(Name = 'Project A', Company__c = company.Id),
            new Project__c(Name = 'Project B', Company__c = company.Id)
        };
        insert projects;

        List<Tower__c> blocks = new List<Tower__c>{
            new Tower__c(Name = 'Block A', Project__c = projects[0].Id),
            new Tower__c(Name = 'Block B', Project__c = projects[1].Id)
        };
        insert blocks;

        List<Floor__c> floors = new List<Floor__c>{
            new Floor__c(Blocks__c = blocks[0].Id),
            new Floor__c(Blocks__c = blocks[1].Id)
        };
        insert floors;
    }

    private static Id projectId(String name) {
        return [SELECT Id FROM Project__c WHERE Name = :name LIMIT 1].Id;
    }

    private static Id floorIdFor(String projectName) {
        return [SELECT Id FROM Floor__c WHERE Blocks__r.Project__r.Name = :projectName LIMIT 1].Id;
    }

    private static Decimal totalUnits(String projectName) {
        return [SELECT Total_Units__c FROM Project__c WHERE Id = :projectId(projectName)].Total_Units__c;
    }

    @isTest
    static void insertUpdateDeleteUndelete() {
        Id floorA = floorIdFor('Project A');
        Id floorB = floorIdFor('Project B');

        Test.startTest();

        // Insert 3 Units on Project A
        List<Unit__c> units = new List<Unit__c>{
            new Unit__c(Floor__c = floorA),
            new Unit__c(Floor__c = floorA),
            new Unit__c(Floor__c = floorA)
        };
        insert units;
        System.assertEquals(3, totalUnits('Project A'));

        // Move one Unit to Project B
        units[0].Floor__c = floorB;
        update units[0];
        System.assertEquals(2, totalUnits('Project A'));
        System.assertEquals(1, totalUnits('Project B'));

        // Remove Floor from one Unit
        units[1].Floor__c = null;
        update units[1];
        System.assertEquals(1, totalUnits('Project A'));

        // Bulk delete
        delete new List<Unit__c>{ units[0], units[2] };
        System.assertEquals(0, totalUnits('Project A'));
        System.assertEquals(0, totalUnits('Project B'));

        // Undelete
        undelete units[2];
        System.assertEquals(1, totalUnits('Project A'));

        Test.stopTest();
    }

    @isTest
    static void unrelatedUpdateDoesNotRecount() {
        Unit__c u = new Unit__c(Floor__c = floorIdFor('Project A'));
        insert u;

        Test.startTest();
        u.Description__c = 'No floor change';
        update u;
        Test.stopTest();

        System.assertEquals(1, totalUnits('Project A'));
    }

    @isTest
    static void recalculateHandlesEmptyInput() {
        ProjectUnitCountHandler.recalculate(null);
        ProjectUnitCountHandler.recalculate(new Set<Id>());

        // Explicit recalc on a Project with no Units sets 0
        ProjectUnitCountHandler.recalculate(new Set<Id>{ projectId('Project B') });
        System.assertEquals(0, totalUnits('Project B'));
    }
}
