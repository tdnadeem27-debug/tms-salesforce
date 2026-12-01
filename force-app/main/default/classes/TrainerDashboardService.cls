public with sharing class TrainerDashboardService {
    public static TrainerDashboardWrapper buildTrainerDashboard(Id trainerId) {
        TrainerDashboardWrapper wrapper = new TrainerDashboardWrapper();
        Trainer__c trainer = TrainerSelector.getTrainerById(trainerId);
        if (trainer == null) {
            return wrapper;
        }

        Set<Id> trainerIds = new Set<Id>{ trainer.Id };
        List<Trainer_Skill__c> skills = SkillSelector.getSkillsByTrainerIds(trainerIds);
        List<Trainer_Certification__c> certs = CertificationSelector.getCertificationsByTrainerIds(trainerIds);
        List<Trainer_Availibility__c> avails = AvailabilitySelector.getAvailabilityByTrainerIds(trainerIds);
        List<Program_Phase__c> trainerPhases = ProgramPhaseSelector.getPhasesByTrainerIds(trainerIds);

        wrapper.trainerCard = TeamDashboardService.buildTrainerCard(
            trainer,
            skills,
            certs,
            avails.isEmpty() ? null : avails[0],
            trainerPhases
        );

        List<Training_Program__c> programs = ProgramSelector.getProgramsByTrainerId(trainerId);
        Set<Id> programIds = new Set<Id>();
        for (Training_Program__c p : programs) {
            programIds.add(p.Id);
        }

        Map<Id, List<Program_Phase__c>> phasesByProgram = new Map<Id, List<Program_Phase__c>>();
        for (Program_Phase__c ph : ProgramPhaseSelector.getPhasesByProgramIds(programIds)) {
            if (!phasesByProgram.containsKey(ph.Training_Program__c)) {
                phasesByProgram.put(ph.Training_Program__c, new List<Program_Phase__c>());
            }
            phasesByProgram.get(ph.Training_Program__c).add(ph);
        }

        for (Training_Program__c p : programs) {
            wrapper.programs.add(TeamDashboardService.buildProgramSummary(p, phasesByProgram.get(p.Id)));
        }

        wrapper.recentSessions = SessionSelector.getSessionsByProgramIds(programIds);
        return wrapper;
    }
}