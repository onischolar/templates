#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let m(k,d:"")={let v=meta.at(k,default:d);if v in (none,""){d}else{v}}
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let chinese=m("document_part",d:"foreign")=="online"
  let blind=m("is_blind",d:false)
  let tr(zh,en)=if chinese {zh}else{en}
  set document(title:m("title",d:tr("研修计划","Study and Research Plan")))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:if chinese{zh-serif}else{latin-serif},size:12pt,lang:tr("zh","en"),top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:8pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:10pt,below:6pt,sticky:true)
  set figure(gap:8pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(leading:4pt,spacing:4pt)
  block(width:100%,align(center,text(size:16pt,weight:"bold",tr([研修计划],[Study and Research Plan]))))
  if m("title")!="" {block(width:100%,below:6pt,align(center,text(size:13pt,weight:"bold",m("title"))))}
  if not chinese and not blind {
    let fields=((tr("申请人","Applicant"),m("applicant")),(tr("国内单位","Home institution"),m("home_institution")),(tr("国外单位","Host institution"),m("host_institution")),(tr("国外导师","Host supervisor"),m("host_supervisor")))
    for (k,v) in fields {if v!="" {block(below:4pt,[#strong(k): #v])}}
  }
  let sections=(
    ("research-field",tr("研究方向与国内外现状","Research field and current state of research")),
    ("research-problem",tr("拟研究的科学问题","Research question")),
    ("host-choice",tr("留学国别和单位选择依据","Choice of host country and institution")),
    ("foundation",tr("研究基础与可行性","Research background and feasibility")),
    ("body",tr("研究目标、计划及实施方法","Objectives, research plan and methodology")),
    ("schedule",tr("时间进度","Timeline")),
    ("return-plan",tr("回国后工作或学习计划","Plan upon returning to China"))
  )
  for (key,lab) in sections{
    block(above:10pt,below:6pt,sticky:true,text(weight:"bold",lab))
    if has(key){s(key)}
  }
  if has("bibliography") or has("bib_manual") or slots.at("bib_entries",default:()).len()>0{
    block(above:10pt,below:6pt,sticky:true,strong(tr("参考文献","References")))
    render-bib(slots.bibliography,size:11pt,leading:5pt,entry-spacing:5pt)
  }
  if has("appendix"){s("appendix")}
  if not chinese and not blind {
    let scheme=m("scheme",d:"joint")
    let signature(k,name)={
      block(sticky:true,above:20pt,[#k #name])
      v(24pt)
      line(length:55%,stroke:0.5pt)
      block(above:6pt,[Date: #m("date")])
    }
    if scheme!="no_host" {signature([Host supervisor signature],m("host_supervisor"))}
    if scheme=="joint" {signature([Home supervisor signature],m("home_supervisor"))}
    if scheme=="no_host" {signature([Home nominating institution approval and signature],m("home_institution"))}
  }
}
