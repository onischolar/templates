#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:[])
  let has(v)=v!=none and v!="" and v!=[] and v!=[ ]
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:72.1pt,right:69.2pt,top:106pt,bottom:65pt),
    background:place(top+left,dx:71.9pt,dy:35.25pt,image("asrt-mark.jpeg",width:54.75pt,height:56.25pt,fit:"stretch")))
  set text(font:latin-sans,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:0pt,leading:2.65pt,spacing:2.65pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let step=text.size+par.leading
    if it.placement==none {block(above:step,below:step,it)}
    else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  v(64.5pt)
  block(width:100%,above:0pt,below:5.5pt,sticky:true,align(center,
    text(size:14pt,weight:"bold",fill:rgb("#0070c0"),top-edge:14pt,[Part B: Proposal description])))
  block(width:100%,above:0pt,below:5.1pt,sticky:true,text(style:"italic",[
    The proposal should provide a clear and concise description and vision of the proposed network and should not exceed #strong[30 pages] (including all parts of the proposal, i.e. part A, B, C and D) and can be written either in English or Arabic. The proposal must include the following:
  ]))
  let prompt(label,description,k)={
    let v0=s(k)
    block(width:100%,above:0pt,below:5.1pt,sticky:has(v0),[#strong(label) #text(style:"italic",description)])
    if has(v0) {
      if k=="arabic-summary" {
        block(width:100%,above:0pt,below:5.1pt,{
          set text(lang:"ar",dir:rtl,top-edge:"ascender",bottom-edge:"descender")
          set par(leading:3.3pt,spacing:8.3pt,justify:false)
          align(right,v0)
        })
      } else {
        block(width:100%,above:0pt,below:5.1pt,if k=="bibliography" {render-bib(v0)} else {
          set par(spacing:7.65pt)
          v0
        })
      }
    }
  }
  prompt([B.1. English Summary:],[it should overview objectives, and activities to be done to achieve the objectives, expected tangible outcomes and impact #strong[(one page only).]],"abstract")
  prompt([B.2. Arabic Summary:],[is an understandable translation of the English summary.],"arabic-summary")
  prompt([B.3. Objectives:],[Briefly and concisely state your proposal’s main and specific objectives.],"objectives")
  prompt([B.4. nature & significance of collaboration:],[Briefly and concisely state your proposal’s main and specific objectives.],"collaboration")
  prompt([B.5. Action Plan:],[Briefly describes how your proposal will be implemented, including your general scientific approach, activities, methods, and proposal inputs. Specify the activities only to the extent needed to give a general idea of the tasks to be conducted and the findings it will yield.],"body")
  prompt([B.6. Outcomes and Impact:],[List your expected proposal’s outputs (typically tangible products, such as professional data bases, portal, participation in Int. projects and Networks, Int. publications, know-how (patent), functional prototype, studies, capacity building, ..etc.],"outcomes")
  prompt([B.7. Key References:],[List outstanding, recent and relevant literature cited in the proposal and source of given statistics],"bibliography")
}
