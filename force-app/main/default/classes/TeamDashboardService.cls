public with sharing class TeamDashboardService {
    public static TeamDashboardWrapper buildTeamDashboard(String resourceTypeFilter, String programStatusFilter) {
        TeamDashboardWrapper dashboard = new TeamDashboardWrapper();

        List<Trainer__c> trainers = TrainerSelector.getActiveTrainersAndEmployees(resourceTypeFilter);
        Set<Id> trainerIds = new Set<Id>();
        for (Trainer__c t : trainers) {
            trainerIds.add(t.Id);
            if (t.Resource_Type__c == 'Employee') {
                dashboard.statistics.totalEmployees++;
            } else {
                dashboard.statistics.totalTrainers++;
            }
        }

        Map<Id, List<Trainer_Skill__c>> skillsByTrainer = groupSkills(SkillSelector.getSkillsByTrainerIds(trainerIds));
        Map<Id, List<Trainer_Certification__c>> certsByTrainer = groupCerts(CertificationSelector.getCertificationsByTrainerIds(trainerIds));
        Map<Id, Trainer_Availibility__c> availByTrainer = mapLatestAvailability(AvailabilitySelector.getAvailabilityByTrainerIds(trainerIds));
        Map<Id, List<Program_Phase__c>> phasesByTrainer = groupPhasesByTrainer(ProgramPhaseSelector.getPhasesByTrainerIds(trainerIds));

        for (Trainer__c t : trainers) {
            dashboard.resources.add(
                buildTrainerCard(
                    t,
                    skillsByTrainer.get(t.Id),
                    certsByTrainer.get(t.Id),
                    availByTrainer.get(t.Id),
                    phasesByTrainer.get(t.Id)
                )
            );
        }

        List<Training_Program__c> programs = ProgramSelector.getProgramsByStatus(programStatusFilter);
        Set<Id> programIds = new Set<Id>();
        for (Training_Program__c p : programs) {
            programIds.add(p.Id);
        }

        Map<Id, List<Program_Phase__c>> phasesByProgram = groupPhasesByProgram(ProgramPhaseSelector.getPhasesByProgramIds(programIds));

        for (Training_Program__c p : programs) {
            if (p.Status__c == 'Ongoing') {
                dashboard.statistics.ongoingPrograms++;
            } else if (p.Status__c == 'Upcoming') {
                dashboard.statistics.upcomingPrograms++;
            } else if (p.Status__c == 'Completed') {
                dashboard.statistics.completedPrograms++;
            }

            dashboard.statistics.totalEnrolledCandidates += toInt(p.Total_Enrolled_Candidates__c);
            dashboard.statistics.totalMocksCleared += toInt(p.Mocks_Cleared_Candidates__c);
            dashboard.statistics.totalVouchersIssued += toInt(p.Vouchers_Issued_Count__c);
            dashboard.statistics.totalPD1Certified += toInt(p.PD1_Certified_Count__c);
            dashboard.statistics.totalBACertified += toInt(p.BA_Certified_Count__c);
            dashboard.statistics.totalAgentforceCertified += toInt(p.Agentforce_Certified_Count__c);
            dashboard.statistics.totalGlobalCertifications += toInt(p.Total_Global_Certifications__c);

            dashboard.programs.add(buildProgramSummary(p, phasesByProgram.get(p.Id)));
        }

        return dashboard;
    }

    public static TrainerCardWrapper buildTrainerCard(
        Trainer__c t,
        List<Trainer_Skill__c> skills,
        List<Trainer_Certification__c> certs,
        Trainer_Availibility__c avail,
        List<Program_Phase__c> phases
    ) {
        TrainerCardWrapper card = new TrainerCardWrapper();
        card.trainerId = t.Id;
        card.trainerCode = t.Name;
        card.fullName = (String.isBlank(t.First_Name__c) ? '' : t.First_Name__c + ' ') + t.Last_Name__c;
        card.email = t.Email__c;
        card.designation = t.Designation__c;
        card.resourceType = t.Resource_Type__c;
        card.department = t.Department__c;
        card.experienceYears = t.Experience_Years__c;
        card.specialization = t.Specialization__c;
        card.employmentStatus = t.Employment_Status__c;
        card.location = t.Location__c;
        card.profilePhotoUrl = t.Profile_Photo_URL__c;

        if (avail != null) {
            card.currentAvailabilityStatus = avail.Status__c;
            card.currentAvailabilityPercent = avail.Availability_Percentage__c;
        }

        if (skills != null) {
            for (Trainer_Skill__c s : skills) {
                TrainerCardWrapper.SkillItem si = new TrainerCardWrapper.SkillItem();
                si.skillId = s.Id;
                si.name = s.Name;
                si.category = s.Skill_Category__c;
                si.proficiency = s.Proficiency__c;
                si.yearsOfExperience = s.Years_of_Experience__c;
                si.certified = s.Certified__c;
                card.skills.add(si);
            }
        }

        if (certs != null) {
            for (Trainer_Certification__c c : certs) {
                TrainerCardWrapper.CertificationItem ci = new TrainerCardWrapper.CertificationItem();
                ci.certificationId = c.Id;
                ci.name = c.Name;
                ci.provider = c.Certification_Provider__c;
                ci.status = c.Status__c;
                ci.issueDate = c.Issue_Date__c;
                ci.expiryDate = c.Expiry_Date__c;
                card.certifications.add(ci);
            }
        }

        if (phases != null) {
            for (Program_Phase__c ph : phases) {
                TrainerCardWrapper.AssignedPhaseItem api = new TrainerCardWrapper.AssignedPhaseItem();
                api.phaseId = ph.Id;
                api.programName = ph.Training_Program__r != null ? ph.Training_Program__r.Name : '';
                api.phaseType = ph.Phase_Type__c;
                api.assignmentStatus = ph.Assignment_Status__c;
                api.phaseStatus = ph.Phase_Status__c;
                card.activePhases.add(api);
            }
        }

        return card;
    }

    public static ProgramSummaryWrapper buildProgramSummary(Training_Program__c p, List<Program_Phase__c> phases) {
        ProgramSummaryWrapper wrap = new ProgramSummaryWrapper();
        wrap.programId = p.Id;
        wrap.programName = p.Name;
        wrap.programCode = p.Program_Code__c;
        wrap.clientName = p.Client__r != null ? p.Client__r.Name : '';
        wrap.leadTrainerName = p.Trainer__r != null ? (p.Trainer__r.First_Name__c + ' ' + p.Trainer__r.Last_Name__c) : '';
        wrap.programType = p.Program_Type__c;
        wrap.technologyTrack = p.Technology_Track__c;
        wrap.startDate = p.Start_Date__c;
        wrap.endDate = p.End_Date__c;
        wrap.status = p.Status__c;
        wrap.deliveryMode = p.Delivery_Mode__c;
        wrap.totalEnrolled = toInt(p.Total_Enrolled_Candidates__c);
        wrap.mocksCleared = toInt(p.Mocks_Cleared_Candidates__c);
        wrap.vouchersIssued = toInt(p.Vouchers_Issued_Count__c);
        wrap.pd1Certified = toInt(p.PD1_Certified_Count__c);
        wrap.baCertified = toInt(p.BA_Certified_Count__c);
        wrap.agentforceCertified = toInt(p.Agentforce_Certified_Count__c);
        wrap.totalGlobalCertifications = toInt(p.Total_Global_Certifications__c);

        if (phases != null) {
            for (Program_Phase__c ph : phases) {
                ProgramSummaryWrapper.PhaseItem item = new ProgramSummaryWrapper.PhaseItem();
                item.phaseId = ph.Id;
                item.phaseName = ph.Name;
                item.phaseType = ph.Phase_Type__c;
                item.sequenceOrder = ph.Sequence_Order__c != null ? Integer.valueOf(ph.Sequence_Order__c) : 0;
                item.assignedTrainerId = ph.Assigned_Trainer__c;
                item.assignedTrainerName = ph.Assigned_Trainer__r != null
                    ? (ph.Assigned_Trainer__r.First_Name__c + ' ' + ph.Assigned_Trainer__r.Last_Name__c)
                    : 'Unassigned';
                item.assignmentStatus = ph.Assignment_Status__c;
                item.phaseStatus = ph.Phase_Status__c;
                item.startDate = ph.Start_Date__c;
                item.endDate = ph.End_Date__c;
                item.relievedDate = ph.Relieved_Date__c;
                wrap.phases.add(item);
            }
        }
        return wrap;
    }

    public static void updatePhaseTrainerAssignment(Id phaseId, Id newTrainerId, String newStatus) {
        Program_Phase__c phase = [
            SELECT Id, Assigned_Trainer__c, Assignment_Status__c, Relieved_Date__c
            FROM Program_Phase__c
            WHERE Id = :phaseId
            WITH USER_MODE
            LIMIT 1
        ];
        if (newTrainerId != null) {
            phase.Assigned_Trainer__c = newTrainerId;
        }
        if (String.isNotBlank(newStatus)) {
            phase.Assignment_Status__c = newStatus;
            if (newStatus == 'Relieved' && phase.Relieved_Date__c == null) {
                phase.Relieved_Date__c = Date.today();
            }
        }
        Database.update(phase, AccessLevel.USER_MODE);
    }

    private static Integer toInt(Decimal val) {
        return val == null ? 0 : Integer.valueOf(val);
    }

    private static Map<Id, List<Trainer_Skill__c>> groupSkills(List<Trainer_Skill__c> records) {
        Map<Id, List<Trainer_Skill__c>> result = new Map<Id, List<Trainer_Skill__c>>();
        for (Trainer_Skill__c r : records) {
            if (!result.containsKey(r.Trainer__c)) {
                result.put(r.Trainer__c, new List<Trainer_Skill__c>());
            }
            result.get(r.Trainer__c).add(r);
        }
        return result;
    }

    private static Map<Id, List<Trainer_Certification__c>> groupCerts(List<Trainer_Certification__c> records) {
        Map<Id, List<Trainer_Certification__c>> result = new Map<Id, List<Trainer_Certification__c>>();
        for (Trainer_Certification__c r : records) {
            if (!result.containsKey(r.Trainer__c)) {
                result.put(r.Trainer__c, new List<Trainer_Certification__c>());
            }
            result.get(r.Trainer__c).add(r);
        }
        return result;
    }

    private static Map<Id, Trainer_Availibility__c> mapLatestAvailability(List<Trainer_Availibility__c> records) {
        Map<Id, Trainer_Availibility__c> result = new Map<Id, Trainer_Availibility__c>();
        for (Trainer_Availibility__c r : records) {
            if (!result.containsKey(r.Trainer__c)) {
                result.put(r.Trainer__c, r);
            }
        }
        return result;
    }

    private static Map<Id, List<Program_Phase__c>> groupPhasesByTrainer(List<Program_Phase__c> records) {
        Map<Id, List<Program_Phase__c>> result = new Map<Id, List<Program_Phase__c>>();
        for (Program_Phase__c r : records) {
            if (!result.containsKey(r.Assigned_Trainer__c)) {
                result.put(r.Assigned_Trainer__c, new List<Program_Phase__c>());
            }
            result.get(r.Assigned_Trainer__c).add(r);
        }
        return result;
    }

    private static Map<Id, List<Program_Phase__c>> groupPhasesByProgram(List<Program_Phase__c> records) {
        Map<Id, List<Program_Phase__c>> result = new Map<Id, List<Program_Phase__c>>();
        for (Program_Phase__c r : records) {
            if (!result.containsKey(r.Training_Program__c)) {
                result.put(r.Training_Program__c, new List<Program_Phase__c>());
            }
            result.get(r.Training_Program__c).add(r);
        }
        return result;
    }
}