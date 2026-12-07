import { LightningElement, track } from 'lwc';
import getTaxInvoices from '@salesforce/apex/OpportunityReceiptController.getTaxInvoices';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import LightningConfirm from 'lightning/confirm';
import markGSTPaidForInvoices from '@salesforce/apex/OpportunityReceiptController.markGSTPaidForInvoices';

const ALL = 'ALL';

export default class OpportunityReceipts extends LightningElement {
    @track loading = false;

    @track startDate;
    @track endDate;

    @track taxInvoices = [];      // rows after Company / Project / Tower filters (all pages)
    allTaxInvoices = [];          // rows returned by the last Search
    @track recordsToDisplay = []; // rows of the current page (from c-custom-pagination-comp)
    @track selectedRows = [];     // selected Ids, passed to the datatable so ticks survive page changes

    // Company / Project / Tower filters. '' = All (shown in the dropdown as the 'ALL' option).
    @track companyFilter = '';
    @track projectFilter = '';
    @track towerFilter = '';
    @track grandTotalGST = '0.00';
    @track selectedTotalGST = '0.00';

    selectedInvoiceIds = new Set();
    // Id -> Total_Tax_Amount__c for every selected row, across all pages
    selectedTaxById = new Map();

    pageSize = 20;
    paginationPending = false;

    @track showGSTPaidModal = false;
    @track taxPaidDate;

    columns = [
        {
            label: 'Tax Invoice',
            fieldName: 'taxInvoiceUrl',
            type: 'url',
            typeAttributes: { label: { fieldName: 'Name' }, target: '_blank' }
        },
        {
            label: 'Company',
            fieldName: 'companyUrl',
            type: 'url',
            typeAttributes: { label: { fieldName: 'companyName' }, target: '_blank' }
        },
        {
            label: 'Project',
            fieldName: 'projectUrl',
            type: 'url',
            typeAttributes: { label: { fieldName: 'projectName' }, target: '_blank' }
        },
        {
            label: 'Tower',
            fieldName: 'blockUrl',
            type: 'url',
            typeAttributes: { label: { fieldName: 'blockName' }, target: '_blank' }
        },
        {
            label: 'Account',
            fieldName: 'accountUrl',
            type: 'url',
            typeAttributes: { label: { fieldName: 'accountName' }, target: '_blank' }
        },
        {
            label: 'Opportunity',
            fieldName: 'opportunityUrl',
            type: 'url',
            typeAttributes: { label: { fieldName: 'opportunityName' }, target: '_blank' }
        },
        {
            label: 'Payment Schedule',
            fieldName: 'paymentScheduleUrl',
            type: 'url',
            typeAttributes: { label: { fieldName: 'paymentScheduleName' }, target: '_blank' }
        },
        {
            label: 'Receipt',
            fieldName: 'receiptUrl',
            type: 'url',
            typeAttributes: { label: { fieldName: 'receiptName' }, target: '_blank' }
        },
        {
            label: 'Receipt Date',
            fieldName: 'receiptDate',
            type: 'date-local',
            typeAttributes: { day: '2-digit', month: '2-digit', year: 'numeric' }
        },
        {
            label: 'Received Amount',
            fieldName: 'Received_Amount__c',
            type: 'currency',
            cellAttributes: { alignment: 'left' }
        },
        {
            label: 'SGST',
            fieldName: 'SGST_new__c',
            type: 'currency',
            cellAttributes: { alignment: 'left' }
        },
        {
            label: 'CGST',
            fieldName: 'CGST_new__c',
            type: 'currency',
            cellAttributes: { alignment: 'left' }
        },
        {
            label: 'Total Tax Amount',
            fieldName: 'Total_Tax_Amount__c',
            type: 'currency',
            cellAttributes: { alignment: 'left' }
        },

        { label: 'Created Date', fieldName: 'CreatedDate', type: 'date' }
    ];

    get showGrandTotal() {
        return this.grandTotalGST !== null && this.grandTotalGST !== undefined;
    }

    get hasData() {
        return this.taxInvoices && this.taxInvoices.length > 0;
    }

    get showNoData() {
        return !this.loading && this.taxInvoices && this.taxInvoices.length === 0;
    }

    get noDataMessage() {
        return this.allTaxInvoices.length > 0 && this.filtersApplied
            ? 'No Tax Invoices found for the selected Company / Project / Tower.'
            : 'No Tax Invoices found for the selected date range.';
    }

    get filtersDisabled() {
        return this.loading || this.allTaxInvoices.length === 0;
    }

    get filtersApplied() {
        return !!(this.companyFilter || this.projectFilter || this.towerFilter);
    }

    // ---------- Pagination ----------

