/**
 * Created by duytran on 5/9/22.
 */

import {LightningElement, api, track} from 'lwc';

export default class AttributesManagerItems extends LightningElement {
    @api items;
    @api parentIndex;
    selectedAttGroup = '';      //KS1-4343 changes
    recordName = '';            //KS1-4343 changes  

    _level = 1;
    @api set level(val) {
        this._level = val ? val : 1;
    }
    get level() {
        return this._level;
    }

    get ulClass() {
        return 'slds-size_1-of-1' + (this.level === 1 ? ' slds-tree' : '');
    }

    get ulRole() {
        return this.level === 1 ? 'tree' : 'group';
    }

    get nextLevel() {
        return this.level + 1;
    }

    /*FUNCTIONS*/
    selectItem(event) {
        this.selectedAttGroup = event.currentTarget.dataset.attrgroup;      // KS1-4343 changes
        this.recordName = event.currentTarget.dataset.leftlabel;            // KS1-4343 changes
        event.stopPropagation();
        this.fireItemInteractedEvent('selected', parseInt(event.currentTarget.dataset.index));
    }

    toggleItemExpansion(event) {
        event.stopPropagation();
        this.fireItemInteractedEvent('expanded', event.target.name);
    }

    fireItemInteractedEvent(typeOfAction, targetIndex) {
        this.dispatchEvent(new CustomEvent('item_interaction', {detail : {
            typeOfAction : typeOfAction,
            targetIndex : targetIndex,
            selectedAttGroup : this.selectedAttGroup,   // KS1-4343 changes
        recordName : this.recordName,                   // KS1-4343 changes
            indexTrail : (typeof this.parentIndex === 'number') ? [this.parentIndex] : []
        }}));
    }

    fireUserDefinedCreationEvent(event) {
        event.stopPropagation();
        event.preventDefault();
        this.dispatchEvent(new CustomEvent('create_user_defined', {}));
    }

    handleItemInteraction(event) {
        event.stopPropagation();
        const detail = event.detail;
        if (typeof this.parentIndex === 'number') {
            detail.indexTrail.push(this.parentIndex);
        }
        this.dispatchEvent(new CustomEvent('item_interaction', {detail}));
    }

}