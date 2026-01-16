/**
 * @module             : Real_Estate_Module
 * @description        : LWC component used to carry out inspection
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Unit Handover
 * @last modified on   : 05-29-2024
 * @last modified by   : SREERAM.R
 **/
import { LightningElement, api, wire, track } from "lwc";

//Salesforce functions
import { updateRecord } from "lightning/uiRecordApi";
import { refreshApex } from "@salesforce/apex";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

//Apex class
import getInspectionDetails from "@salesforce/apex/GetInspectionDetailsInspectionTemplate.getInspectionDetails";
import geRelatedQuestions from "@salesforce/apex/GetRelatedProblemsHandoverTemplate.relatedProblems";
import getProblems from "@salesforce/apex/GetProblemsTemplateConfiguration.relatedProblems";

//Salesforce object schema api names
import INSPECTION_DETAIL_OBJECT from "@salesforce/schema/Inspection_Detail__c";
import GROUP_OBJECT from "@salesforce/schema/Group__c";
import PROBLEM_ID_FIELD from "@salesforce/schema/Problem__c.Id";
import PROBLEM_SELECTED from "@salesforce/schema/Problem__c.Selected__c";
import NOTE_FIELD from "@salesforce/schema/Inspection_Detail__c.Single_Line_of_Text__c";
import INSPECTION_DETAIL_ID_FIELD from "@salesforce/schema/Inspection_Detail__c.Id";
import CONDITION_FIELD from "@salesforce/schema/Inspection_Detail__c.Condition__c";
import DOCUMENT_UPLOADED_FIELD from "@salesforce/schema/Inspection_Detail__c.Document_Uploaded__c";
import PROBLEM_SELECTED_FIELD from "@salesforce/schema/Inspection_Detail__c.Problems_Selected__c";
import INSPECTION_DETAIL_UPDATED_FLAG_FIELD from "@salesforce/schema/Inspection_Detail__c.Inspection_Detail_Updated_Flag__c";
import UPLOADED_DOCUMENT_CONTENT_ID_FIELD from "@salesforce/schema/Inspection_Detail__c.Uploaded_Image_Content_Document_Id__c";
import INSPECTION_TEMPLATE from "@salesforce/schema/Inspection_Detail__c.Inspection_Template__c";

export default class HandoverTemplate extends LightningElement {
  //Variables
  @api recordId;
  inspectionDetailObjectApiName = INSPECTION_DETAIL_OBJECT;
  @api inspectionDetail;
  data;
  inspectionDetailMap;
  groupId;
  @track selectedRatings = {};
  @track problems = [];
  @track problemsRecord;
  @track problemModalClass = "slds-hide";
  inspectionDetailId;
  problemsToBeAdded;
  problemsToBeRemoved;
  checkedProblems = [];
  unCheckedProblems = [];
  note = NOTE_FIELD;
  modalClass = "slds-hide";
  acceptedFileFormats = [".jpg", ".jpeg", ".png", ".pdf"];
  addQuestionModalClass = "slds-hide";
  newInspectionDetailId;
  inspectionTemplateId;
  @track relatedProblems = [];
  @track relatedProblemsRecord;
  @track selectedQuestionProblem = "";
  relatedproblemModalClass = "slds-hide";
  @track problemRecordCopy = [];
  problemsSelectedInsideModal = "";
  groupObjectApiName = GROUP_OBJECT;
  addGroupModalClass = "slds-hide";
  activeSections = [];

  //Wires
  //get inspection detail records related to the inspect record id passed mapped by group
  @wire(getInspectionDetails, { recordId: "$recordId" })
  wiredDataMethod(result) {
    this.data = result;
    if (result.data) {
      this.inspectionDetailMap = new Map();
      for (let i = 0; i < result.data.length; i++) {
        const inspectionDetail = { ...result.data[i] };
        const groupName = inspectionDetail.Group__r.Name;
        const groupId = inspectionDetail.Group__c;
        this.inspectionTemplateId =
          inspectionDetail.Inspection__r.Inspection_Template__c;
        if (!this.inspectionDetailMap.has(groupName)) {
          this.inspectionDetailMap.set(groupName, {
            groupId: groupId,
            inspectionDetails: []
          });
        }
        if (inspectionDetail.Multi_Option__c) {
          const options = inspectionDetail.Multi_Option__c.split(";").map(
            (option, index) => ({
              label: option.trim(),
              value: option.trim(),
              iconName: this.getIconName(index),
              state: this.setState(option.trim(), inspectionDetail.Condition__c)
            })
          );
          inspectionDetail.multiOptions = options;
          this.inspectionDetailMap
            .get(groupName)
            .inspectionDetails.splice(i, 1, inspectionDetail);
        } else {
          this.inspectionDetailMap
            .get(groupName)
            .inspectionDetails.push(inspectionDetail);
        }
      }
    }
  }

  //get questions related to the inspection detail to be displayed in the pop up to add problems to inspection detail
  @wire(geRelatedQuestions, { recordId: "$inspectionDetailId" })
  wiredDatas(result) {
    this.problems = result;
    if (result.data) {
      // this.problems = result.data;
      this.problemsRecord = result.data;
      console.log("Wire data:", this.problemsRecord); // Check console logs for data
    } else if (result.error) {
      console.error("Error fetching data:", result.error);
    }
  }

