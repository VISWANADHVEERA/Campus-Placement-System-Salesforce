@isTest
private class ApplicationTriggerTest {
    @isTest
    static void testApplicationWithdrawal() {
        // 1. Create the Company first (because Placement Drive requires it)
        Company_c__c comp = new Company_c__c(Name = 'Test Company');
        insert comp;

        // 2. Create Student
        Student_c__c s = new Student_c__c(Name = 'Test Student');
        insert s;
        
        // 3. Create Placement Drives, linking them to the Company
        Placement_Drive_c__c pd1 = new Placement_Drive_c__c(Name = 'Drive 1', Company__c = comp.Id);
        insert pd1;
        Placement_Drive_c__c pd2 = new Placement_Drive_c__c(Name = 'Drive 2', Company__c = comp.Id);
        insert pd2;
        
        // 4. Create Applications
        List<Application_c__c> apps = new List<Application_c__c>();
        apps.add(new Application_c__c(Student__c = s.Id, Placement_Drive__c = pd1.Id, Status__c = 'Applied'));
        apps.add(new Application_c__c(Student__c = s.Id, Placement_Drive__c = pd2.Id, Status__c = 'Applied'));
        insert apps;
        
        // 5. Update Status
        apps[0].Status__c = 'Offered';
        update apps[0];
        
        // 6. Assert
        Application_c__c updatedApp2 = [SELECT Status__c FROM Application_c__c WHERE Id = :apps[1].Id];
        System.assertEquals('Withdrawn', updatedApp2.Status__c);
    }
}