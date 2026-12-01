@IsTest
private class TrainerDashboardControllerTest {
    @IsTest
    static void testGetTrainerDashboardData() {
        Trainer__c trainer = TestDataFactory.createResource('Ananya', 'Iyer', 'Trainer');
        Client__c client = TestDataFactory.createClient('CloudWave');
        Training_Program__c prog = TestDataFactory.createProgram(
            trainer.Id, client.Id, 'PD1 Fast Track', Date.today().addDays(-1), Date.today().addDays(14)
        );
        insert new Training_Session__c(
            Training_Program__c = prog.Id,
            Session_Date__c = Date.today(),
            Start_Time__c = Time.newInstance(10, 0, 0, 0),
            End_Time__c = Time.newInstance(12, 0, 0, 0),
            Topic__c = 'Apex Triggers & Bulkification',
            Session_Type__c = 'Live Training',
            Session_Status__c = 'Planned'
        );

        Test.startTest();
        TrainerDashboardWrapper result = TrainerDashboardController.getTrainerDashboardData(trainer.Id);
        Test.stopTest();

        System.assertNotEquals(null, result.trainerCard);
        System.assertEquals(1, result.programs.size());
        System.assertEquals(1, result.recentSessions.size());
    }
}