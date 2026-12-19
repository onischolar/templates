#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let cn=latin-serif.slice(0,2)+zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  let docname=[实验报告]
  let n(..parts)={
    let p=parts.pos();let i=p.last()
    if p.len()==1{[#numbering("一",i)、]}else if p.len()==2{[（#numbering("一",i)）]}else if p.len()==3{[#i.]}else{[（#i）]}
  }
  let section(label,data)=if data!=none{heading(level:1)[#label];data}
  let named-value(k)=if named{g(k)}else{""}
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(y:20mm,left:25mm,right:20mm))
  set text(font:cn,size:10.5pt,lang:"zh",region:"CN",top-edge:1em,bottom-edge:0pt)
  let lead=3pt
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:n)
  show heading: set text(font:cn,size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show heading.where(level:1): set text(font:hei,size:12pt,weight:"bold")

  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(font:cn,size:9pt)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table: set text(size:10.5pt)
  show table: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  align(center,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    grid(columns:(1fr,auto),align:(left,right),image("school-mark.png",width:170pt),
      table(columns:(30mm,33mm),stroke:.4pt,inset:(x:3pt,y:5pt),align:center,
      [成　绩],named-value("grade"),[评阅教师],named-value("reviewer"),[评阅日期],named-value("review_date")))
    v(.7fr)
    block(text(font:hei,size:30pt,weight:"bold",docname))
    v(.65fr)
    let data=(([课程名称：],g("course")),([实验名称：],meta.title),
      ([学　　院：],[矿业工程学院]),([姓　　名：],names.join("、")),
      ([学　　号：],named-value("student_no")),([年级专业：],g("programme")),
      ([指导教师：],named-value("supervisor")),([日　　期：],g("date")))
    set text(size:14pt)
    block(width:130mm,grid(columns:(36mm,1fr),row-gutter:8pt,align:(left,left),..data.map(c=>(c.first(),
      block(width:100%,stroke:(bottom:.4pt),inset:(bottom:2pt),c.last()))).flatten()))
    v(.4fr)
  })
  pagebreak(weak:true)
  {
    section([实验目的与要求],s("objective"))
    section([实验内容],s("contents"))
    section([实验原理],s("principle"))
    section([实验装置、仪器及工具],s("equipment"))
    section([实验步骤],s("procedure"))
    section([注意事项],s("notes"))
    section([实验过程、主要现象及数据记录],s("observations"))
    section([实验结果及数据分析讨论],s("analysis"))
    section([心得体会],s("reflection"))
    slots.body
    if slots.at("bib_entries",default:()).len()>0{heading(numbering:none,outlined:false)[参考文献];render-bib(slots.bibliography, size:10.5pt,leading:4pt,entry-spacing:4pt)}
    if s("appendix")!=none{heading(numbering:none,outlined:false)[附录];slots.appendix}
    if named {
      block(width:100%,inset:7pt,breakable:true,{
        set par(first-line-indent:0pt)
        strong[教师评语：]
        if s("review")!=none {slots.review}
      })
    }
  }
}
