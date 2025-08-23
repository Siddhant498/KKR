/**
 * Created by duytran on 10/18/18.
 */

trigger Interaction_Trigger on CT_PE__Activity__c (after insert, after update/*, after undelete*/) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'Interaction.Trigger';
    private static final string FEATURE_ENTITLEMENT_MAPPING = 'Interaction.Trigger.Entitlement.Mapping';
    private static final string FEATURE_PMRNOTE_EMAIL = 'Interaction.Trigger.pmrNoteEmail';
    private static final string FEATURE_MEETINGNOTE_SYNC = 'Interaction.Trigger.MeetingNote';

    private static final string FEATURE_TRIGGER_BI = 'Interaction.Trigger.BI';
    private static final string FEATURE_TRIGGER_AI = 'Interaction.Trigger.AI';
    private static final string FEATURE_TRIGGER_BU = 'Interaction.Trigger.BU';
    private static final string FEATURE_TRIGGER_AU = 'Interaction.Trigger.AU';
    private static final string FEATURE_TRIGGER_BD = 'Interaction.Trigger.BD';
    private static final string FEATURE_TRIGGER_AD = 'Interaction.Trigger.AD';

    private static final string FEATURE_TRIGGER_BU_RECURSE = 'Interaction.Trigger.BU.BR';
    private static final string FEATURE_TRIGGER_AU_RECURSE = 'Interaction.Trigger.AU.BR';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    Interaction_Handler objHandler = new Interaction_Handler();
    
    if(Trigger.isInsert /*|| Trigger.isUndelete*/){
        
        /*
        if(Trigger.isAfter){
            // @UserStory   PLUS-4300
            // Enqueue the Queueable job for processing audit records
            if(Limits.getQueueableJobs() < Limits.getLimitQueueableJobs()) {
                System.enqueueJob(new GWS_Field_Audit_Queueable('CT_PE__Activity__c', null, Trigger.newMap));
            }
        }
		*/

        if (Trigger.isInsert) {
            if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
                if (CT_UI.Common_Feature.isEnabled(FEATURE_ENTITLEMENT_MAPPING)) {
                    Deal_Trigger_Handler dtHandler = new Deal_Trigger_Handler();
                    dtHandler.generateInteractionSharing_AfterInsert(Trigger.new);
                }
                if (CT_UI.Common_Feature.isEnabled(FEATURE_MEETINGNOTE_SYNC)) {
                    objHandler.createMeetingNotes(null, Trigger.new);
                }
                if (CT_UI.Common_Feature.isEnabled(FEATURE_PMRNOTE_EMAIL)) {
                    objHandler.emailPMRNotesToDealTeam(Trigger.new);
                }
            }
        }
        
    }

    if (Trigger.isUpdate) {
        
        /*
        if (Trigger.isAfter) {
            // @UserStory   PLUS-4300
            // Enqueue the Queueable job for processing audit records
            if(Limits.getQueueableJobs() < Limits.getLimitQueueableJobs()) {
                System.enqueueJob(new GWS_Field_Audit_Queueable('CT_PE__Activity__c', Trigger.oldMap, Trigger.newMap));
            }
            
        }
		*/
        
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AU)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_MEETINGNOTE_SYNC)) {
                objHandler.createMeetingNotes(Trigger.oldMap, Trigger.new);
            }
        }
    }
}