  //get problems to add to inspection details when creating new
  @wire(getProblems, { recordId: "$inspectionTemplateId" })
  wiredData(result) {
    this.relatedProblems = result;
    if (result.data) {
      this.relatedProblemsRecord = result.data;
    }
  }

  //Events
  //open group accordion
  handleSectionToggle(event) {
    this.activeSections = event.detail.openSections;
  }

  //add problem pop up opens
  handleProblemClick(event) {
    this.inspectionDetailId = event.currentTarget.dataset.questionId;
    this.showProblemModal();
  }

  //o keep the selected problems against an inspection detail
  handleToggleChange(event) {
    const problemId = event.target.id.split("-")[0];
    const selectedValue = this.problemsRecord.find(
      (problem) => problem.Id === problemId
    )?.Selected__c;
    const isChecked = event.target.checked;

    let checkedProblems = new Set(this.checkedProblems);
    let unCheckedProblems = new Set(this.unCheckedProblems);

    if (isChecked) {
      if (selectedValue !== undefined && selectedValue === false) {
        checkedProblems.add(problemId);
      }
      if (selectedValue !== undefined && selectedValue === true) {
        unCheckedProblems.delete(problemId);
      }
    } else {
      if (selectedValue !== undefined && selectedValue === true) {
        unCheckedProblems.add(problemId);
      }
      if (selectedValue !== undefined && selectedValue === false) {
        checkedProblems.delete(problemId);
      }
    }
    this.checkedProblems = Array.from(checkedProblems);
    this.unCheckedProblems = Array.from(unCheckedProblems);
    this.problemsToBeAdded = this.checkedProblems;
    this.problemsToBeRemoved = this.unCheckedProblems;
  }

  //handle addition of problem selected to inspection detail
  handleSubmitProblem() {
    if (this.checkedProblems && this.checkedProblems.length > 0) {
      const updateCheckedPromises = this.checkedProblems.map((problemId) => {
        const fields = {};
        fields[PROBLEM_ID_FIELD.fieldApiName] = problemId;
        fields[PROBLEM_SELECTED.fieldApiName] = true;
        const recordInput = { fields };
        return updateRecord(recordInput);
      });

      Promise.all(updateCheckedPromises)
        .then(() => {
          this.handleDataRefresh();
        })
        .catch((error) => {
          console.error("Error updating checked records:", error);
          this.dispatchEvent(
            new ShowToastEvent({
              title: "Error updating checked records",
              message: error.body.message,
              variant: "error"
            })
          );
        });
    }

    if (this.unCheckedProblems && this.unCheckedProblems.length > 0) {
      const updateUncheckedPromises = this.unCheckedProblems.map(
        (problemId) => {
          const fields = {};
          fields[PROBLEM_ID_FIELD.fieldApiName] = problemId;
          fields[PROBLEM_SELECTED.fieldApiName] = false;
          const recordInput = { fields };
          return updateRecord(recordInput);
        }
      );

      Promise.all(updateUncheckedPromises)
        .then(() => {
          this.handleDataRefresh();
        })
        .catch((error) => {
          console.error("Error updating unchecked records:", error);
          this.dispatchEvent(
            new ShowToastEvent({
              title: "Error updating unchecked records",
              message: error.body.message,
              variant: "error"
            })
          );
        });
    }
    this.closeProblemModal();
  }

  //close the add group modal pop up
  handleShowAddGroupModal(event) {
    this.groupId = event.target.dataset.groupId;
    this.showAddGroupModal();
  }

  //handle group creation success
  handleGroupSuccess(event) {
    this.groupId = event.detail.id;
    this.closeAddGroupModal();
    this.handleDataRefresh();
    this.dispatchEvent(
      new ShowToastEvent({
        title: "Success",
        message: "Group created!",
        variant: "success"
      })
    );
    this.addQuestionModalClass = "slds-show";
  }

  //note added success handler
  handleSuccess() {
    this.closeModal();
    this.handleDataRefresh();
    this.dispatchEvent(
      new ShowToastEvent({
        title: "Success",
        message: "Note added",
        variant: "success"
      })
    );
  }

  //handle addition of note click
  handleNoteClick(event) {
    this.inspectionDetailId = event.currentTarget.dataset.questionId;
    this.showModal();
  }

  //handle problem image upload success
  handleUploadFinished(event) {
    const documentRecordId = event.detail.files[0].documentId;
    const recordId = event.target.recordId;
    this.dispatchEvent(
      new ShowToastEvent({
        title: "Upload",
        message: "Photo uploaded",
        variant: "success"
      })
    );
    const fields = {};
    fields[INSPECTION_DETAIL_ID_FIELD.fieldApiName] = recordId;
    fields[DOCUMENT_UPLOADED_FIELD.fieldApiName] = true;
    fields[UPLOADED_DOCUMENT_CONTENT_ID_FIELD.fieldApiName] = documentRecordId;
    const recordInput = { fields };
    updateRecord(recordInput).then(() => {
      this.handleDataRefresh();
    });
  }

