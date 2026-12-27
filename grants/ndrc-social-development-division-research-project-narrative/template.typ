#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:[])
  let has(v)=v!=none and v!="" and v!=[] and v!=[ ]
  let blind=meta.at("is_blind",default:false)
  let authors=if blind {()} else {meta.at("authors",default:())}
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:61pt,right:64.3pt,top:72.3pt,bottom:72.2pt),
    header-ascent:24%,header:pad(left:29pt,line(length:415.2pt,stroke:.45pt)),footer-descent:6.7%,
    footer:context pad(left:164.7pt,text(font:latin-serif,size:9pt,counter(page).display("1"))))
  set text(font:zh-sans,size:14pt,lang:"zh",top-edge:14pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:0pt,leading:10.9pt,spacing:10.9pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let step=text.size+par.leading
    if it.placement==none {block(above:step,below:step,it)}
    else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let label(v,step:24.9pt)=block(width:100%,sticky:true,above:0pt,below:step - 14pt,v)
  let frame(content,min-height,filled)=block(width:100%,height:if filled {auto} else {min-height},breakable:filled,
    above:0pt,below:0pt,inset:(left:5.4pt,right:5.4pt,top:10.6pt,bottom:10.6pt),stroke:.5pt,content)
  let body=s("body")
  let refs=s("bibliography")
  let sig=s("significance")
  let methods=s("methods")
  let schedule=s("schedule")
  let outcomes=s("outcomes")
  let completion=meta.at("completion_date",default:"")
  pad(left:1.8pt,right:-1.5pt,frame({label([一、项目研究目的和意义]);if has(sig) {sig}},531.4pt,has(sig)))
  pagebreak(weak:true)
  frame({
    label([二、项目主要内容和研究方法])
    label([1、项目主要内容])
    if has(body) {body} else if not has(methods) and not has(refs) {v(281pt)}
    label([2、研究方法])
    if has(methods) {methods}
    if has(refs) {render-bib(refs)}
  },697.3pt,has(body) or has(methods) or has(refs))
  pagebreak(weak:true)
  frame({
    label([三、项目研究进度计划])
    if has(schedule) {schedule;v(16pt)} else {v(516.7pt)}
    label([四、项目完成日期和预期成果],step:31.7pt)
    label([1、完成日期：#completion])
  },677.7pt,has(schedule))
  pagebreak(weak:true)
  frame({
    if not has(outcomes) {v(72pt)}
    label([2、预期成果])
    if has(outcomes) {outcomes}
  },223.9pt,has(outcomes))
  let entry(a)=(
    a.at("name",default:""),
    a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(x=>x!="").join("；"),
    a.at("position",default:""),
    a.at("research_area",default:""),
    a.at("project_task",default:""),
  )
  let lead=authors.at(0,default:(:))
  let contributors=if authors.len()<=1 {()} else {authors.slice(1)}
  let rows=(a,n)=>a.map(entry).flatten()+range(calc.max(0,n - a.len())*5).map(_=>[])
  let grid(list,n)={
    set text(font:zh-strong,size:12pt,top-edge:12pt)
    set par(leading:7pt,spacing:7pt,justify:false)
    table(columns:(54pt,120.9pt,73.4pt,112.6pt,107.2pt),align:center+horizon,stroke:.5pt,
      rows:(35.4pt,) + list.map(a=>if has(a.at("name",default:"")) {auto} else {29.7pt}) + range(calc.max(0,n - list.len())).map(_=>29.7pt),inset:(x:2pt,y:8.85pt),
      table.header([姓名],[单位],[职务/职称],[研究方向或领域],[承担任务]),
      ..rows(list,n))
  }
  block(above:0pt,below:0pt,pad(left:5.3pt,right:-3.4pt,{
    block(above:0pt,below:0pt,sticky:true,stroke:.5pt,width:100%,inset:(x:5.5pt,y:10.6pt),[五、项目负责人及主要参加人员])
    block(above:0pt,below:0pt,sticky:true,stroke:.5pt,width:100%,inset:(x:5.5pt,y:8.8pt),[1、项目负责人])
    grid((lead,),3)
    block(above:0pt,below:0pt,sticky:true,stroke:.5pt,width:100%,inset:(x:5.5pt,y:8.8pt),[2、主要参加人员])
    grid(contributors,12)
  }))
  pad(left:29.1pt,text(size:12pt,[注：本表如不够填写，可加另页。]))
}
