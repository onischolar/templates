#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors} else {()}
  let g(k)=str(meta.at(k,default:""))
  let pr(k)=if named {g(k)} else {""}
  let s(k)=slots.at(k,default:none)
  let font=zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:19mm,top:27mm,bottom:24mm),numbering:"1",number-align:center+bottom,footer:context align(center,text(font:latin-serif,size:9pt,str(counter(page).get().first()))))
  set text(font:font,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading: set text(font:hei,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  align(center,text(font:hei,size:14pt)[一、论文（设计）开题报告])
  v(10pt)
  {
    set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
    let opts(k,txt)=if g(k)!="" {g(k)} else {txt}
    let mail=authors.map(a=>a.at("email",default:"")).filter(v=>v!=none and v!="").join("；")
    table(columns:(21mm,1fr,31mm,1fr),stroke:.5pt,inset:5pt,align:left+horizon,
      [学生姓名],authors.map(a=>a.name).join("、"),[所在专业],pr("major"),
      [学生手机],pr("mobile"),[学生电子邮箱],mail,
      [指导教师],pr("supervisor"),[指导教师联系方式],pr("supervisor_contact"),
      [论文选题],table.cell(colspan:3,meta.title),
      [选题来源],table.cell(colspan:3,opts("topic_source",[选题指南中的题目（　）／学生自行确定的题目（　）])),
      [论文（设计）属性],table.cell(colspan:3,opts("research_type",[1. 科学研究（　）　2. 调查报告（　）　3. 学术思想综述（　） #linebreak() 4. 应用方案设计（　）　5. 其他])),
      [拟采取的研究方法],table.cell(colspan:3,opts("research_method",[1. 规范研究（　）　2. 实证研究（　）　3. 现场调查（　） #linebreak() 4. 其他])))
  }
  let structured=("motivation","literature","design").any(k=>s(k)!=none)
  let zone(t,d,rules:0)={
    block(sticky:true,breakable:false,above:9pt,below:6pt,text(font:hei,t))
    if d!=none {d}
    else {for n in range(rules) {v(18pt);line(length:100%,stroke:.45pt)}}
  }
  zone([一、选题动机（研究意义）或写作背景],if s("motivation")!=none {s("motivation")} else {s("body")},rules:12)
  if structured {
    pagebreak(weak:true)
    zone([二、国内外研究情况综述或主要支撑理论],s("literature"),rules:6)
    zone([三、研究内容、结构框架、研究特色和创新点],s("design"),rules:6)
  }
  if s("motivation")!=none and s("body")!=none {s("body")}
  if named and (structured or s("preliminary-review")!=none) {
    pagebreak(weak:true)
    zone([导师对上述三项内容的具体意见：],s("preliminary-review"),rules:8)
  }
  if structured {pagebreak(weak:true)}
  let entries=slots.at("bib_entries",default:())
  zone([四、主要参考文献],{
    if s("reference-grid")!=none {s("reference-grid")}
    else if slots.at("bibliography",default:none) not in (none,[],[ ]) {render-bib(slots.bibliography,size:10.5pt,leading:7pt,entry-spacing:7pt)}
    else {
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      table(columns:(16mm,1fr,1fr,22mm,25mm),stroke:.4pt,inset:4pt,
        table.header([作 者],[标 题],[发表刊物或来源],[发表年份],[月份或期数]),
        ..range(1,11).map(j=>([#j.],[],[],[],[])).flatten())
    }
  })
  if s("appendix")!=none {s("appendix")}
  if named {
    let sign(label,k,fields,signer)=block(width:100%,stroke:.5pt,above:0pt,below:0pt,inset:5pt,breakable:false,grid(
      columns:(21mm,1fr),column-gutter:6pt,align:(center+horizon,left),strong(label),{
        set par(first-line-indent:0pt,justify:false)
        if s(k)!=none {s(k);parbreak()}
        fields
        align(right,[#signer（签字）：　　　　　 年　月　日])
      }))
    sign([指导教师审核意见],"supervisor-review",[收到本报告的时间为　年　月　日。完全同意（　）／基本同意（　）／不同意（　）其论文（设计）开题。],[指导教师])
    sign([教研室复查意见],"division-review",[开题报告符合（　）／不符合（　）规定要求；材料完整（　）／不完整（　）。同意开题（　）／不同意开题（　）。],[教研室主任])
    sign([学院验收意见],"school-review",[开题报告质量合格（　）／基本合格（　）／不合格（　）。],[验收人])
  }
}
