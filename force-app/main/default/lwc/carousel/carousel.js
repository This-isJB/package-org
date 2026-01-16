/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 06-27-2024
 * @last modified by  : SREERAM.R
 **/
import { LightningElement, api, track } from "lwc";

export default class CustomCarousel extends LightningElement {
  @api images = [];
  @track currentSlideIndex = 0;
  slidesInitialized = false;
  size;
  idx;

  moveToPrevSlide() {
    const slides = this.template.querySelectorAll(".carousel-slide");
    this.currentSlideIndex =
      this.currentSlideIndex === 0
        ? slides.length * 2 - 2
        : this.currentSlideIndex - 2;
    // this.index = this.currentSlideIndex/2;
    this.updateSlidePosition();
  }

  moveToNextSlide() {
    const slides = this.template.querySelectorAll(".carousel-slide");
    this.currentSlideIndex =
      this.currentSlideIndex === slides.length * 2 - 2
        ? 0
        : this.currentSlideIndex + 2;
    console.log(this.currentSlideIndex);
    // this.index = this.currentSlideIndex/2;
    this.updateSlidePosition();
  }

  updateSlidePosition() {
    const slides = this.template.querySelectorAll(".carousel-slide");
    slides.forEach((slide, index) => {
      slide.style.transform = `translateX(${(index - this.currentSlideIndex) * 100}%)`;
      this.idx = (this.currentSlideIndex/2) + 1;
      this.size = index + 1;
    });
  }

  // renderedCallback() {
  //   if (!this.slidesInitialized) {
  //     this.updateSlidePosition();
  //     this.slidesInitialized = true;
  //   }
  // }
}