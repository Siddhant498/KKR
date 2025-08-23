import { LightningElement, api } from 'lwc';
 
export default class KcsRichTextModel extends LightningElement {
    @api richText; // Rich text content
    @api subject;
    isLoading = false;
    editedMeetingNotes = '';
    connectedCallback() {
        // Initialize editedRichText with richText when the component is created
        this.editedMeetingNotes = this.richText;
    }
 
    saveModal() {
        // Emit event with the updated rich text
        this.isLoading = true;
        this.dispatchEvent(new CustomEvent('savemodal', { detail: { updatedRichText: this.editedMeetingNotes } }));
        setTimeout(() => {
            this.isLoading = false;
            //this.closeModal();
        }, 3000);
    }

    saveEmailModal(){
        this.isLoading = true;
        this.dispatchEvent(new CustomEvent('saveemailmodal', { detail: { updatedRichText: this.editedMeetingNotes }} ));
        setTimeout(() => {
            this.isLoading = false;
            //this.closeModal();
        }, 3000);
    }

    closeModal(){
        this.dispatchEvent(new CustomEvent('closemodal'));
    }
 
    handleMeetingNotesChange(event) {
        this.editedMeetingNotes = event.target.value; // Update the editedRichText with the textarea value
    }
    /*closeModal() {
        console.log('Rich text from child', this.richText);
        console.log('template from child',this.template.querySelector('.slds-modal__container'));
        this.dispatchEvent(new CustomEvent('closemodal')); // Emit event to close modal
    }*/
   /* renderedCallback() {
        const richTextContainer = this.template.querySelector('.rich-text-container');
        if (richTextContainer && this.richText != null) {
            richTextContainer.innerHTML = this.richText; // Set the inner HTML
        }
    }*/
}