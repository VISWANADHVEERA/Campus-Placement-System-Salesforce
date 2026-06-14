import { LightningElement, wire, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import getApplications from '@salesforce/apex/ApplicationController.getApplications';
import searchStudents from '@salesforce/apex/ApplicationController.searchStudents';

const COLUMNS = [
    { label: 'Application ID', fieldName: 'Name', type: 'text' },
    { label: 'Student', fieldName: 'studentName', type: 'text' },
    { label: 'Placement Drive', fieldName: 'driveName', type: 'text' },
    { label: 'Company', fieldName: 'companyName', type: 'text' },
    {
        label: 'Status',
        fieldName: 'Status__c',
        type: 'text',
        cellAttributes: { class: { fieldName: 'statusClass' } }
    }
];

export default class ApplicationsList extends LightningElement {
    columns = COLUMNS;
    @track data = [];
    @track error;

    // Search tab state
    @track searchTerm = '';
    @track searchResults;
    @track searchError;
    @track noResults = false;
    _wiredAppsResult;

    @wire(getApplications)
    wiredApplications(result) {
        this._wiredAppsResult = result;
        const { error, data } = result;
        if (data) {
            this.data = data.map(app => {
                let statusClass = 'slds-text-color_weak';
                if (app.Status__c === 'Offered')      statusClass = 'slds-text-color_success slds-text-title_bold';
                else if (app.Status__c === 'Withdrawn')  statusClass = 'slds-text-color_error';
                else if (app.Status__c === 'Shortlisted') statusClass = 'slds-text-color_info slds-text-title_bold';

                return {
                    ...app,
                    studentName: app.Student__r ? app.Student__r.Name : '',
                    driveName:   app.Placement_Drive__r ? app.Placement_Drive__r.Name : '',
                    companyName: (app.Placement_Drive__r && app.Placement_Drive__r.Company__r)
                                  ? app.Placement_Drive__r.Company__r.Name : '',
                    statusClass
                };
            });
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.data = [];
        }
    }

    // Dashboard metrics
    get totalApps()      { return this.data ? this.data.length : 0; }
    get offeredApps()    { return this.data ? this.data.filter(a => a.Status__c === 'Offered').length : 0; }
    get shortlistedApps(){ return this.data ? this.data.filter(a => a.Status__c === 'Shortlisted').length : 0; }
    get withdrawnApps()  { return this.data ? this.data.filter(a => a.Status__c === 'Withdrawn').length : 0; }

    // HR Search handlers
    handleSearchChange(event) {
        this.searchTerm = event.target.value;
    }

    handleSearch() {
        if (!this.searchTerm || this.searchTerm.trim() === '') {
            this.searchResults = undefined;
            this.noResults = false;
            return;
        }
        searchStudents({ searchTerm: this.searchTerm.trim() })
            .then(result => {
                this.searchResults = result && result.length > 0 ? result : undefined;
                this.noResults    = !result || result.length === 0;
                this.searchError  = undefined;
            })
            .catch(err => {
                this.searchError   = err;
                this.searchResults = undefined;
                this.noResults     = false;
            });
    }

    // Apply for Placement handlers
    handleApplySuccess() {
        this.dispatchEvent(new ShowToastEvent({
            title: '🎉 Application Submitted!',
            message: 'Your placement application was successfully submitted.',
            variant: 'success'
        }));
        // Reset form fields
        const form = this.template.querySelector('lightning-record-edit-form');
        if (form) form.reset();
        // Refresh dashboard
        return refreshApex(this._wiredAppsResult);
    }

    handleApplyError(event) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Submission Failed',
            message: event.detail.detail,
            variant: 'error'
        }));
    }
}
