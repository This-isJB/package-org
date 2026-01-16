/**
 * @module             : Real_Estate_Module
 * @description        : LWC component used to help users create inspection templates
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Unit Handover
 * @last modified on   : 05-28-2024
 * @last modified by   : SREERAM.R
 **/
import { LightningElement, api, wire, track } from "lwc";

//Salesforce functions
import { deleteRecord } from "lightning/uiRecordApi";
import { refreshApex } from "@salesforce/apex";
import { updateRecord } from "lightning/uiRecordApi";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

//Apex class
import getQuestions from "@salesforce/apex/GetQuestionsTemplateConfiguration.getQuestions";
import getProblems from "@salesforce/apex/GetProblemsTemplateConfiguration.relatedProblems";

//Salesforce object schema api names
import QUESTION_OBJECT from "@salesforce/schema/Questions__c";
import QUESTION_FIELD from "@salesforce/schema/Questions__c.Question__c";
import DISPLAY_ORDER_FIELD from "@salesforce/schema/Questions__c.Display_Order__c";
import PRIORITY_FIELD from "@salesforce/schema/Questions__c.Priority__c";
import TYPE_FIELD from "@salesforce/schema/Questions__c.Type__c";
import ID_FIELD from "@salesforce/schema/Questions__c.Id";
import PROBLEMS_FIELD from "@salesforce/schema/Questions__c.Problems__c";

//Table columns
const colum = [
  { label: "Item", fieldName: "Name", type: "Text" },
  { label: "Type", fieldName: "Type__c", type: "Text" },
  { label: "Display Order", fieldName: "Display_Order__c", type: "Text" },
  { label: "Priority", fieldName: "Priority__c", type: "Text" },
  { label: "Language", fieldName: "Language__c", type: "Text" },
  { label: "Multi Option", fieldName: "Multi_Option__c", type: "Text" }
];

export default class HandoverTemplateConfiguration extends LightningElement {
  //Variables
  objectApiName = QUESTION_OBJECT;
  displayOrder = DISPLAY_ORDER_FIELD;
  priority = PRIORITY_FIELD;
  type = TYPE_FIELD;
  @api recordId;
  groupId;
  col = colum;
  questionsMap;
  data;
  draggedQuestion = null;
  question = QUESTION_FIELD;
  addQuestionModalClass = "slds-hide";
  @track selectedQuestionProblem = "";
  problemModalClass = "slds-hide";
  @track problems = [];
  @track problemsRecord;
  selectedQuestionId;
  @track selectedQuestionProblems = "";
  @track problemRecordCopy = [];
  problemsSelectedInsideModal = "";
  modalClass = "slds-hide";
  questionId;

  //Wires
  //wire to get questions related to inspection template
  @wire(getQuestions, { recordId: "$recordId" })
  wiredDataMethod(result) {
    this.data = result;
    if (result.data) {
      this.questionsMap = new Map();
      for (const question of result.data) {
        const groupName = question.Group__r.Name;
        const groupId = question.Group__c;
        if (!this.questionsMap.has(groupName)) {
          this.questionsMap.set(groupName, {
            groupId: groupId,
            questions: []
          });
        }
        this.questionsMap.get(groupName).questions.push(question);
      }
    }
  }

  //get problems related to inspection template
  @wire(getProblems, { recordId: "$recordId" })
  wiredData(result) {
    this.problems = result;
    if (result.data) {
      this.problemsRecord = result.data;
    }
  }

  //Events
  //handle drag start for drag and drop
  handleDragStart(event) {
    // const rowIndex = event.target.closest('tr').rowIndex;
    const questionId = event.target.dataset.questionId;
    const groupId = event.target.dataset.groupId;
    this.draggedQuestion = { questionId, groupId };
    event.dataTransfer.setData("text/plain", questionId);
    const sourceIndex = this.findQuestionIndex(event.target);
    event.dataTransfer.setData(
      "text/plain",
      JSON.stringify({
        questionId,
        groupId,
        sourceIndex
      })
    );
  }

  //handle drag over for drag and drop
  handleDragOver(event) {
    event.preventDefault();
  }

  //handle drop for drag and drop update dragged and dropped question index
  handleDrop(event) {
    event.preventDefault();
    const dropIndex = event.target.closest("tr").rowIndex;
    const targetQuestionId = this.draggedQuestion.questionId;
    const fields = {};
    fields[ID_FIELD.fieldApiName] = targetQuestionId;
    fields[DISPLAY_ORDER_FIELD.fieldApiName] = dropIndex;
    const recordInput = { fields };
    updateRecord(recordInput)
      .then(() => {
        refreshApex(this.data)
          .then(() => {
            refreshApex(this.problems);
          })
          .catch((error) => {
            console.error("Error refreshing data:", error);
          });
      })
      .catch((error) => {
        console.error("Error updating record:", error);
        this.dispatchEvent(
          new ShowToastEvent({
            title: "Error updating record",
            message: error.body.message,
            variant: "error"
          })
        );
      });
  }

  //opens add question modal and passes group id
  handleShowAddQuestionModal(event) {
    this.groupId = event.target.dataset.groupId;
    this.showAddQuestionModal();
  }

  //question created success
  handleQuestionSuccess() {
    this.closeAddQuestionModal();
    refreshApex(this.data);
    refreshApex(this.problems);
    this.dispatchEvent(
      new ShowToastEvent({
        title: "Success",
        message: "Question created!",
        variant: "success"
      })
    );
  }

