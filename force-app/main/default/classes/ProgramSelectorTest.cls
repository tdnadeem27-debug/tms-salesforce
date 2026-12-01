@IsTest
private class ProgramSelectorTest {
    @IsTest
    static void testProgramStatusQueries() {
        Trainer__c trainer = TestDataFactory.createResource('Rohan', 'Verma', 'Trainer');
        Client__c client = TestDataFactory.createClient('Acme Corp');

        Training_Program__c ongoing = TestDataFactory.createProgram(
            trainer.Id, client.Id, 'Ongoing Cohort', Date.today().addDays(-5), Date.today().addDays(10)
        );
        Training_Program__c upcoming = TestDataFactory.createProgram(
            trainer.Id, client.Id, 'Upcoming Cohort', Date.today().addDays(15), Date.today().addDays(45)
        );
        Training_Program__c completed = TestDataFactory.createProgram(
            trainer.Id, client.Id, 'Completed Cohort', Date.today().addDays(-40), Date.today().addDays(-10)
        );

        Test.startTest();
        List<Training_Program__c> ongoingList = ProgramSelector.getOngoingPrograms();
        List<Training_Program__c> upcomingList = ProgramSelector.getUpcomingPrograms();
        List<Training_Program__c> completedList = ProgramSelector.getCompletedPrograms();
        List<Training_Program__c> byTrainer = ProgramSelector.getProgramsByTrainerId(trainer.Id);
        Test.stopTest();

        System.assertEquals(1, ongoingList.size(), 'Expected 1 ongoing program');
        System.assertEquals(1, upcomingList.size(), 'Expected 1 upcoming program');
        System.assertEquals(1, completedList.size(), 'Expected 1 completed program');
        System.assertEquals(3, byTrainer.size(), 'Expected 3 programs for trainer');
    }
}