import { LightningElement, api, track } from 'lwc';
import updateRelOppAndCompleteTask from '@salesforce/apex/agreementSignedByCustomerController.updateRelOppAndCompleteTask';
import getAgreementDate from '@salesforce/apex/agreementSignedByCustomerController.getAgreementDate';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';

export default class AgreementSignedByCustomer extends LightningElement {

    @api recordId;
    @track isDisabled = false;
    @track showDateInput = false;
    @track agreementDate;

    async handleYes(){
        // Ask for the mandatory Agreement Date before saving,
        // pre-filled with the Opportunity's existing value if present
        this.showDateInput = true;
        if (!this.agreementDate) {
            try {
                const existingDate = await getAgreementDate({ taskId: this.recordId });
                if (existingDate && !this.agreementDate) {
                    this.agreementDate = existingDate;
                }
            } catch (error) {
                console.log('Error fetching Agreement Date:', JSON.stringify(error));
            }
        }
    }

    handleBack(){
        this.showDateInput = false;
        this.agreementDate = null;
    }

    handleDateChange(event){
        this.agreementDate = event.target.value;
    }

    handleConfirm(){
        const dateInput = this.template.querySelector('.agreement-date');
        if (!this.agreementDate || (dateInput && !dateInput.reportValidity())) {
            if (dateInput) dateInput.reportValidity();
            this.showToast('Error', 'Agreement Date is required.', 'error');
            return;
        }

        this.isDisabled = true;
        updateRelOppAndCompleteTask({taskId: this.recordId, agreementDate: this.agreementDate})
        .then(result =>{
            this.isDisabled = false;
            if (result !== 'Success') {
                this.showToast('Error', result || 'Something went wrong!', 'error');
                return;
            }
            this.showToast('Success', 'Agreement Signed by Customer', 'success');
            this.closeComponent();
        })
        .catch(error =>{
            this.isDisabled = false;
            console.log('Error:', JSON.stringify(error));
            this.showToast('Error', 'Something went wrong!', 'error');
        })
    }

    handleNo(){
        debugger;
        this.showToast('Info', 'Agreement not Signed by Customer', 'info');
        this.closeComponent();
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(event);
    }

    closeAction() {
        debugger;
            const closeEvent = new CustomEvent('close', {
            bubbles: true,
            composed: true
        });
        this.dispatchEvent(closeEvent);
    }

    closeComponent() {
        // Dispatch an event called "close"
        const closeEvent = new CustomEvent('close');
        this.dispatchEvent(closeEvent);
    }
}