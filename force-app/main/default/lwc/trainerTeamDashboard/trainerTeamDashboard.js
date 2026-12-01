import { LightningElement, wire, track } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getTeamDashboardData from '@salesforce/apex/TeamDashboardController.getTeamDashboardData';
import getProgramEnrollments from '@salesforce/apex/TeamDashboardController.getProgramEnrollments';
import updatePhaseAssignment from '@salesforce/apex/TeamDashboardController.updatePhaseAssignment';
import getTrainerDashboardData from '@salesforce/apex/TrainerDashboardController.getTrainerDashboardData';

const ENROLLMENT_COLUMNS = [
    { label: 'Candidate', fieldName: 'Candidate_Name__c', type: 'text' },
    { label: 'Email', fieldName: 'Candidate_Email__c', type: 'email' },
    { label: 'Status', fieldName: 'Enrollment_Status__c', type: 'text' },
    { label: 'Mock 1 (%)', fieldName: 'Mock_Test_1_Score__c', type: 'number' },
    { label: 'Mock 2 (%)', fieldName: 'Mock_Test_2_Score__c', type: 'number' },
    { label: 'Mock 3 (%)', fieldName: 'Mock_Test_3_Score__c', type: 'number' },
    { label: 'All Mocks Cleared', fieldName: 'All_Mocks_Cleared__c', type: 'boolean' },
    { label: 'Voucher Issued', fieldName: 'Voucher_Issued__c', type: 'boolean' },
    { label: 'Voucher Code', fieldName: 'Voucher_Code__c', type: 'text' }
];

export default class TrainerTeamDashboard extends LightningElement {
    resourceTypeFilter = 'All';
    programStatusFilter = 'All';
    searchTerm = '';
    isLoading = true;

    @track dashboardData = {
        statistics: {
            totalTrainers: 0,
            totalEmployees: 0,
            ongoingPrograms: 0,
            upcomingPrograms: 0,
            completedPrograms: 0,
            totalEnrolledCandidates: 0,
            totalMocksCleared: 0,
            totalVouchersIssued: 0,
            totalPD1Certified: 0,
            totalBACertified: 0,
            totalAgentforceCertified: 0
        },
        resources: [],
        programs: []
    };

    wiredResult;
    showPhaseModal = false;
    selectedPhaseId;
    selectedPhaseTrainerId;
    selectedPhaseStatus;

    showEnrollmentModal = false;
    selectedProgramName = '';
    enrollments = [];
    enrollmentColumns = ENROLLMENT_COLUMNS;

    showTrainerModal = false;
    selectedTrainerDetail = { trainerCard: {}, programs: [], recentSessions: [] };

    resourceTypeOptions = [
        { label: 'All (Trainers & Employees)', value: 'All' },
        { label: 'Trainers Only', value: 'Trainer' },
        { label: 'Employees Only', value: 'Employee' },
        { label: 'Trainer & Mentor', value: 'Trainer & Mentor' }
    ];

    programStatusOptions = [
        { label: 'All Statuses', value: 'All' },
        { label: 'Ongoing', value: 'Ongoing' },
        { label: 'Upcoming', value: 'Upcoming' },
        { label: 'Completed', value: 'Completed' }
    ];

    assignmentStatusOptions = [
        { label: 'Planned', value: 'Planned' },
        { label: 'Assigned', value: 'Assigned' },
        { label: 'Active', value: 'Active' },
        { label: 'Relieved', value: 'Relieved' },
        { label: 'Completed', value: 'Completed' }
    ];

    @wire(getTeamDashboardData, {
        resourceTypeFilter: '$resourceTypeFilter',
        programStatusFilter: '$programStatusFilter'
    })
    wiredDashboard(result) {
        this.wiredResult = result;
        this.isLoading = false;
        if (result.data) {
            this.dashboardData = result.data;
        } else if (result.error) {
            this.showToast('Error', 'Unable to load dashboard data.', 'error');
        }
    }

