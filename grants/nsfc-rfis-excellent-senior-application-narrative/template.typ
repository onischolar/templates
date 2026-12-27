#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
  show std.heading: set text(size:14pt)
 set document(title:meta.title,author:())
 set page(paper:"a4",margin:(x:90pt,y:72pt))
 set text(font:latin-serif,size:14pt,lang:"en",top-edge:14pt,bottom-edge:0pt)
 set par(leading:7pt,spacing:7pt,justify:true)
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
 let fixed(body,first:false,pitch:22pt,sticky:false)=block(width:100%,above:0pt,below:pitch - 14pt,sticky:sticky,breakable:false,{
  set par(leading:pitch - 14pt,spacing:pitch - 14pt)
  [#h(if first{0pt}else{28.35pt})#body]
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
  text(weight:"bold",fill:black,"than 1");
  text(weight:"bold",fill:black,"8");
  text(weight:"bold",fill:black," pages");
  text(weight:"bold",fill:black,".")
 },first:true,pitch:22pt,sticky:false)
 fixed([#text(weight:"bold",fill:blue,"1. Major academic ")#text(weight:"bold",fill:blue,"achievements")],first:false,pitch:22pt,sticky:true)
 fixed({
  text(weight:"regular",fill:blue,"This part should focus on the ");
  text(weight:"regular",fill:blue,"novelty");
  text(weight:"regular",fill:blue," and scientific value of the ");
  text(weight:"regular",fill:blue,"previous ");
  text(weight:"regular",fill:blue,"research achievements");
  text(weight:"regular",fill:blue," and personal contributions to the specific research field");
  text(weight:"regular",fill:blue,". ");
  text(weight:"regular",fill:blue,"（");
  text(weight:"regular",fill:blue,"For applicants who selected the division codes T01~T04, the interdisciplinary features");
  text(weight:"regular",fill:blue," of the previous research achievements should be clarified.");
  text(weight:"regular",fill:blue,"）")
 },first:false,pitch:21pt,sticky:has(val("achievements")))
 if has(val("achievements")){block(width:100%,above:5pt,below:5pt,narrative(text(fill:black,val("achievements"))))}
 v(22pt)
 fixed([#text(weight:"bold",fill:blue,"2. ")#text(weight:"bold",fill:blue,"Research contents")],first:false,pitch:22pt,sticky:true)
 fixed({
  text(weight:"regular",fill:blue,"This part");
  text(weight:"regular",fill:blue," specifies the");
  text(weight:"regular",fill:blue," proposed research");
  text(weight:"regular",fill:blue," in details, including the specific aims, r");
  text(weight:"regular",fill:blue,"esearch approach and methodology, ");
  text(weight:"regular",fill:blue,"scientific value ");
  text(weight:"regular",fill:blue,"and novelty, as well as");
  text(weight:"regular",fill:blue," feasibility an");
  text(weight:"regular",fill:blue,"alysis.");
  text(weight:"regular",fill:blue,"（");
  text(weight:"regular",fill:blue,"For applicants who select the division codes T01~T04, the interdisciplinary features of the proposed research should be clarified.");
  text(weight:"regular",fill:blue,"）")
 },first:false,pitch:21pt,sticky:has(val("body")))
 if has(val("body")){block(width:100%,above:5pt,below:5pt,narrative(text(fill:black,val("body"))))}
 v(22pt)
 fixed([#text(weight:"bold",fill:blue,"3.")#text(weight:"bold",fill:blue,"Other issues that should be specified")],first:false,pitch:22pt,sticky:true)
 fixed({
  text(weight:"bold",fill:blue,"(1) ");
  text(weight:"bold",fill:blue,"Have you applied for other NSFC programs this year?");
  text(weight:"regular",fill:blue," (If so, please list the programs and project titles and explain the differences and connections between those projects and this proposal.)")
 },first:false,pitch:22pt,sticky:has(val("other-applications")))
 if has(val("other-applications")){block(width:100%,above:5pt,below:5pt,narrative(text(fill:black,val("other-applications"))))}
 v(22pt)
 fixed({
  text(weight:"bold",fill:blue,"(2) Are you currently undertaking any research projects related to this proposed study?");
  text(weight:"regular",fill:blue," (If so, please list the tit");
  text(weight:"regular",fill:blue,"le and grant number of the research projects, your role in the projects, source of funding, starting and ending dates, and connection with this proposal.)")
 },first:false,pitch:22pt,sticky:has(val("related-projects")))
 if has(val("related-projects")){block(width:100%,above:5pt,below:5pt,narrative(text(fill:black,val("related-projects"))))}
 v(22pt)
 fixed({
  text(weight:"bold",fill:blue,"(3) Have you (as PI or as participant) submitted applications to NSFC from more than one host instit");
  text(weight:"bold",fill:blue,"ution in the same year?");
  text(weight:"regular",fill:blue," (If so, please list the program, title, and host institution of theapplications you submitted (as PI or as participant), and explain why you submitted the applications from differenthost institutions.)")
 },first:false,pitch:22pt,sticky:has(val("application-institutions")))
 if has(val("application-institutions")){block(width:100%,above:5pt,below:5pt,narrative(text(fill:black,val("application-institutions"))))}
 v(22pt)
 fixed({
  text(weight:"bold",fill:blue,"(4) Do you have any on-going ");
  text(weight:"bold",fill:blue,"NSFC grants applied through otherhost institutions?");
  text(weight:"regular",fill:blue," (If so, please list the grant number, program andtitle, host institution, starting and ending dates of the on-going grants, and explain why you applied through different institutions.)")
 },first:false,pitch:22pt,sticky:has(val("ongoing-grants")))
 if has(val("ongoing-grants")){block(width:100%,above:5pt,below:5pt,narrative(text(fill:black,val("ongoing-grants"))))}
 v(22pt)
 fixed([#text(weight:"bold",fill:blue,"(5) Othe")#text(weight:"bold",fill:blue,"r")#text(weight:"bold",fill:blue," things to be specified.")],first:false,pitch:22pt,sticky:has(val("other")))
 if has(val("other")){block(width:100%,above:5pt,below:5pt,narrative(text(fill:black,val("other"))))}
 if (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(slots.bibliography)}
}
