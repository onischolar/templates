#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=meta.at(k,default:"")
  let p(k)=if named {g(k)} else {""}
  let face=zh-serif+latin-serif
  let next()=pagebreak(weak:true)
  let chinese=g("heading_style")=="traditional"
  let paper=g("work_type")!="report"
  let title(t,sz:18pt)=align(center,text(font:zh-sans,size:sz,weight:"bold",t))
  let field(k,v)=grid(columns:(32mm,1fr),align:(left+bottom,center+bottom),
    [#k：],block(width:100%,inset:(bottom:2pt),stroke:(bottom:.55pt),[#v]))
  let footer=context align(center,text(size:9pt,str(counter(page).get().first())))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:30mm,right:20mm,top:25mm,bottom:25mm),numbering:none)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:5pt,spacing:5pt,first-line-indent:(amount:2em,all:true))
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:9pt,below:7pt)
  show heading:set text(font:zh-sans,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:18pt)
  show heading.where(level:2):set text(size:15pt)
  show heading.where(level:3):set text(size:14pt)
  show heading.where(level:4):set text(size:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  {
    set par(first-line-indent:0pt)
    v(43pt)
    align(center,image("assets/school-wordmark.png",width:186pt,alt:"郑州轻工业大学"))
    v(11pt)
    title(if paper {[课程设计论文]} else {[课程设计说明书]},sz:36pt)
    v(27pt)
    align(center,block(width:107mm,{
      field("题目",text(size:18pt,meta.title))
      v(18pt)
      set text(size:15pt)
      for (k,vv) in (("姓　　名",names.join("、")),("学　　院",p("college")),("专业班级",p("major_class")),
        ("学　　号",p("student_code")),("指导教师",p("advisor"))) {
        field(k,vv)
        v(4pt)
      }
      v(28pt)
      if named {field("成　　绩","")}
      v(48pt)
      [时间：#if g("course_period")=="" {[　年　月　日至　年　月　日]} else {[#g("course_period")]}]
    }))
  }
  if named {
    next()
    {
      set par(first-line-indent:0pt)
      v(32pt)
      align(center,text(size:14pt,[郑州轻工业大学]))
      title([课 程 设 计 任 务 书])
      v(15pt)
      field("题目",meta.title)
      v(6pt)
      grid(columns:(1.6fr,1fr,1fr),column-gutter:5pt,
        [专业、班级：#p("major_class")],[学号：#p("student_code")],[姓名：#names.join("、")])
      v(12pt)
      text(font:zh-sans,weight:"bold",[主要内容、基本要求、主要参考资料等：])
      if "course-assignment" in slots { slots.at("course-assignment") }
      v(150pt)
      block(breakable:false,align(center,block(width:97mm,{
        field("完 成 期 限",g("due"))
        v(5pt)
        field("指导教师签名","")
        v(5pt)
        field("课程负责人签名","")
        align(right,[　　年　　月　　日])
      })))
    }
  }
  next()
  set page(numbering:"1",footer:footer)
  counter(page).update(1)
  if paper and "abstract" in slots {
    title([摘要])
    slots.abstract
    if meta.keywords_list.len()>0 {par([关键词：#meta.keywords_list.join("；")])}
    next()
  }
  title([目　录])
  {
    set par(first-line-indent:0pt)
    outline(title:none,depth:3,indent:2em)
  }
  next()
  {
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if chinese {
        if a.len()==1 {numbering("第一章",a.first())}
        else if a.len()==2 {numbering("第一节",a.last())}
        else if a.len()==3 {numbering("一、",a.last())} else {numbering("（一）",a.last())}
      } else if a.len()==1 {numbering("1.",a.first())} else {numbering("1.1",..a)}
    })
    slots.body
  }
  if slots.bibliography!=none {
    heading(numbering:none)[参考文献（资料）]
    render-bib(slots.bibliography)
  }
  if "appendix" in slots {
    {set heading(outlined:false);slots.appendix}
  }
}
