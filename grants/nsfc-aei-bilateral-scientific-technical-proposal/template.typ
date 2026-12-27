#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:[])
  let has(v)=v!=none and v!="" and v!=[] and v!=[ ]
  let blind=meta.at("is_blind",default:false)
  let get(k)=if blind and k in ("team-results","spanish-resources","chinese-resources") {[]} else {s(k)}
  let sans=latin-sans
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:71pt,right:65.3pt,top:88.1pt,bottom:48pt),
    background:context {
      let first=counter(page).get().first()==1
      place(top+left,dx:70.4pt,dy:5.6pt,image("nsfc-mark.png",
        width:if first {60.8pt} else {68.6pt},height:if first {60.9pt} else {68.7pt}))
      place(top+left,dx:372.85pt,dy:5.6pt,image("aei-wordmark.jpeg",width:130.1pt,height:39.65pt))
      place(top+left,dx:511.75pt,dy:5.6pt,image("spain-mark.jpeg",width:28.65pt,height:39.7pt))
    },
    footer-descent:39%,footer:context {
      set text(font:sans,size:10pt,fill:rgb("#7f7f7f"),lang:"es",top-edge:10pt,bottom-edge:0pt)
      let page-n=counter(page).display("1")
      let page-total=counter(page).final().first()
      block(width:100%,above:0pt,below:0pt,{
        line(length:464.3pt,stroke:.45pt+rgb("#9d9d9d"))
        pad(left:5.4pt,right:0pt,[Memoria Científico-Técnica. Proyectos individuales#h(1fr)Pag #page-n de #page-total])
      })
    })
  set text(font:sans,size:11pt,lang:"en",top-edge:11pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:0pt,leading:4.15pt,spacing:4.15pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let step=text.size+par.leading
    if it.placement==none {block(above:step,below:step,it)}
    else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let pos(num,t,indent,offset:0pt,n-style:"italic",t-weight:"regular",below:15.15pt,above:0pt)=block(width:100%,sticky:true,breakable:false,above:above,below:below,pad(left:offset,
      grid(columns:(indent,1fr),gutter:0pt,align:top+left,
        text(num,style:n-style,weight:t-weight),
        text(t,style:"italic",weight:t-weight))))
  let section(num,t,below:16.5pt,above:0pt)=pos(num,t,18pt,offset:3.3pt,t-weight:"bold",below:below,above:above)
  let write(v)=if has(v) {block(width:100%,above:0pt,below:15.15pt,v)}
  let question(num,t,k,impact:false)={
    pos(num,t,if impact {36pt} else {18pt},offset:if impact {3.3pt} else {0pt},n-style:if impact {"normal"} else {"italic"},below:if has(get(k)) {5pt} else {15.15pt})
    write(get(k))
  }
  section([2.],[JUSTIFICATION AND CONTRIBUTION OF THE BILATERAL COLLABORATION, INCLUDING THE COMPLEMENTARITY OF THE COLLABORATION],below:if has(get("body")) {5pt} else {32pt})
  write(get("body"))
  section([3.],[JUSTIFICATION AND NOVELTY OF THE PROPOSAL])
  question([3.1],[Research significance and scientific basis of the project.],"significance")
  question([3.2],[State of the art.],"state-of-art")
  question([3.3],[Adequacy of characteristics and the purpose of selected modality.],"modality")
  question([3.4],[Justification and expected contribution of the project to the generation of knowledge on the theme of the proposal. (including the starting hypothesis)],"hypothesis")
  section([4.],[OBJECTIVES, METHODOLOGY AND WORK PLAN])
  question([4.1],[General and specific objectives.],"objectives")
  question([4.2],[Research content and key scientific issues to be addressed.],"research-content")
  question([4.3],[Description of the research plan, methodology, technical approach and feasibility analysis.],"methods")
  question([4.4],[Work plan, collaboration mode (project setup, research focus, division of work) and schedule.],"workplan")
  question([4.5],[Identification of critical points and contingency plan.],"contingency")
  question([4.6],[Strengths and features of both sides, previous results of the team in the theme of the proposal.],"team-results")
  pos([4.7],[Human, material, equipment, technology and funding resources available for the execution of the Project; lacking experimental conditions and proposed solutions (including plans for utilizing facilities in other institutions)],18pt)
  for (caption,k) in (([Spanish team],"spanish-resources"),([Chinese team],"chinese-resources")) {
    block(width:100%,above:0pt,below:if has(get(k)) {5pt} else {15.15pt},sticky:true,pad(left:35.3pt,caption))
    if has(get(k)) {pad(left:35.3pt,write(get(k)))}
  }
  section([5.],[EXPECTED IMPACT OF THE RESULTS],below:18.3pt)
  question([5.1.],[Expected impact on the generation of scientific-technical knowledge in the thematic area of the proposal.],"scientific-impact",impact:true)
  question([5.2.],[Social and economic impact of the expected results.],"social-impact",impact:true)
  question([5.3.],[Plan for scientific communication and internationalization of the results (indicate the forecast of open access publications).],"communication",impact:true)
  question([5.4.],[Plan for scientific communication & internationalization of the results and dissemination of the results to the most relevant groups for the theme of the project and to society in general differentiating.],"dissemination",impact:true)
  block(width:100%,above:0pt,below:18.3pt,sticky:true,text(style:"italic",weight:"bold",[In cases where it is applicable]))
  question([5.5.],[Transfer plan and valorization of results, differentiating, if necessary, in Spain and in China],"transfer",impact:true)
  question([5.6.],[Summary of the management plan for the planned data],"data-plan",impact:true)
  question([5.7.],[Effects of gender inclusion in the content of the proposal],"gender-inclusion",impact:true)
  let refs=s("bibliography")
  if has(refs) {render-bib(refs)}
}
