@IsTest
private class TrainerSelectorTest {
    @IsTest
    static void testTrainerQueries() {
        Trainer__c trainer = TestDataFactory.createResource('Aarav', 'Sharma', 'Trainer');
        Trainer__c emp = TestDataFactory.createResource('Meera', 'Nair', 'Employee');

        Test.startTest();
        Trainer__c fetched = TrainerSelector.getTrainerById(trainer.Id);
        List<Trainer__c> byMgr = TrainerSelector.getTrainersByManager(UserInfo.getUserId());
        List<Trainer__c> onlyTrainers = TrainerSelector.getActiveTrainersAndEmployees('Trainer');
        List<Trainer__c> allRes = TrainerSelector.getActiveTrainersAndEmployees('All');
        Test.stopTest();

        System.assertNotEquals(null, fetched, 'Should return trainer by Id');
        System.assertEquals(2, byMgr.size(), 'Should return both resources for manager');
        System.assertEquals(1, onlyTrainers.size(), 'Should filter to Trainer resource type');
        System.assertEquals(2, allRes.size(), 'Should return all active resources');
    }
}