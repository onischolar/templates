#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
  let m(k)=meta.at(k,default:none)
  let arg(k)=if m(k)==none {""}else{m(k)}
  let s(k)=slots.at(k,default:[])
  let exists(x)=x not in ([],none,"")
  let blind=m("is_blind")==true
  let priv(k)=if blind{""}else{arg(k)}
  let authors=meta.at("authors",default:())
  let name=if blind{""}else if authors!=none and authors.len()>0{authors.map(a=>a.at("name",default:"")).filter(n=>n!="").join("、")}else{arg("author")}
  let nil(x)={set par(first-line-indent:0pt,justify:false);x}
  let cap(x)=align(center,nil(text(font:zh-sans,weight:"bold",x)))
  let rule=0.65pt
  let font-stack=latin-serif+zh-serif
  let whole=6
  let full(x)=table.cell(colspan:whole,x)
  let at(n,x)=table.cell(colspan:n,x)
  let ident(x)=align(center,nil(x))
  let date(k)=if blind or not exists(m(k)){[年　　月　　日]}else{m(k)}
  let decision=priv("decision")
  let chosen(k)=if decision==k {[✓]} else {[]}
  set document(title:arg("title"),author:if name==""{()}else{(name,)})
  set page(paper:"a4",margin:(x:25mm,top:24mm,bottom:24mm),header:none,footer:none)
  set text(font:font-stack,size:12pt,lang:"zh",top-edge:0.9em,bottom-edge:-0.1em)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:6.5pt,spacing:6.5pt)
  show raw.where(block:true):oni-raw-block
  set heading(numbering:"1.1")
  show heading:set text(font:zh-sans,size:12pt)
  show heading:set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt)
  show figure:set align(center)
  show figure.caption:set par(first-line-indent:0pt)
  text(size:16pt,cap([医学院本科毕业论文（设计）开题答辩记录表]))
  v(15pt)
  let member(i)=([姓名],at(2,ident(priv("member"+str(i)))),[职称],at(2,ident(priv("rank"+str(i)))))
  table(columns:(111pt,1fr,35pt,66pt,1fr,34pt),inset:7pt,stroke:rule,
    align:(center+horizon,left+horizon,left+horizon,center+horizon,left+horizon,left+horizon),
    [论文题目],at(5,nil(arg("title"))),
    [学生姓名],at(2,ident(name)),[学　号],at(2,ident(priv("student_id"))),
    [指导教师姓名及职称],at(2,ident(priv("advisor"))),[专业、年级],at(2,ident(priv("program"))),
    full(cap([开　题　答　辩　会　纪　要])),
    [开题时间],at(2,ident(date("meeting_date"))),[开题地点],at(2,ident(priv("venue"))),
    full(ident([答辩小组成员])),
    ..member(1),..member(2),..member(3),
    table.cell(colspan:whole,align:left+top,breakable:true)[
      #nil([答辩中提出的主要问题及回答的简要情况记录（可另附页）：])
      #v(9pt)
      #if exists(s("abstract")) {nil([摘要]);s("abstract")}
      #if exists(s("abstract-en")) {nil([Abstract]);s("abstract-en")}
      #s("body")
      #if exists(s("appendix")){v(8pt);s("appendix")}
      #if exists(s("bibliography")){v(8pt);nil(render-bib(s("bibliography"),size:10.5pt))}
      #if not exists(s("body")){v(160pt)}
    ],
    full(nil([
      开题小组意见：同意开题（#chosen("accept")　）　　不同意开题（#chosen("decline")　）
      #linebreak()#v(9pt)
      组长签字：　　　　　　　　　　　　日期：#date("decision_date")
    ])),
  )
}
