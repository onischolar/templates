#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
  show std.heading: set text(size:14pt)
 set document(title:meta.title,author:())
 set page(paper:"a4",margin:(x:90pt,y:72pt))
 set text(font:latin-serif,size:14pt,lang:"en",top-edge:14pt,bottom-edge:0pt)
 set par(leading:8pt,spacing:8pt,justify:true)
 let blue=rgb("#0070c0")
 let val(k)=slots.at(k,default:[])
 let has(x)=x!=none and x!=[] and x!=[ ] and x!=""
  let narrative(x)={
    set par(first-line-indent:(amount:.5in,all:true))
    show heading:set par(first-line-indent:0pt)
    show figure:set par(first-line-indent:0pt)
    show table.cell:set par(first-line-indent:0pt)
    x
  }
 let fixed(body,indent:28.35pt,base:0pt,sticky:false,after:0pt)=block(width:100%,above:0pt,below:8pt+after,sticky:sticky,breakable:false,inset:(left:base),{
  set par(leading:8pt,spacing:8pt)
  [#h(indent)#body]
 })
 show figure.where(kind:image):it=>context{
  let gap=text.size+par.leading
  if it.placement==none {block(above:gap,below:gap,it)}
  else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
 }
 block(width:100%,align(center,text(size:18pt,weight:"regular","Research Proposal (2026 Edition)")))
 v(12pt)
 fixed({
   text(weight:"bold",fill:black,"Please elaborateyour research proposal following the outlines printed in bold. Please do not delete or change the headings and the text in brackets. The proposal should be ");
   text(weight:"bold",fill:black,"no more ");
   text(weight:"bold",fill:black,"than ");
   text(weight:"bold",fill:black,"18");
   text(weight:"bold",fill:black," pages");
   text(weight:"bold",fill:black,".")
  },indent:0pt,base:0pt,sticky:false,after:0pt)
 fixed([#text(weight:"regular",fill:blue,"1.Project summary")],indent:14pt,base:0pt,sticky:true,after:11pt)
 fixed({
   text(weight:"regular",fill:blue,"(1)");
   text(weight:"regular",fill:blue,"Project ");
   text(weight:"regular",fill:blue,"rationale ");
   text(weight:"regular",fill:blue,"(including research ");
   text(weight:"regular",fill:blue,"state-of-the-art, ");
   text(weight:"regular",fill:blue,"research significance");
   text(weight:"regular",fill:blue," and prospect");
   text(weight:"regular",fill:blue," of ");
   text(weight:"regular",fill:blue,"the ");
   text(weight:"regular",fill:blue,"proposed study. A list of references should be provided.)")
  },indent:20.45pt,base:5.5pt,sticky:has(val("body")),after:0pt)
 if has(val("body")){block(width:100%,above:5pt,below:5pt,narrative(text(fill:black,val("body"))))}
 if (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(slots.bibliography)}
 v(22pt)
 fixed({
   text(weight:"regular",fill:blue,"(2)");
   text(weight:"regular",fill:blue,"Project description, objectives, and the ");
   text(weight:"regular",fill:blue,"key ");
   text(weight:"regular",fill:blue,"scientific ");
   text(weight:"regular",fill:blue,"questions.")
  },indent:27.45pt,base:0pt,sticky:has(val("objectives")),after:0pt)
 if has(val("objectives")){block(width:100%,above:5pt,below:5pt,narrative(text(fill:black,val("objectives"))))}
 v(22pt)
 fixed({
   text(weight:"regular",fill:blue,"(3) ");
   text(weight:"regular",fill:blue,"Research approach and methodology, ");
   text(weight:"regular",fill:blue,"as well as");
   text(weight:"regular",fill:blue," feasibility analysis");
   text(weight:"regular",fill:blue,". ")
  },indent:27.45pt,base:0pt,sticky:has(val("methodology")),after:0pt)
 if has(val("methodology")){block(width:100%,above:5pt,below:5pt,narrative(text(fill:black,val("methodology"))))}
 v(22pt)
 fixed({
   text(weight:"regular",fill:blue,"(4)Originality and innovative aspects of the proposed study.")
  },indent:27.45pt,base:0pt,sticky:has(val("innovation")),after:0pt)
 if has(val("innovation")){block(width:100%,above:5pt,below:5pt,narrative(text(fill:black,val("innovation"))))}
 v(22pt)
 fixed({
   text(weight:"regular",fill:blue,"(");
   text(weight:"regular",fill:blue,"5) ");
   text(weight:"regular",fill:blue,"An");
   text(weight:"regular",fill:blue,"nual research plan and expected results.")
  },indent:27.45pt,base:0pt,sticky:has(val("annual-plan")),after:0pt)
 if has(val("annual-plan")){block(width:100%,above:5pt,below:5pt,narrative(text(fill:black,val("annual-plan"))))}
 v(22pt)
 fixed({
   text(weight:"bold",fill:blue,"2.");
   text(weight:"regular",fill:blue,"Other issues that should be specified")
  },indent:28.35pt,base:0pt,sticky:true,after:4.4pt)
 fixed({
   text(weight:"regular",fill:blue,"(1) ");
   text(weight:"regular",fill:blue,"Have you applied for other NSFC ");
   text(weight:"regular",fill:blue,"programs this year?");
   text(weight:"regular",fill:blue," (If so, please list the programs and project titles and explain the differences and connections between those projects and this proposal.)")
  },indent:28.35pt,base:0pt,sticky:has(val("other-applications")),after:4.4pt)
 if has(val("other-applications")){block(width:100%,above:5pt,below:5pt,narrative(text(fill:black,val("other-applications"))))}
 v(22pt)
 fixed({
   text(weight:"regular",fill:blue,"(2) Are you currently undertaking any research projects related to this proposed study? (If so, ");
   text(weight:"regular",fill:blue,"please list the title and grant number of the ");
   text(weight:"regular",fill:blue,"research projects, your role in the projects, source of funding, starting and ending dates, and connection with this proposal.)")
  },indent:28.35pt,base:0pt,sticky:has(val("related-projects")),after:0pt)
 if has(val("related-projects")){block(width:100%,above:5pt,below:5pt,narrative(text(fill:black,val("related-projects"))))}
 v(22pt)
 fixed({
   text(weight:"regular",fill:blue,"(3)Have you (as PI or as participant) submitted applications to NSFC from more ");
   text(weight:"regular",fill:blue,"than one host institution in the same year? (if so, please list the program, title, and host institution of theapplications you submitted (as PI or as participant), and explain why you submitted the applications from differenthost institutions.)")
  },indent:28.35pt,base:0pt,sticky:has(val("application-institutions")),after:0pt)
 if has(val("application-institutions")){block(width:100%,above:5pt,below:5pt,narrative(text(fill:black,val("application-institutions"))))}
 v(22pt)
 fixed({
   text(weight:"regular",fill:blue,"(4)Do you");
   text(weight:"regular",fill:blue," have any on-going NSFC grants applied through otherhost institutions? (if so, please list the grant number, program andtitle, host institution, starting and ending dates of the on-going grants, and explain why you applied through different institutions.)")
  },indent:28.35pt,base:0pt,sticky:has(val("ongoing-grants")),after:0pt)
 if has(val("ongoing-grants")){block(width:100%,above:5pt,below:5pt,narrative(text(fill:black,val("ongoing-grants"))))}
 v(22pt)
 fixed({
   text(weight:"regular",fill:blue,"(5)Othe");
   text(weight:"regular",fill:blue,"r");
   text(weight:"regular",fill:blue," things to be specified.")
  },indent:28.35pt,base:0pt,sticky:has(val("other")),after:0pt)
 if has(val("other")){block(width:100%,above:5pt,below:5pt,narrative(text(fill:black,val("other"))))}
}
