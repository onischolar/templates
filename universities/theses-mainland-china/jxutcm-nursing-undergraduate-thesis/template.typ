#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=meta.at(k,default:"")
  let english-title=if g("title_en")!="" {g("title_en")} else {g("title-en")}
  let p(k)=if named {g(k)} else {""}
  let face=zh-serif+latin-serif
  let next()=pagebreak(weak:true)
  let ht(t,sz:15pt,f:zh-sans)=align(center,text(font:f,size:sz,weight:"bold",t))
  let field(k,v)=grid(columns:(32mm,1fr),align:(left+bottom,center+bottom),
    [#k：],block(width:100%,inset:(bottom:2pt),stroke:(bottom:.55pt),[#v]))
  let folio(pattern)=context align(center,text(size:10.5pt,numbering(pattern,counter(page).get().first())))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:25.4mm,numbering:none)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:9pt,spacing:9pt,first-line-indent:(amount:2em,all:true))
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:9pt,below:9pt)
  show heading:set text(font:zh-sans,weight:"bold")
  show heading.where(level:1):set text(size:15pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4):set text(size:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  {
    set par(first-line-indent:0pt)
    ht([江西中医药大学护理学院],sz:23pt)
    v(12pt)
    ht([本科毕业论文],sz:19pt)
    v(24pt)
    ht(meta.title,sz:22pt)
    if english-title!="" {v(8pt);align(center,par(justify:false,first-line-indent:0pt,text(font:latin-serif,size:22pt,weight:"bold",english-title)))}
    v(25pt)
    align(center,block(width:119mm,{
      set text(font:zh-sans,size:14pt)
      for (k,vv) in (("学位申请人",names.join("、")),("指导教师",p("advisor")),("专业名称",g("major")),
        ("申请学位",g("degree")),("答辩日期",g("defense_date"))) {field(k,vv);v(6pt)}
      if named {
        set text(font:face,size:12pt)
        for (k,vv) in (("所在学院","护理学院"),("班　　级",p("class_name")),("学　　号",p("student_code")),
          ("通讯地址",p("address")),("联系电话",p("phone")),("电子邮件",p("email")),("完成时间",g("submit_date"))) {
          field(k,vv);v(3pt)
        }
      }
    }))
  }
  if named {
    next()
    ht([原创性声明],sz:16pt)
    if "declaration" in slots {slots.declaration} else {v(26pt);align(right,[作者签名：　　　　　日期：　　　　　])}
    v(32pt)
    ht([使用授权说明],sz:16pt)
    if "authorisation" in slots {slots.at("authorisation")} else {v(26pt);align(right,[作者签名：　　　　　日期：　　　　　])}
  }
  next()
  set page(numbering:"I",footer:folio("I"))
  counter(page).update(1)
  if "preface" in slots {
    {show heading.where(level:1):h=>ht(h.body);heading(numbering:none)[前言]}
    slots.preface
    next()
  }
  if "abstract" in slots {
    {show heading.where(level:1):h=>ht(h.body);heading(numbering:none)[摘要]}
    slots.abstract
    if meta.keywords_list.len()>0 {par(text(font:zh-sans,weight:"bold",[关键词：#meta.keywords_list.join("；")]))}
    next()
  }
  if "abstract-en" in slots {
    {
      set text(font:latin-serif+zh-serif)
      show heading.where(level:1):h=>ht(h.body)
      heading(numbering:none)[Abstract]
      slots.at("abstract-en")
      if meta.keywords_en_list.len()>0 {par([#text(font:zh-sans,weight:"bold",[Keywords: ])#meta.keywords_en_list.join("; ")])}
    }
    next()
  }
  ht([目录],sz:16pt)
  {
    set par(first-line-indent:0pt)
    outline(title:none,depth:3,indent:2em)
  }
  if "illustration-list" in slots {
    next()
    slots.at("illustration-list")
  }
  next()
  set page(numbering:"1",footer:folio("1"))
  counter(page).update(1)
  ht(meta.title,sz:16pt)
  {
    set heading(numbering:"1.1")
    show heading:h=>pad(left:2em,h)
    slots.body
  }
  if "endnotes" in slots {
    next()
    {show heading.where(level:1):h=>ht(h.body);heading(numbering:none)[注释]}
    slots.endnotes
  }
  if slots.bibliography!=none {
    next()
    {show heading.where(level:1):h=>ht(h.body);heading(numbering:none)[参考文献]}
    set text(size:10.5pt)
    render-bib(slots.bibliography)
  }
  if named and "acknowledgements" in slots {
    next()
    {show heading.where(level:1):h=>ht(h.body);heading(numbering:none)[致谢]}
    slots.acknowledgements
  }
  if "appendix" in slots {
    next()
    {show heading.where(level:1):h=>ht(h.body);heading(numbering:none)[附录]}
    {set heading(outlined:false);slots.appendix}
  }
}
