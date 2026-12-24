#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  set page(paper:"a4",margin:(left:23pt,right:28.3pt,top:56.7pt,bottom:57pt),header:none,
    footer:context {
      let n=counter(page).get().first()
      align(if calc.odd(n){right}else{left},block(inset:(left:14.5pt,right:0pt),text(font:latin-serif,size:12pt)[— #n —]))
    },footer-descent:13%)
  set text(font:zh-serif,lang:"zh",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  set table(align:left+top,stroke:(_,y)=>(top:if y==0{.9pt}else{none},bottom:if y==0{.5pt}else{none}))
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:4pt,below:4pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:533pt,it)).height<=180pt {block(breakable:false,it)} else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let raw(k)=slots.at(k,default:[])
  let has(k)=raw(k) not in (none,[],[ ],"") and measure(block(width:533pt,raw(k))).height>.1pt
  let pick(k)=meta.at(k,default:"")
  let project=pick("project_title")
  let doc-title=pick("title")
  let title=if project in (none,""){if doc-title in (none,""){""}else{doc-title}}else{project}
  set document(title:title,author:())
  let code=pick("topic_code")
  let topic=pick("topic_content")
  let level=pick("review_level")
  let cols=table(columns:(60.7pt,90.8pt),rows:31.2pt,stroke:1pt,inset:0pt,align:center+horizon,
    text(size:12pt,weight:"bold")[参评级别],text(size:12pt,weight:"bold",if level in (none,""){[重点/一般]}else{level}))
  let title-line=text(font:zh-sans,size:16pt)[课题名称：#if title==""{box(width:158.2pt,height:0pt,stroke:(bottom:.8pt))}else{title}#text(size:12pt)[（不超过35个字）]]
  let extra=calc.max(0pt,measure(block(width:539pt,title-line)).height - 16pt)
  let topic-line=text(font:zh-sans,size:16pt)[选题序号：#if code in (none,""){box(width:20.7pt,height:0pt,stroke:(bottom:.8pt))}else{code}　选题内容：#if topic not in (none,""){topic}]
  let extra-topic=calc.max(0pt,measure(block(width:539pt,topic-line)).height - 16pt)
  block(width:100%,height:185.25pt+extra+extra-topic,above:0pt,below:0pt,{
    place(top+right,dx:-3.6pt,dy:-1.3pt,cols)
    place(top+center,dy:51.7pt,text(size:18pt,weight:"bold")[设计与论证活页])
    place(top+left,dx:3.5pt,dy:99.8pt,block(width:539pt,title-line))
    place(top+left,dx:3.5pt,dy:131pt+extra,block(width:539pt,topic-line))
    place(top+left,dx:11.5pt,dy:162.6pt+extra+extra-topic,
      text(font:zh-fangsong,size:15pt)[设计与论证报告（8000字以内，不得出现课题组单位及人员名字等相关信息）])
  })
  let refs=slots.at("bib_entries",default:()).len()>0 or raw("bibliography") not in (none,[],[ ],"")
  let refs-body={
    if has("literature"){raw("literature");parbreak()}
    if refs{render-bib(raw("bibliography"),size:12pt,leading:8pt,entry-spacing:8pt)}
  }
  let band(label,height:24pt,top:3pt,bottom:.5pt)=block(width:100%,height:height,above:0pt,below:0pt,
    inset:(left:5.5pt,right:5.5pt,top:top),stroke:(left:.5pt,right:.5pt,top:.5pt,bottom:bottom),sticky:true,label)
  let area(c,min,used,bottom:none)={
    if used{
      block(width:100%,above:0pt,below:0pt,breakable:true,inset:(x:5.5pt,y:5pt),
        stroke:(left:.5pt,right:.5pt,bottom:bottom),c)
    }else{
      block(width:100%,height:min,above:0pt,below:0pt,breakable:false,stroke:(left:.5pt,right:.5pt,bottom:bottom),[])
    }
  }
  band([一、课题的核心概念及其界定],height:24.5pt,top:6.8pt)
  area(raw("concept"),180.5pt,has("concept"))
  band([二、国内外同一研究领域现状与研究的价值],height:25pt,top:3.8pt)
  area(refs-body,306.5pt,has("literature") or refs,bottom:.5pt)
  pagebreak(weak:true)
  band([],height:18.5pt)
  band([三、研究设计],height:21.5pt)
  band([1.研究的目标、内容与重点],height:21.5pt,top:2pt)
  area(raw("body"),216.5pt,has("body"))
  band([2.研究的思路、过程与方法],height:23.3pt)
  area(raw("methods"),198.5pt,has("methods"))
  band([3.主要观点与创新之处],height:21.5pt,top:2pt)
  area(raw("innovation"),198.5pt,has("innovation"),bottom:.5pt)
  pagebreak(weak:true)
  band([四、预期研究成果],height:31.8pt,top:10.5pt)
  let data=pick("outcome_rows")
  let lines=if data in (none,""){()}else{data.split("\n").filter(x=>x!="")}
  let values=lines.map(x=>{
    let v=x.split("|")
    range(4).map(i=>v.at(i,default:""))
  })
  let cells=(values+range(calc.max(0,5-values.len())).map(i=>("","","",""))).flatten()
  table(columns:(264.6pt,68.4pt,75.6pt,1fr),rows:if lines.len()==0 {31.1pt}else{auto},
    stroke:.5pt,inset:5.5pt,align:left+top,
    table.header([成果名称],[成果形式],[完成时间],[负责人]),..cells.map(a=>if a=="" and lines.len()>0 {box(height:20.1pt)}else{a}))
  band([五、完成研究任务的可行性分析（包括：①课题组核心成员的学术或学科背景、研究经历、研究能力、研究成果；②围绕本课题所开展的前期准备工作，包括文献搜集工作、调研工作等；③完成研究任务的保障条件，包括研究资料的获得、研究经费的筹措、研究时间的保障等。）],height:59.5pt,top:1pt)
  area(raw("feasibility"),414.5pt,has("feasibility"),bottom:.5pt)
  block(width:100%,above:4pt,below:0pt,inset:(left:5.5pt),[注：页数不够可增加。])
}
