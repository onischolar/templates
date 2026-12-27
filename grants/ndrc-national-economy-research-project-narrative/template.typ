#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:[])
  let has(v)=v!=none and v!="" and v!=[] and v!=[ ]
  let blind=meta.at("is_blind",default:false)
  let team=if blind {()} else {meta.at("authors",default:())}
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(x:75.4pt,top:99.5pt,bottom:91.8pt),
    footer-descent:18.15%,footer:context align(center,text(font:zh-sans,size:14pt,[— #counter(page).display("1") —])))
  set text(font:zh-sans,size:15pt,lang:"zh",top-edge:15pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:0pt,leading:14.4pt,spacing:14.4pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:15pt,weight:"bold")
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let step=text.size+par.leading
    if it.placement==none {block(above:step,below:step,it)}
    else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let label(t,sticky:true)=block(width:100%,above:0pt,below:14.4pt,sticky:sticky,pad(left:30pt,t))
  let frame(content0,blank-height,filled)=context {
    let natural=if filled {measure(block(width:433.5pt,content0)).height+12.5pt} else {0pt}
    block(width:100%,above:0pt,below:0pt,breakable:natural>blank-height,
      height:if natural>blank-height {auto} else {blank-height},
      stroke:.5pt,inset:(x:5.5pt,top:4.5pt,bottom:8pt),content0)
  }
  let put(c)=if has(c) {block(width:100%,above:0pt,below:14.4pt,c)}
  let body=s("body")
  frame({label([一、课题研究主要内容],sticky:has(body));put(body)},650.2pt,has(body))
  pagebreak(weak:true)
  let deliverables=s("deliverables")
  let methods=s("methods")
  frame({
    label([二、成果目标])
    label([预期形成一份总报告和若干分报告。],sticky:has(deliverables))
    put(deliverables)
    label([三、研究方法],sticky:has(methods))
    put(methods)
  },649.8pt,has(deliverables) or has(methods))
  pagebreak(weak:true)
  let p=s("plan")
  let refs=s("bibliography")
  frame({
    label([四、研究计划及完成时间],sticky:has(p))
    if has(p) {put(p)} else {v(60.6pt)}
    label([五、主要研究人员（姓名、单位、职务）],sticky:team.len() > 0)
    for a in team {
      let org=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(t=>t!="").join("；")
      let fields=(a.at("name",default:""),org,a.at("position",default:"")).filter(has)
      label(fields.join("　"),sticky:false)
    }
    if has(refs) {render-bib(refs)}
  },649.4pt,has(p) or team.len() > 0 or has(refs))
}
