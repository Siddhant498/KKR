trigger InteractionNote_Trigger on CT_PE__Activity_Note__c (after insert) {
    //=========================================================================
    // FEATURE SUPPORT
    //=========================================================================
    private static final string FEATURE_ALL = 'InteractionNote.Trigger';
    private static final string FEATURE_COPY_NOTE = 'InteractionNote.Trigger.CopyNote';

    private static final string FEATURE_TRIGGER_AI = 'Interaction.Trigger.AI';

    if (!CT_UI.Common_Feature.isEnabled(FEATURE_ALL)) return;

    InteractionNote_Handler objHandler = new InteractionNote_Handler();

    if (Trigger.isInsert) {
        if (Trigger.isAfter && CT_UI.Common_Feature.isEnabled(FEATURE_TRIGGER_AI)) {
            if (CT_UI.Common_Feature.isEnabled(FEATURE_COPY_NOTE)) {
                objHandler.copyNoteToInteraction(Trigger.new);
            }
        }
    }
}