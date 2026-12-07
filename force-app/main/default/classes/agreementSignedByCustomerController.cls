public without Sharing  class agreementSignedByCustomerController {
    // Returns the existing Agreement Date of the Opportunity related to the Task (null if not set)
    @AuraEnabled
    public static Date getAgreementDate(String taskId){
        if(String.isBlank(taskId)){
            return null;
        }
        List<Task> tasks = [SELECT Id, WhatId FROM Task WHERE Id = :taskId LIMIT 1];
        if(tasks.isEmpty() || tasks[0].WhatId == null){
            return null;
        }
        List<Opportunity> opps = [SELECT Id, Agreement_Date__c FROM Opportunity WHERE Id = :tasks[0].WhatId LIMIT 1];
        return opps.isEmpty() ? null : opps[0].Agreement_Date__c;
    }

    @AuraEnabled
    public static String updateRelOppAndCompleteTask(String taskId, Date agreementDate){
        if(taskId == null){
            return 'Task Id is absent';
        }
        if(agreementDate == null){
            return 'Agreement Date is required';
        }
        try{
            Task task = [SELECT Id, WhatId, Status FROM Task WHERE Id =: taskId LIMIT 1];
            if(task != null){
                Opportunity opp = [SELECT Id, StageName, Agreement_Signed_By_Customer__c, Agreement_Date__c FROM Opportunity WHERE Id =: task.WhatId LIMIT 1];
                if(opp != null){
                    opp.StageName = 'Agreement Signed';
                    opp.Agreement_Signed_By_Customer__c = true;
                    opp.Agreement_Date__c = agreementDate;
                    update opp;
                }
                task.Status = 'Completed';
                update task;
            }
            return 'Success';
        }catch(Exception e){
            System.debug('Error ---> '+e.getMessage()+' @ Line '+e.getLineNumber());
            return 'Error';
        }
    }
}