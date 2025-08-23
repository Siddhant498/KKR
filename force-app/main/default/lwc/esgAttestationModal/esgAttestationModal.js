import { LightningElement, api, track } from 'lwc';
import getProjectData from '@salesforce/apex/ProjectDataController.getProjectData';
import { refreshApex } from '@salesforce/apex';

export default class EsgAttestationModal extends LightningElement {
    @api recordId; // Record ID passed from the record page
    @track showFlow = false; // Controls modal visibility
    projectData = {}; // Store the fetched project data
    wiredData; // Store wired Apex result for refresh

    connectedCallback() {
        this.fetchProjectData();
    }

    // Fetch project data from Apex
    fetchProjectData() {
        getProjectData({ recordId: this.recordId })
            .then((data) => {
                console.log('Project Data (initial fetch):', data);
                this.projectData = data;

                // Evaluate conditions to show the modal
                this.evaluateModal();
            })
            .catch((error) => {
                console.error('Error fetching project data:', error);
            });
    }

    // Evaluate whether to display the modal
    evaluateModal() {
        //Deal Values
        const isChecked = this.projectData.Was_ESG_Gating_issues_list_checked__c === 'Yes';
        const isAttested = this.projectData.Was_ESG_Attested_to__c === true;
        const isDeadDeal = this.projectData.Status_REE__c === 'Dead';
        const isPipelineStatus = this.projectData.CT_PE__Status__c === 'Active Evaluation' || this.projectData.CT_PE__Status__c === 'Priority';
        const isPipelineStatusHP = this.projectData.CT_PE__Status__c === 'High Priority';
        const recordType = this.projectData.recordTypeDeveloperName;
        const isCorrectRecordType = (recordType === 'Real_Estate_Equity_V2' || recordType === 'Platform_Deal');
        const isFirstPass = this.projectData.Impact_Diligence_Stage__c === 'First Pass';

        //Business Values
        const isInfraBU = this.projectData.BU__c && this.projectData.BU__c.includes('Infrastructure'); 
        const isClimateBU = this.projectData.BU__c && this.projectData.BU__c.includes('Climate');
        const isImpactBU = this.projectData.BU__c && this.projectData.BU__c.includes('AMPE-Impact') || this.projectData.BU__c.includes('Asia-Impact') || this.projectData.BU__c.includes('Eur-Impact');

        //Deal Aux Values
        const isGatingListExposure = this.projectData.dealAuxData && this.projectData.dealAuxData.GatingListExposure__c !== 'Yes' && this.projectData.dealAuxData.GatingListExposure__c !== 'No'
        const isRepRiskReviewed = this.projectData.dealAuxData && this.projectData.dealAuxData.RepRiskReviewed__c !== 'Yes' && this.projectData.dealAuxData.RepRiskReviewed__c !== 'No'
        const isClimateFrameworkAssessed = this.projectData.dealAuxData && this.projectData.dealAuxData.ClimateFrameworkAssessed__c !== 'Yes' && this.projectData.dealAuxData.ClimateFrameworkAssessed__c !== 'No'
        const isConformsWithEUPAB = this.projectData.dealAuxData && this.projectData.dealAuxData.Conforms_With_EU_PAB__c !== 'Yes' && this.projectData.dealAuxData.Conforms_With_EU_PAB__c !== 'No'
        const isSustainabilityDueDilligenceStatus = this.projectData.dealAuxData && this.projectData.dealAuxData.Sustainability_Due_Dilligence_Status__c !== 'Not Started' && this.projectData.dealAuxData.Sustainability_Due_Dilligence_Status__c !== 'In Progress' && this.projectData.dealAuxData.Sustainability_Due_Dilligence_Status__c !== 'Complete'
        const isThirdPartyReviewComplete = this.projectData.dealAuxData && this.projectData.dealAuxData.Third_Party_Review_Complete__c !== 'Yes' && this.projectData.dealAuxData.Third_Party_Review_Complete__c !== 'No'


        const REEPlatformDeal = isChecked && !isAttested && !isDeadDeal && isCorrectRecordType;
        const InfraActiveEvalOne = isInfraBU && isPipelineStatus && (isGatingListExposure || isRepRiskReviewed);
        const ClimateActiveEval = isClimateBU  && isPipelineStatus && (isGatingListExposure || isRepRiskReviewed || isClimateFrameworkAssessed || isClimateFrameworkAssessed);
        const ClimateHighPriority = isClimateBU && isPipelineStatusHP && (isSustainabilityDueDilligenceStatus || isThirdPartyReviewComplete);
        const InfraHighPriority = isInfraBU && isPipelineStatusHP && isSustainabilityDueDilligenceStatus;
        const ImpactFirstPass = isImpactBU && isFirstPass && isConformsWithEUPAB;

        console.log('REEPlatformDeal:', REEPlatformDeal);
        console.log('InfraActiveEvalOne:', InfraActiveEvalOne);
        console.log('ClimateActiveEval:', ClimateActiveEval);
        console.log('ClimateHighPriority:', ClimateHighPriority);
        console.log('InfraHighPriority:', InfraHighPriority);
        console.log('ImpactFirstPass:', ImpactFirstPass);

        if (REEPlatformDeal || InfraActiveEvalOne || ClimateActiveEval  || ClimateHighPriority || InfraHighPriority || ImpactFirstPass) {
            this.showFlow = true;
            console.log('Modal will display (showFlow=true).');
        }
    }

    // Handle flow completion
    handleFlowStatusChange(event) {
        console.log('Flow Status Change:', event.detail.status);

        if (event.detail.status === 'FINISHED') {
            this.showFlow = false; // Close the modal when the flow is completed
            console.log('Flow completed. Modal closed.');

            // Refresh the page to ensure all data is up-to-date
            this.refreshDataAndEvaluate();
        }
    }

    // Refresh data and re-evaluate modal logic
    refreshDataAndEvaluate() {
        refreshApex(this.wiredData)
            .then(() => {
                console.log('Data refreshed successfully.');
                this.fetchProjectData(); // Fetch data again after refresh
            })
            .catch((error) => {
                console.error('Error refreshing data:', error);
            });
    }

    // Input variables to pass to the flow
    get inputVariables() {
        return [
            {
                name: 'recordId',
                type: 'String',
                value: this.recordId,
            },
        ];
    }
}