  //handle giving rating to inspection detail and opens problem pop up is rating is not good
  handleRatingClick(event) {
    this.inspectionDetailId = event.currentTarget.dataset.questionId;
    const selectedLabel = event.target.alternativeText;
    const fields = {};
    fields[INSPECTION_DETAIL_ID_FIELD.fieldApiName] = this.inspectionDetailId;
    fields[CONDITION_FIELD.fieldApiName] = selectedLabel;
    const recordInput = { fields };
    updateRecord(recordInput).then(() => {
      this.handleDataRefresh();
    });
    if (selectedLabel !== "Good") {
      this.showProblemModal();
    }
  }

  //get group id and open add question modal pop up
  handleShowAddQuestionModal(event) {
    this.groupId = event.target.dataset.groupId;
    this.showAddQuestionModal();
  }

  //handle add question success and open add problem modal
  handleQuestionSuccess(event) {
    this.newInspectionDetailId = event.detail.id;
    this.closeAddQuestionModal();
    this.handleDataRefresh();
    this.dispatchEvent(
      new ShowToastEvent({
        title: "Success",
        message: "Question created!",
        variant: "success"
      })
    );
    this.handleProblemPress();
    this.showRelatedProblemModal();
  }

  //handle selection of problem
  handleProblemPress() {
    this.problemRecordCopy = this.relatedProblemsRecord.map((record) => {
      return {
        ...record
      };
    });
  }

  //handle adding problem to newly created inspection detail record
  handleToggle(event) {
    const problemId = event.target.id.split("-")[0];
    const isChecked = event.target.checked;

    if (isChecked && !this.problemsSelectedInsideModal.includes(problemId)) {
      // Append the problemId to the existing string with a semicolon separator
      this.problemsSelectedInsideModal += problemId + ";";
    } else if (!isChecked) {
      // Remove the problemId from the string
      this.problemsSelectedInsideModal =
        this.problemsSelectedInsideModal.replace(problemId + ";", "");
    }
  }

  //handle submitting problem to the inspection detail
  handleSubmitProb() {
    this.closeRelatedProblemModal();

    const fields = {};
    fields[INSPECTION_DETAIL_ID_FIELD.fieldApiName] =
      this.newInspectionDetailId;
    fields[PROBLEM_SELECTED_FIELD.fieldApiName] =
      this.problemsSelectedInsideModal;
    fields[INSPECTION_DETAIL_UPDATED_FLAG_FIELD.fieldApiName] = true;
    fields[INSPECTION_TEMPLATE.fieldApiName] = this.inspectionTemplateId;
    const recordInput = { fields };

    updateRecord(recordInput)
      .then(() => {
        this.handleDataRefresh();
      })
      .catch((error) => {
        console.error("An error occurred while updating record:", error);
      });
  }

  //Helper methods
  //show add group modal
  showAddGroupModal() {
    this.addGroupModalClass = "slds-show";
  }

  //close add group modal
  closeAddGroupModal() {
    this.addGroupModalClass = "slds-hide";
  }

  //show addition of problem to inspection detail
  showRelatedProblemModal() {
    this.relatedproblemModalClass = "slds-show";
  }

  //close addition of problem to inspection detail
  closeRelatedProblemModal() {
    this.relatedproblemModalClass = "slds-hide";
    this.selectedQuestionProblem = null;
    this.problemRecordCopy = [];
  }

  //show add question modal
  showAddQuestionModal() {
    this.addQuestionModalClass = "slds-show";
  }

  //close add question modal
  closeAddQuestionModal() {
    this.addQuestionModalClass = "slds-hide";
  }

  //show note add modal
  showModal() {
    this.modalClass = "slds-show";
  }

  //close note add modal
  closeModal() {
    this.modalClass = "slds-hide";
  }

  //show modal to map problem to inspection detail
  showProblemModal() {
    this.problemModalClass = "slds-show";
  }

  //close modal to map problem to inspection detail
  closeProblemModal() {
    this.problemModalClass = "slds-hide";
    this.checkedProblems = null;
    this.unCheckedProblems = null;
    this.problemsToBeAdded = null;
    this.problemsToBeRemoved = null;
  }

  //method to set icon name
  setState(iconName, condition) {
    return iconName === condition;
  }

  //Salesforce function calls
  //method to refresh the two wires
  handleDataRefresh() {
    refreshApex(this.data)
      .then(() => {
        refreshApex(this.problems);
      })
      .catch((error) => {
        console.error("Error refreshing data:", error);
      });
  }

  //Getter methods
  //getter method to get icon name
  getIconName(index) {
    const iconNames = [
      "utility:check",
      "utility:warning",
      "utility:custom_apps",
      "utility:clear"
    ];
    if (index >= 0 && index < iconNames.length) {
      return iconNames[index];
    }
    return "utility:check";
  }

  //getter method to map inspection detail by group
  get groupsArray() {
    return Array.from(this.inspectionDetailMap).map((group) => {
      return {
        key: group[0],
        groupId: group[1].groupId,
        groupLabel: group[0] + " - " + group[1].groupId,
        value: group[1]
      };
    });
  }
}