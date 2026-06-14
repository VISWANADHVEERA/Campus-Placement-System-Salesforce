trigger ApplicationTrigger on Application_c__c (after update) {
    Set<Id> placedStudentIds = new Set<Id>();

    // 1. Identify which applications were just marked as "Offered"
    for (Application_c__c app : Trigger.new) {
        Application_c__c oldApp = Trigger.oldMap.get(app.Id);
        
        // Check if status changed to 'Offered'
        if (app.Status__c == 'Offered' && oldApp.Status__c != 'Offered') {
            placedStudentIds.add(app.Student__c);
        }
    }

    // 2. If we have placed students, find all their OTHER pending applications
    if (!placedStudentIds.isEmpty()) {
        List<Application_c__c> appsToWithdraw = [
            SELECT Id, Status__c 
            FROM Application_c__c 
            WHERE Student__c IN :placedStudentIds 
            AND Status__c != 'Offered' 
            AND Id NOT IN :Trigger.new
        ];

        // 3. Update the status of these applications to "Withdrawn"
        for (Application_c__c app : appsToWithdraw) {
            app.Status__c = 'Withdrawn';
        }

        // 4. Perform one single DML update
        if (!appsToWithdraw.isEmpty()) {
            update appsToWithdraw;
        }
    }
}