    renderedCallback() {
        // Initialise pagination once the child component has rendered with the new rows
        if (this.paginationPending) {
            const pager = this.template.querySelector('c-custom-pagination-comp');
            if (pager) {
                this.paginationPending = false;
                pager.setPagination(this.pageSize);
            }
        }
    }

    handlePageChanged(event) {
        this.recordsToDisplay = event.detail.recordToDisplay || [];
        // keep checkboxes ticked for rows selected on other pages
        this.selectedRows = Array.from(this.selectedInvoiceIds);
    }

    // ---------- Company / Project / Tower filters ----------

    // Filter options come from the searched invoices, so each choice has at least one invoice.
    // Project options follow the chosen Company, Tower options follow the chosen Company and Project.
    get companyOptions() {
        return this.buildOptions(this.allTaxInvoices, 'companyId', 'companyName');
    }

    get projectOptions() {
        const rows = this.allTaxInvoices.filter((r) => !this.companyFilter || r.companyId === this.companyFilter);
        return this.buildOptions(rows, 'projectId', 'projectName');
    }

    get towerOptions() {
        const rows = this.allTaxInvoices.filter(
            (r) => (!this.companyFilter || r.companyId === this.companyFilter) && (!this.projectFilter || r.projectId === this.projectFilter)
        );
        return this.buildOptions(rows, 'towerId', 'blockName');
    }

    buildOptions(rows, idField, nameField) {
        const byId = new Map();
        rows.forEach((r) => {
            if (r[idField] && !byId.has(r[idField])) {
                byId.set(r[idField], r[nameField] || r[idField]);
            }
        });
        const options = Array.from(byId, ([value, label]) => ({ label, value }));
        options.sort((a, b) => a.label.localeCompare(b.label));
        return [{ label: 'All', value: ALL }, ...options];
    }

    get companyValue() {
        return this.companyFilter || ALL;
    }

    get projectValue() {
        return this.projectFilter || ALL;
    }

    get towerValue() {
        return this.towerFilter || ALL;
    }

    filterValue(event) {
        const value = event.detail.value;
        return !value || value === ALL ? '' : value;
    }

    handleCompanyChange(event) {
        this.companyFilter = this.filterValue(event);
        this.dropFiltersNotInOptions();
        this.applyFilters();
    }

    handleProjectChange(event) {
        this.projectFilter = this.filterValue(event);
        this.dropFiltersNotInOptions();
        this.applyFilters();
    }

    handleTowerChange(event) {
        this.towerFilter = this.filterValue(event);
        this.applyFilters();
    }

    handleClearFilters() {
        this.companyFilter = '';
        this.projectFilter = '';
        this.towerFilter = '';
        this.applyFilters();
    }

    // A Project / Tower that does not belong to the chosen Company / Project goes back to All.
    dropFiltersNotInOptions() {
        if (this.companyFilter && !this.companyOptions.some((o) => o.value === this.companyFilter)) {
            this.companyFilter = '';
        }
        if (this.projectFilter && !this.projectOptions.some((o) => o.value === this.projectFilter)) {
            this.projectFilter = '';
        }
        if (this.towerFilter && !this.towerOptions.some((o) => o.value === this.towerFilter)) {
            this.towerFilter = '';
        }
    }

    // Shows only the invoices matching the filters, recalculates Total Tax and restarts pagination
    // on page 1. The row selection is cleared so that "GST Paid Done" can only act on invoices
    // that match the current filters.
    applyFilters() {
        const rows = this.allTaxInvoices.filter(
            (r) =>
                (!this.companyFilter || r.companyId === this.companyFilter) &&
                (!this.projectFilter || r.projectId === this.projectFilter) &&
                (!this.towerFilter || r.towerId === this.towerFilter)
        );
        let total = 0;
        rows.forEach((r) => {
            total += r.Total_Tax_Amount__c || 0;
        });
        this.clearSelection();
        this.taxInvoices = rows;
        this.recordsToDisplay = [];
        this.grandTotalGST = total.toFixed(2);
        this.paginationPending = rows.length > 0;
    }

    clearSelection() {
        this.selectedInvoiceIds = new Set();
        this.selectedTaxById = new Map();
        this.selectedRows = [];
        this.selectedTotalGST = '0.00';
    }

    get showSelectedTotal() {
        return this.selectedInvoiceIds && this.selectedInvoiceIds.size > 0;
    }

    get disableGSTPaidDone() {
        return (this.loading || !this.startDate || !this.endDate || (this.selectedInvoiceIds?.size || 0) === 0);
    }

    handleStartDateChange(event) {
        this.startDate = event.target.value;
    }

    handleEndDateChange(event) {
        this.endDate = event.target.value;
    }