  //add problem modal pop up , question id is passed and helps display related problems
  handleProblemClick(event) {
    this.showProblemModal();
    let problems = event.target.dataset.problems;
    if (typeof problems === "string") {
      try {
        problems = JSON.parse(problems);
      } catch (error) {
        console.error("Error parsing problems:", error);
      }
    }
    if (problems) {
      this.selectedQuestionProblems += problems;
      this.selectedQuestionProblem = problems;
    }
    if (this.selectedQuestionProblem) {
      const selectedIds = this.selectedQuestionProblem.split(";");
      const checkboxes = this.template.querySelectorAll(
        'input[type="checkbox"]'
      );
      checkboxes.forEach((checkbox) => {
        checkbox.checked = selectedIds.some((id) => checkbox.id.includes(id));
      });
      this.problemRecordCopy = this.problemsRecord.map((record) => {
        return {
          ...record,
          isChecked: selectedIds.includes(record.Id) ? true : false
        };
      });
    } else {
      this.problemRecordCopy = this.problemsRecord.map((record) => {
        return {
          ...record
        };
      });
    }
    const selectedQuestionId = event.target.dataset.questionId;
    this.selectedQuestionId = selectedQuestionId;
  }

  //handle toggle change against problems get selected problems
  handleToggleChange(event) {
    const problemId = event.target.id.split("-")[0];
    const isChecked = event.target.checked;
    let updatedQuestionProblems;
    if (isChecked) {
      if (!this.selectedQuestionProblem) {
        updatedQuestionProblems = problemId + ";";
      } else if (!this.selectedQuestionProblem.includes(problemId + ";")) {
        updatedQuestionProblems =
          this.selectedQuestionProblem + problemId + ";";
      } else {
        updatedQuestionProblems = this.selectedQuestionProblem;
      }
    } else {
      updatedQuestionProblems = this.selectedQuestionProblem.replace(
        problemId + ";",
        ""
      );
    }
    this.selectedQuestionProblem = updatedQuestionProblems;
    this.problemsSelectedInsideModal = updatedQuestionProblems;
    console.log("Updated question problems:", this.problemsSelectedInsideModal);
    // this.selectedQuestionProblem = null;
    // this.problemsSelectedInsideModal = null;
  }

  //attach problems to the question by updating problem field in question
  handleSubmitProblem() {
    this.closeProblemModal();
    const fields = {};
    fields[ID_FIELD.fieldApiName] = this.selectedQuestionId;
    fields[PROBLEMS_FIELD.fieldApiName] = this.problemsSelectedInsideModal;
    const recordInput = { fields };
    updateRecord(recordInput)
      .then(() => {
        refreshApex(this.data);
        refreshApex(this.problems);
        this.selectedQuestionProblem = null;
        this.problemRecordCopy = [];
      })
      .catch((error) => {
        this.dispatchEvent(
          new ShowToastEvent({
            title: "Error occurred",
            message: error.body.message,
            variant: "error"
          })
        );
      });
  }

  //edit modal handle success
  handleSuccess() {
    this.closeModal();
    refreshApex(this.data);
    refreshApex(this.problems);
    this.dispatchEvent(
      new ShowToastEvent({
        title: "Success",
        message: "Question updated!",
        variant: "success"
      })
    );
  }

  //pass question id and open edit modal
  handleEditClick(event) {
    const questionId = event.target.dataset.questionId;
    this.questionId = questionId;
    this.modalClass = "slds-show";
  }

  //handle question delete
  handleDeleteClick(event) {
    const questionId = event.target.dataset.questionId;
    // eslint-disable-next-line no-alert, no-restricted-globals
    if (confirm("Are you sure you want to delete this question?")) {
      deleteRecord(questionId)
        .then(() => {
          refreshApex(this.data);
          refreshApex(this.problems);
          this.dispatchEvent(
            new ShowToastEvent({
              title: "Success",
              message: "Question deleted",
              variant: "success"
            })
          );
        })
        .catch((error) => {
          this.dispatchEvent(
            new ShowToastEvent({
              title: "Error",
              message: "Error deleting question: " + error.message,
              variant: "error"
            })
          );
        });
    }
  }

  //Helper methods
  //show add question modal
  showAddQuestionModal() {
    this.addQuestionModalClass = "slds-show";
  }

  //close add question modal
  closeAddQuestionModal() {
    this.addQuestionModalClass = "slds-hide";
  }

  //show problem modal
  showProblemModal() {
    this.problemModalClass = "slds-show";
  }

  //close problem modal
  closeProblemModal() {
    this.problemModalClass = "slds-hide";
    this.selectedQuestionProblem = null;
    this.problemRecordCopy = [];
  }

  //close edit modal
  closeModal() {
    this.modalClass = "slds-hide";
  }

  //Salesforce function calls
  //refresh method
  refresh() {
    refreshApex(this.data);
    refreshApex(this.problems);
  }

  //Getter method
  //getter method to get questions mapped by group
  get groupsArray() {
    return Array.from(this.questionsMap).map((group) => {
      return {
        key: group[0],
        groupId: group[1].groupId,
        groupLabel: group[0] + " - " + group[1].groupId,
        value: group[1]
      };
    });
  }
}