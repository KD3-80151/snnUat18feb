@isTest
private class LeadResponseTimeServiceTest {

    @isTest
    static void averagesCompletedFollowUpTasks(){
        Company__c comp = new Company__c(Name = 'Test Company');
        insert comp;
        Project__c proj = new Project__c(Name = 'Test Project', Company__c = comp.Id);
        insert proj;
        Lead ld = new Lead(LastName = 'Response Test', Company = 'Test', Phone = '9876543210', Project__c = proj.Id);
        insert ld;

        List<Task> tasks = new List<Task>{
            new Task(WhoId = ld.Id, Subject = 'Take Follow Up with Customer', Status = 'Open'),
            new Task(WhoId = ld.Id, Subject = 'Take First Follow Up with Customer - Within 4 Hours', Status = 'Open')
        };
        insert tasks;
        Test.setCreatedDate(tasks[0].Id, System.now().addHours(-5));
        Test.setCreatedDate(tasks[1].Id, System.now().addMinutes(-30));

        Test.startTest();
        tasks[0].Status = 'Completed';
        tasks[1].Status = 'Completed';
        update tasks;
        Test.stopTest();

        for(Task t : [SELECT Task_Closed_Date_Time__c FROM Task WHERE Id IN :tasks]){
            System.assertNotEquals(null, t.Task_Closed_Date_Time__c);
        }
        Decimal average = [SELECT Average_Lead_Response_Time__c FROM Lead WHERE Id = :ld.Id].Average_Lead_Response_Time__c;
        System.assert(Math.abs(average - 2.75) < 0.05, 'Expected about 2.75 hours but got ' + average);

        delete tasks;
        System.assertEquals(null, [SELECT Average_Lead_Response_Time__c FROM Lead WHERE Id = :ld.Id].Average_Lead_Response_Time__c);
    }
}
