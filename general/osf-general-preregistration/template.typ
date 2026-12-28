#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let authors=if m("is_blind",d:false){()}else{meta.at("authors",default:()).map(a=>a.at("name",default:"")).filter(x=>has(x))}
  let title=m("title")
  set document(title:if has(title){title}else{none},author:authors)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:right+bottom)
  set text(font:latin-sans,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:7pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:5pt)
  show heading.where(level:2):set text(size:11pt,weight:"bold")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:6):set text(size:11pt,weight:"regular",style:"italic")
  set table(align:left+top)
  show table.cell:set par(leading:3pt,spacing:7pt,justify:false)
  set figure(gap:8pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  let ans(c)={
    show heading:set text(size:11pt,weight:"regular",style:"italic")
    show heading:set block(above:12pt,below:5pt,sticky:true)
    c
  }
  let sec(k,l,level:1)=if has(s(k)){
    heading(level:level,l)
    ans(s(k))
    parbreak()
  }
  let bib(l)=if has(s("bibliography")){
    heading(level:1,l)
    render-bib(s("bibliography"),size:11pt,leading:3pt,entry-spacing:7pt,hanging-indent:8mm)
  }
  let review=m("registration_type",d:"general")=="systematic"
  let forms=if review{(
    ("Review Methods",(("review-methods-type-of-review","Type of review *"),
      ("review-methods-review-stages","Review stages *"),
      ("review-methods-current-review-stage","Current review stage *"),
      ("review-methods-start-date","Start date *"),
      ("review-methods-end-date","End date *"),
      ("review-methods-background","Background *"),
      ("review-methods-primary-research-question-s","Primary research question(s) *"),
      ("review-methods-secondary-research-question-s","Secondary research question(s) *"),
      ("review-methods-expectations-hypotheses","Expectations / hypotheses *"),
      ("review-methods-dependent-variable-s-outcome-s-main-variables","Dependent variable(s) / outcome(s) / main variables *"),
      ("review-methods-independent-variable-s-intervention-s-treatme","Independent variable(s) / intervention(s) / treatment(s) *"),
      ("review-methods-additional-variable-s-covariate-s","Additional variable(s) / covariate(s) *"),
      ("review-methods-software","Software *"),
      ("review-methods-funding","Funding *"),
      ("review-methods-conflicts-of-interest","Conflicts of interest *"),
      ("review-methods-overlapping-authorships","Overlapping authorships *"),)),
    ("Search Strategy",(("search-strategy-databases","Databases *"),
      ("search-strategy-interfaces","Interfaces *"),
      ("search-strategy-grey-literature","Grey literature *"),
      ("search-strategy-inclusion-and-exclusion-criteria","Inclusion and exclusion criteria *"),
      ("search-strategy-query-strings","Query strings *"),
      ("search-strategy-search-validation-procedure","Search validation procedure *"),
      ("search-strategy-other-search-strategies","Other search strategies *"),
      ("search-strategy-procedures-to-contact-authors","Procedures to contact authors *"),
      ("search-strategy-results-of-contacting-authors","Results of contacting authors *"),
      ("search-strategy-search-expiration-and-repetition","Search expiration and repetition *"),
      ("search-strategy-search-strategy-justification","Search strategy justification *"),
      ("search-strategy-miscellaneous-search-strategy-details","Miscellaneous search strategy details *"),)),
    ("Screening",(("screening-screening-stages","Screening stages *"),
      ("screening-screened-fields-blinding","Screened fields / blinding *"),
      ("screening-used-exclusion-criteria","Used exclusion criteria *"),
      ("screening-screener-instructions","Screener instructions *"),
      ("screening-screening-reliability","Screening reliability *"),
      ("screening-screening-reconciliation-procedure","Screening reconciliation procedure *"),
      ("screening-sampling-and-sample-size","Sampling and sample size *"),
      ("screening-screening-procedure-justification","Screening procedure justification *"),
      ("screening-data-management-and-sharing","Data management and sharing *"),
      ("screening-miscellaneous-screening-details","Miscellaneous screening details *"),)),
    ("Extraction",(("extraction-entities-to-extract","Entities to extract *"),
      ("extraction-extraction-stages","Extraction stages *"),
      ("extraction-extractor-instructions","Extractor instructions *"),
      ("extraction-extractor-masking","Extractor masking *"),
      ("extraction-extraction-reliability","Extraction reliability *"),
      ("extraction-extraction-reconciliation-procedure","Extraction reconciliation procedure *"),
      ("extraction-extraction-procedure-justification","Extraction procedure justification *"),
      ("extraction-data-management-and-sharing","Data management and sharing *"),
      ("extraction-miscellaneous-extraction-details","Miscellaneous extraction details *"),)),
    ("Synthesis and Quality Assessment",(("synthesis-and-quality-assessment-planned-data-transformation","Planned data transformations *"),
      ("synthesis-and-quality-assessment-missing-data","Missing data *"),
      ("synthesis-and-quality-assessment-data-validation","Data validation *"),
      ("synthesis-and-quality-assessment-quality-assessment","Quality assessment *"),
      ("synthesis-and-quality-assessment-synthesis-plan","Synthesis plan *"),
      ("synthesis-and-quality-assessment-criteria-for-conclusions-in","Criteria for conclusions / inference criteria *"),
      ("synthesis-and-quality-assessment-synthesist-blinding","Synthesist blinding *"),
      ("synthesis-and-quality-assessment-synthesis-reliability","Synthesis reliability *"),
      ("synthesis-and-quality-assessment-synthesis-reconciliation-pr","Synthesis reconciliation procedure *"),
      ("synthesis-and-quality-assessment-publication-bias-analyses","Publication bias analyses *"),
      ("synthesis-and-quality-assessment-sensitivity-analyses-robust","Sensitivity analyses / robustness checks *"),
      ("synthesis-and-quality-assessment-synthesis-procedure-justifi","Synthesis procedure justification *"),
      ("synthesis-and-quality-assessment-synthesis-data-management-a","Synthesis data management and sharing *"),
      ("synthesis-and-quality-assessment-miscellaneous-synthesis-det","Miscellaneous synthesis details *"),)),)}else{(
    ("Metadata",(("metadata-description","Description*"),
      ("metadata-license","License*"),
      ("metadata-subject","Subject*"),
      ("metadata-tags","Tags"),)),
    ("Overview",(("overview-research-questions-or-hypotheses","Research questions or hypotheses"),
      ("overview-foreknowledge-of-data-or-evidence","Foreknowledge of data or evidence"),
      ("overview-explanation-of-foreknowledge-and-managing-unintende","Explanation of foreknowledge and managing unintended influences (optional)"),)),
    ("Research Design",(("research-design-study-type","Study type*"),
      ("research-design-intention-for-causal-interpretation","Intention for causal interpretation (optional)"),
      ("research-design-blinding-of-experimental-treatments","Blinding of experimental treatments"),
      ("research-design-additional-blinding-during-research-or-analy","Additional blinding during research or analysis (optional)"),
      ("research-design-study-design","Study design"),
      ("research-design-randomization","Randomization (optional)"),)),
    ("Sampling",(("sampling-data-collection-procedures","Data collection procedures"),
      ("sampling-sample-size","Sample size"),
      ("sampling-sample-size-rationale","Sample size rationale (optional)"),
      ("sampling-starting-and-stopping-rules","Starting and stopping rules"),)),
    ("Variables",(("variables-manipulated-variables","Manipulated variables"),
      ("variables-measured-variables","Measured variables"),
      ("variables-indices","Indices"),)),
    ("Analysis Plan",(("analysis-plan-statistical-models","Statistical models"),
      ("analysis-plan-transformations","Transformations"),
      ("analysis-plan-inference-criteria","Inference criteria"),
      ("analysis-plan-data-inclusion-and-exclusion","Data inclusion and exclusion"),
      ("analysis-plan-missing-data","Missing data"),
      ("analysis-plan-other-planned-analysis","Other planned analysis (optional)"),)),
    ("Other",(("other-context-and-additional-information","Context and additional information"),)),)}
  let heading-title=if review{"Generalized Systematic Review Registration"}else{"OSF Preregistration"}
  block(text(size:18pt,weight:"bold",heading-title))
  if has(title) or authors.len()>0 {heading(level:1,"Metadata")}
  if has(title){heading(level:2,"Title");title}
  if authors.len()>0{heading(level:2,"Contributors");authors.join(", ")}
  show heading.where(level:1):set text(size:14pt,weight:"bold",fill:rgb("#666666"))
  show heading.where(level:2):set text(size:12pt,weight:"bold",fill:rgb("#434343"))
  for (group,items) in forms{
    if items.any(x=>has(s(x.first()))){
      if group!="Metadata" or (not has(title) and authors.len()==0){heading(group)}
      for (key,label) in items{
        sec(key,label,level:2)
      }
    }
  }
  sec("abstract","Summary")
  if has(s("body")){ans(s("body"))}
  bib("Draft references")
  sec("appendix","Additional material")

  // Filled fields belonging to another official form or attachment remain in the manuscript.
  let omitted-field-notice(keys, en, zh, tw, ko, ar, private:false) = {
    if (not private or not meta.is_blind) and keys.any(k => slots.at(k,default:none) not in (none,"",[],[ ],())) {
      let lang = meta.at("lang", default:"en")
      let code = meta.at("lang_code", default:"en")
      let notice = if lang in ("zh-TW","zh-HK","zh-Hant") { "目前匯出稿未包含已填寫的其他欄目。" + tw }
      else if code == "zh" { "当前导出件不包含已填写的其他栏目。" + zh }
      else if code == "ko" and ko != en { "현재 내보내기에 다른 양식의 입력 내용이 포함되어 있지 않습니다. " + ko }
      else if code == "ar" and ar != en { "هذا التصدير لا يتضمن محتوى النموذج الآخر. " + ar }
      else { "Content entered for another form is not included in this export. " + en }
      block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,breakable:true,text(notice))
    }
  }
  if not review {
    omitted-field-notice(
      (
      "review-methods-type-of-review",
      "review-methods-review-stages",
      "review-methods-current-review-stage",
      "review-methods-start-date",
      "review-methods-end-date",
      "review-methods-background",
      "review-methods-primary-research-question-s",
      "review-methods-secondary-research-question-s",
      "review-methods-expectations-hypotheses",
      "review-methods-dependent-variable-s-outcome-s-main-variables",
      "review-methods-independent-variable-s-intervention-s-treatme",
      "review-methods-additional-variable-s-covariate-s",
      "review-methods-software",
      "review-methods-funding",
      "review-methods-conflicts-of-interest",
      "search-strategy-databases",
      "search-strategy-interfaces",
      "search-strategy-grey-literature",
      "search-strategy-inclusion-and-exclusion-criteria",
      "search-strategy-query-strings",
      "search-strategy-search-validation-procedure",
      "search-strategy-other-search-strategies",
      "search-strategy-procedures-to-contact-authors",
      "search-strategy-results-of-contacting-authors",
      "search-strategy-search-expiration-and-repetition",
      "search-strategy-search-strategy-justification",
      "search-strategy-miscellaneous-search-strategy-details",
      "screening-screening-stages",
      "screening-used-exclusion-criteria",
      "screening-screener-instructions",
      "screening-screening-reliability",
      "screening-screening-reconciliation-procedure",
      "screening-sampling-and-sample-size",
      "screening-screening-procedure-justification",
      "screening-data-management-and-sharing",
      "screening-miscellaneous-screening-details",
      "extraction-entities-to-extract",
      "extraction-extraction-stages",
      "extraction-extractor-instructions",
      "extraction-extractor-masking",
      "extraction-extraction-reliability",
      "extraction-extraction-reconciliation-procedure",
      "extraction-extraction-procedure-justification",
      "extraction-data-management-and-sharing",
      "extraction-miscellaneous-extraction-details",
      "synthesis-and-quality-assessment-planned-data-transformation",
      "synthesis-and-quality-assessment-missing-data",
      "synthesis-and-quality-assessment-data-validation",
      "synthesis-and-quality-assessment-quality-assessment",
      "synthesis-and-quality-assessment-synthesis-plan",
      "synthesis-and-quality-assessment-criteria-for-conclusions-in",
      "synthesis-and-quality-assessment-synthesis-reliability",
      "synthesis-and-quality-assessment-synthesis-reconciliation-pr",
      "synthesis-and-quality-assessment-publication-bias-analyses",
      "synthesis-and-quality-assessment-sensitivity-analyses-robust",
      "synthesis-and-quality-assessment-synthesis-procedure-justifi",
      "synthesis-and-quality-assessment-synthesis-data-management-a",
      "synthesis-and-quality-assessment-miscellaneous-synthesis-det",
    ),
      "Choose Generalized Systematic Review under Registration type to review the systematic review fields.",
      "请将预注册类型切换为“系统综述”查看相应栏目。",
      "請將預注冊類型切換為“系統綜述”查看相應欄目。",
      "Choose Generalized Systematic Review under Registration type to review the systematic review fields.",
      "Choose Generalized Systematic Review under Registration type to review the systematic review fields.",
    )
  }
  if not review {
    omitted-field-notice(
      (
      "review-methods-overlapping-authorships",
    ),
      "Choose Generalized Systematic Review to review overlapping authorship details.",
      "请切换“系统综述”查看署名重合栏目。",
      "請切換“系統綜述”查看署名重合欄目。",
      "Choose Generalized Systematic Review to review overlapping authorship details.",
      "Choose Generalized Systematic Review to review overlapping authorship details.",
      private:true,
    )
  }
}