    async handleSearch() {
        if (!this.startDate || !this.endDate) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Missing Dates',
                    message: 'Please select Start Date and End Date.',
                    variant: 'warning'
                })
            );
            return;
        }

        this.loading = true;
        this.clearSelection();

        try {
            const data = await getTaxInvoices({ startDate: this.startDate, endDate: this.endDate });

            this.allTaxInvoices = (data || []).map((ti) => {
                return {
                    ...ti,
                    taxInvoiceUrl: '/' + ti.Id,
                    paymentScheduleUrl: ti.Payment_Schedule__c ? '/' + ti.Payment_Schedule__c : null,
                    paymentScheduleName: ti.Payment_Schedule__r?.Name,
                    accountUrl: ti.Account__c ? '/' + ti.Account__c : null,
                    accountName: ti.Account__r?.Name,
                    opportunityUrl: ti.Opportunity__c ? '/' + ti.Opportunity__c : null,
                    opportunityName: ti.Opportunity__r?.Name,
                    receiptUrl: ti.Receipt__c ? '/' + ti.Receipt__c : null,
                    receiptName: ti.Receipt__r?.Receipt_Number__c,
                    receiptDate: ti.Receipt__r?.Receipt_Date__c,

                    companyId: ti.Opportunity__r?.Project__r?.Company__c || null,
                    projectId: ti.Opportunity__r?.Project__c || null,
                    towerId: ti.Opportunity__r?.Unit__r?.Floor__r?.Blocks__c || null,

                    companyUrl: ti.Opportunity__r?.Project__r?.Company__c ? '/' + ti.Opportunity__r.Project__r.Company__c : null,
                    companyName: ti.Opportunity__r?.Project__r?.Company__r?.Name,

                    projectUrl: ti.Opportunity__r?.Project__c ? '/' + ti.Opportunity__r.Project__c : null,
                    projectName: ti.Opportunity__r?.Project__r?.Name,

                    blockUrl: ti.Opportunity__r?.Unit__r?.Floor__r?.Blocks__c ? '/' + ti.Opportunity__r.Unit__r.Floor__r.Blocks__c : null,
                    blockName: ti.Opportunity__r?.Unit__r?.Floor__r?.Blocks__r?.Name
                };
            });

            // Keep the chosen filters when they still match the new results, then show the filtered rows
            this.dropFiltersNotInOptions();
            this.applyFilters();
        } catch (err) {
            console.error(err);
            this.allTaxInvoices = [];
            this.taxInvoices = [];
            this.recordsToDisplay = [];
            this.grandTotalGST = '0.00';

            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: err?.body?.message || 'Error while loading Tax Invoices',
                    variant: 'error'
                })
            );
        } finally {
            this.loading = false;
        }
    }

    handleRowSelection(event) {
        // The datatable only reports selection for the current page, so replace
        // this page's entries and keep selections made on other pages.
        const pageSelected = event.detail.selectedRows || [];
        (this.recordsToDisplay || []).forEach((r) => this.selectedTaxById.delete(r.Id));
        pageSelected.forEach((r) => this.selectedTaxById.set(r.Id, r.Total_Tax_Amount__c || 0));

        this.selectedInvoiceIds = new Set(this.selectedTaxById.keys());
        this.selectedRows = Array.from(this.selectedInvoiceIds);

        let selectedTotal = 0;
        this.selectedTaxById.forEach((amt) => {
            selectedTotal += amt;
        });
        this.selectedTotalGST = selectedTotal.toFixed(2);
    }

    async handleGSTPaidDone() {
        if (!this.startDate || !this.endDate) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Missing Dates',
                    message: 'Please select Start Date and End Date.',
                    variant: 'warning'
                })
            );
            return;
        }

        const confirm = await LightningConfirm.open({
            message: 'Mark GST Paid for selected Tax Invoices?',
            label: 'Confirm GST Paid',
            theme: 'warning'
        });

        if (!confirm) return;

        this.taxPaidDate = null;
        this.showGSTPaidModal = true;
    }

    handleTaxPaidDateChange(event) {
        this.taxPaidDate = event.target.value;
    }

    closeGSTPaidModal() {
        this.showGSTPaidModal = false;
        this.taxPaidDate = null;
    }

    async saveGSTPaid() {
        this.loading = true;

        try {
            await markGSTPaidForInvoices({
                taxInvoiceIds: Array.from(this.selectedInvoiceIds),
                taxPaidDate: this.taxPaidDate // can be null
            });

            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'GST Paid updated for Tax Invoices and eligible Payment Schedules.',
                    variant: 'success'
                })
            );

            this.closeGSTPaidModal();
            await this.handleSearch();
        } catch (err) {
            console.error(err);
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: err?.body?.message || 'Error while updating GST Paid',
                    variant: 'error'
                })
            );
        } finally {
            this.loading = false;
        }
    }
}