    get stats() {
        return this.dashboardData.statistics || {};
    }

    get trainerPicklistOptions() {
        return (this.dashboardData.resources || []).map((r) => ({
            label: `${r.fullName} (${r.resourceType})`,
            value: r.trainerId
        }));
    }

    get filteredResources() {
        const term = (this.searchTerm || '').toLowerCase();
        const list = this.dashboardData.resources || [];
        if (!term) return list;
        return list.filter((r) => {
            const nameMatch = (r.fullName || '').toLowerCase().includes(term);
            const skillMatch = (r.skills || []).some((s) => (s.name || '').toLowerCase().includes(term));
            const certMatch = (r.certifications || []).some((c) => (c.name || '').toLowerCase().includes(term));
            return nameMatch || skillMatch || certMatch;
        });
    }

    get hasFilteredResources() {
        return this.filteredResources.length > 0;
    }

    get filteredPrograms() {
        const term = (this.searchTerm || '').toLowerCase();
        const list = this.dashboardData.programs || [];
        if (!term) return list;
        return list.filter((p) => {
            return (
                (p.programName || '').toLowerCase().includes(term) ||
                (p.technologyTrack || '').toLowerCase().includes(term) ||
                (p.clientName || '').toLowerCase().includes(term)
            );
        });
    }

    get hasFilteredPrograms() {
        return this.filteredPrograms.length > 0;
    }

    handleSearchChange(event) {
        this.searchTerm = event.target.value;
    }

    handleResourceTypeChange(event) {
        this.resourceTypeFilter = event.detail.value;
    }

    handleProgramStatusChange(event) {
        this.programStatusFilter = event.detail.value;
    }

    async handleRefresh() {
        this.isLoading = true;
        await refreshApex(this.wiredResult);
        this.isLoading = false;
    }

    handleOpenPhaseModal(event) {
        this.selectedPhaseId = event.currentTarget.dataset.phaseid;
        this.selectedPhaseTrainerId = event.currentTarget.dataset.trainerid;
        this.selectedPhaseStatus = event.currentTarget.dataset.status;
        this.showPhaseModal = true;
    }

    handlePhaseTrainerChange(event) {
        this.selectedPhaseTrainerId = event.detail.value;
    }

    handlePhaseStatusChange(event) {
        this.selectedPhaseStatus = event.detail.value;
    }

    async handleSavePhaseAssignment() {
        this.isLoading = true;
        try {
            await updatePhaseAssignment({
                phaseId: this.selectedPhaseId,
                newTrainerId: this.selectedPhaseTrainerId,
                newStatus: this.selectedPhaseStatus
            });
            this.showToast('Success', 'Phase trainer assignment updated.', 'success');
            this.showPhaseModal = false;
            await refreshApex(this.wiredResult);
        } catch (err) {
            this.showToast('Error', err.body ? err.body.message : 'Update failed.', 'error');
        } finally {
            this.isLoading = false;
        }
    }

    async handleViewEnrollments(event) {
        const programId = event.currentTarget.dataset.id;
        this.selectedProgramName = event.currentTarget.dataset.name;
        this.isLoading = true;
        try {
            this.enrollments = await getProgramEnrollments({ programId });
            this.showEnrollmentModal = true;
        } catch (err) {
            this.showToast('Error', 'Unable to load candidate enrollments.', 'error');
        } finally {
            this.isLoading = false;
        }
    }

    async handleViewTrainerDetail(event) {
        const trainerId = event.currentTarget.dataset.id;
        this.isLoading = true;
        try {
            this.selectedTrainerDetail = await getTrainerDashboardData({ trainerId });
            this.showTrainerModal = true;
        } catch (err) {
            this.showToast('Error', 'Unable to load trainer profile.', 'error');
        } finally {
            this.isLoading = false;
        }
    }

    handleCloseModals() {
        this.showPhaseModal = false;
        this.showEnrollmentModal = false;
        this.showTrainerModal = false;
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}