#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, breakable: false, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  let m(k)=meta.at(k,default:none)
  let arg(k)=if m(k)==none{""}else{m(k)}
  let s(k)=slots.at(k,default:[])
  let exists(x)=x not in ([],none,"")
  let blind=m("is_blind")==true
  let priv(k)=if blind{""}else{arg(k)}
  let authors=meta.at("authors",default:())
  let name=if blind{""}else if authors!=none and authors.len()>0{authors.map(a=>a.at("name",default:"")).filter(n=>n!="").join("、")}else{arg("author")}
  let nil(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,nil(x))
  let tx(x,size:12pt,bold:false,font:zh-sans)=text(x,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  let line=0.65pt
  let argn(k,n)=arg(k+str(n))
  let pbreak()=pagebreak(weak:true)
  set document(title:arg("title"),author:if name==""{()}else{(name,)})
  set page(paper:"a4",margin:(left:25mm,right:20mm,top:20mm,bottom:20mm),header:none,footer:none)
  set text(font:zh-sans+latin-serif,size:12pt,lang:"zh",top-edge:0.9em,bottom-edge:-0.1em)
  set par(leading:3.6pt,spacing:3.6pt,justify:true,first-line-indent:(amount:2em,all:true))
  show raw.where(block:true):oni-raw-block
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
  show figure:set align(center)
  show figure.caption:set par(first-line-indent:0pt)
  if not blind{
    page[
      #v(86pt)
      #mid(tx([实 验 报 告 册],size:42pt,bold:true))
      #v(1fr)
      #v(45pt)
      #pad(left:63pt,right:20pt,grid(columns:(68pt,1fr),column-gutter:0pt,row-gutter:16.2pt,
        tx([课程名称],size:15pt,bold:true,font:zh-serif),nil(tx(arg("course"),size:15pt,font:zh-serif)),
        tx([专　　业],size:15pt,bold:true,font:zh-serif),nil(tx(priv("major"),size:15pt,font:zh-serif)),
        tx([班　　级],size:15pt,bold:true,font:zh-serif),nil(tx([#underline(if exists(priv("cohort")) {priv("cohort")}else{[　　　　　]})级　#underline(if exists(priv("class_name")){priv("class_name")}else{[　　　　]})班],size:15pt,font:zh-serif)),
        tx([姓　　名],size:15pt,bold:true,font:zh-serif),nil(tx(name,size:15pt,font:zh-serif)),
        tx([学　　号],size:15pt,bold:true,font:zh-serif),nil(tx(priv("student_id"),size:15pt,font:zh-serif))))
      #v(1fr)
      #mid(tx([航空宇航与机械实验教学中心],size:16pt))
      #v(78pt)
    ]
    page[
      #v(43pt)
      #mid(tx([实验课程成绩汇总],size:24pt,bold:true))
      #v(15pt)
      #let row(x)=block(height:45.25pt,inset:(y:0pt),align(horizon,mid(tx(x,size:18pt,bold:true))))
      #let long-label(a,b)=block(height:91pt)[#nil(tx(a,size:18pt,bold:true))#v(1fr)#nil(tx(b,size:18pt,bold:true))]
      #let labels=([序号],[实验项目名称],[实验成绩])
      #let results=range(1,7).map(i=>(row([实验#numbering("一",i)]),mid(argn("project",i)),mid(priv("grade"+str(i))))).flatten()
      #table(columns:(30.5mm,1fr,37mm),align:center+horizon,inset:(x:0pt,y:1pt),stroke:line,
        ..labels.map(row),..results,row([实验考试]),[],mid(priv("exam")),
        table.cell(align:left+horizon,inset:(x:2pt,y:3pt),long-label([学期总评],[成绩])),table.cell(colspan:2,mid(priv("total_grade"))),
        table.cell(align:left+horizon,inset:(x:2pt,y:3pt),long-label([指导教师],[签字])),table.cell(colspan:2,[]),
        block(height:54pt,align(horizon,mid(tx([备注],size:18pt,bold:true)))),table.cell(colspan:2,mid(priv("grade_note"))))
    ]
  }
  let limit=if exists(m("edition_count")){int(m("edition_count"))}else{4}
  let writing-cell(label,value,minheight,plain:false,usable:458pt)=table.cell(align:left+top,breakable:true)[
    #nil(label)
    #if exists(value){
      v(7pt);value
      if plain {
        context {
          let used=measure(block(width:usable,value)).height
          v(calc.max(0pt,minheight - 19pt - used))
        }
      }
    }else{v(minheight - 12pt)}
  ]
  let embedded=[
    #if exists(s("abstract")){nil([摘要]);s("abstract");v(7pt)}
    #if exists(s("abstract-en")){nil([Abstract]);s("abstract-en");v(7pt)}
    #s("body")
    #if exists(s("appendix")){v(7pt);s("appendix")}
    #if exists(s("bibliography")){v(7pt);nil([参考文献]);nil(render-bib(s("bibliography"),size:10.5pt))}
  ]
  for i in range(1,limit+1){
    pbreak()
    page(margin:(left:31.7mm,right:15mm,y:25.4mm))[
      #v(9pt)
      #mid(tx([实 验 预 习],size:22pt,bold:true))
      #v(14pt)
      #grid(columns:(165pt,1fr),column-gutter:7pt,nil([实验项目　#underline(if exists(argn("project",i)){argn("project",i)}else{[　　　　　　　]})]),nil([日期　#argn("date",i)]))
      #v(15pt)
      #table(columns:(1fr,),inset:6pt,stroke:line,
        writing-cell([一、实验目的与要求],argn("purpose",i),186.4pt,plain:true,usable:450pt),
        writing-cell([二、实验内容],argn("preview",i),419.95pt,plain:true,usable:450pt))
    ]
    page(margin:(left:25mm,right:15mm,y:20mm))[
      #v(22pt)
      #mid(tx([实　验　报　告],size:22pt))
      #v(14pt)
      #pad(left:35pt,grid(columns:(174pt,1fr),column-gutter:7pt,nil([实验项目　#underline(if exists(argn("project",i)){argn("project",i)}else{[　　　　　　　]})]),nil([日 期：#argn("date",i)])))
      #v(11pt)
      #let o=if i==1 and ("abstract","abstract-en","body","bibliography","appendix").any(k=>exists(s(k))){[ #argn("raw",i)#v(6pt)#embedded ]}else{argn("raw",i)}
      #table(columns:(1fr,),inset:6pt,stroke:line,
        writing-cell([一、实验仪器（名称、型号、编号）],argn("instruments",i),93.05pt,plain:true),
        writing-cell([二、实验原理分析与实验方案设计],argn("principles",i),536.8pt,plain:true),
        writing-cell([三、实验步骤],argn("steps",i),381.05pt,plain:true),
        writing-cell([四、原始数据（现象）记录],o,311.05pt,plain:i!=1),
        writing-cell([五、实验数据处理与分析],argn("analysis",i),481.4pt,plain:true),
        writing-cell([六、问题分析],argn("questions",i),106.2pt,plain:true),
        table.cell(breakable:true)[#nil([七、成绩及评语：#priv("remarks"+str(i))])
          #v(29pt)
          #grid(columns:(1fr,1fr),column-gutter:30pt,[指导教师签名：],[日期：])])
    ]
  }
}
