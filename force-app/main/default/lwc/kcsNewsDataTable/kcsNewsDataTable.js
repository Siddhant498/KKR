import { LightningElement, api, wire, track } from 'lwc';

import getCommentTypeOptions from '@salesforce/apex/KcsClientCommunicationCtrl.getCommentTypeOptions';
import getRelatedComments from '@salesforce/apex/KcsClientCommunicationCtrl.getRelatedComments';


const commentColumns = [
    { label: 'News Date', fieldName: 'CommentDate', type: 'date-local' },
    { label: 'News Type', fieldName: 'CommentType', type: 'Text' },
    {
        label: 'Title',
        fieldName: 'TitleUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'Title' }, 
            target: '_blank' 
        }
    },
    { label: 'News URL', fieldName: 'CommentURL', type: 'url' },
    {
        label: 'Created By',
        fieldName: 'CreatedByUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'CreatedBy' }, 
            target: '_blank' 
        }
    }

];

const TODAY = new Date().toISOString().split('T')[0];


export default class KcsNewsDataTable extends LightningElement {
    @api recordId; // Account record ID
    commentColumns = commentColumns;
    allError;
    upcomingError;
    commentError;
    isLoading = false;
    totalComments = 0;
    commentsToDisplay = [];
    allOffset = 0;
    allLimit = 10;
    upcomingOffset = 0;
    upcomingLimit = 10;
    commentOffset = 0;
    commentLimit = 10;
    CommentTypeFilter = '';
    commentTypeOptions = [];
    connectedCallback() {
        this.loadMoreComments();
    }
    
    @wire(getCommentTypeOptions)
    handleCommentTypeOptions({ error, data }) {
        if (data) {
            this.commentTypeOptions = [
                { label: 'All News', value: '' },
                ...data.map(option => ({
                    label: option.label,
                    value: option.value
                }))
            ];
        }else if (error) {
            console.error('Error fetching Comments type options:', error);
        }
    }
    
    sortDate(a, b) {
        if (a.CommentDate < b.CommentDate) {
            return 1;
        } else if (a.CommentDate > b.CommentDate) {
            return -1;
        } else {
            return 0;
        }
    }
    get filteredCommentsToDisplay() {
        return this.commentsToDisplay.filter(cmt => 
            !this.CommentTypeFilter || this.CommentTypeFilter === '' || cmt.CommentType === this.CommentTypeFilter
        ).sort(this.sortDate);
    }
    
    loadMoreComments() {
        this.isLoading = true;
        getRelatedComments({ accountId: this.recordId, limitSize: this.commentLimit, offset: this.commentOffset })
            .then(result => {
                if (result.error) {
                    this.commentError = result.error;
                    this.isLoading = false;
                    return;
                }
                if (result) {
                    this.totalComments = result.totalComments;
                    
                   let filteredData = result.records;
                   filteredData = filteredData.map(record => {
                        return {
                            ...record,
                            TitleUrl: `/${record.CmtId}` 
                        };
                    });

                    
                    this.commentsToDisplay = [...this.commentsToDisplay, ...filteredData];
                    //this.offset += this.limit;
                }
                console.log('All News Records: ', this.commentsToDisplay);
                this.isLoading = false;
            })
            .catch(error => {
                this.emailError = 'An error occurred while fetching Comments';
                console.log('News Error: ', this.commentError, error);
                this.isLoading = false;
            });
    }

    handleLoadMoreComments(event) {
        if (this.commentsToDisplay.length >= this.totalComments) {
            console.log('Total News count: ',this.totalComments);
            event.target.isLoading = false;
            return;
        }
        
        event.target.isLoading = true;

        this.commentOffset += this.commentLimit;
        this.loadMoreComments();
    }

    handleCommentTypeFilterChange(event) {
        this.CommentTypeFilter = event.detail.value;
        this.commentOffset = 0;
        this.commentsToDisplay = [];
        this.loadMoreComments();
    }


}