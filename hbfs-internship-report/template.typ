#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=meta.at(k,default:"")
  let p(k)=if named {g(k)} else {""}
  let s(k)=slots.at(k,default:[])
  let next()=pagebreak(weak:true)
  let face=zh-serif+latin-serif
  let sub(t)=block(above:10pt,below:8pt,t)
  let stroke=.55pt
  let field(t,val)=grid(columns:(78pt,1fr),align:(left+bottom,center+bottom),
    [#t],block(width:100%,inset:(bottom:2pt),[#val]))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:90pt,top:85pt,bottom:73pt),numbering:none)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true))
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:8pt,below:8pt)
  show heading:set text(font:face,size:12pt,weight:"bold")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  {
    set par(first-line-indent:0pt)
    v(45pt)
    align(center,text(font:zh-sans,size:36pt,[湖北经济学院法商学院]))
    v(64pt)
    align(center,text(font:zh-sans,size:42pt,weight:"bold",[毕业实习报告]))
    v(1fr)
    align(center,block(width:331pt,{
      set text(size:14pt)
      for (k,vv) in (("学　　　号",p("student_code")),("姓　　　名",names.join("、")),("班　　　级",p("class_name")),
        ("所在系部",g("department")),("实习单位",g("intern_org"))) {field(k,vv);v(11pt)}
    }))
    v(45pt)
  }
  next()
  v(78pt)
  {
    set par(first-line-indent:0pt)
    let span(n,v)=table.cell(colspan:n,v)
    table(columns:(50pt,96pt,66pt,96pt,45pt,1fr),stroke:stroke,align:center+horizon,inset:4pt,
      [学　号],p("student_code"),[姓　名],names.join("、"),[性　别],p("student_gender"),
      [班　级],p("class_name"),[实习时间],span(3,if g("intern_period")=="" {[　年　月　日至　年　月　日]} else {[#g("intern_period")]}),
      span(2,[校内指导教师]),span(2,p("advisor")),span(2,[职称或职务　#p("advisor_title")]),
      span(2,[实习单位指导教师]),span(2,p("host_advisor")),span(2,[职称或职务　#p("host_advisor_title")]),
      span(2,[实习单位名称]),span(4,g("intern_org")),
      span(2,[实习单位地址]),span(4,g("intern_address")),
      span(2,[实习单位联系电话]),p("intern_phone"),[实习岗位],span(2,g("intern_role")))
  }
  block(width:100%,stroke:stroke,breakable:true,inset:8pt,above:0pt,{
    sub([1. 实习单位简介])
    s("intern-profile")
    if "intern-profile" not in slots {v(92pt)}
    sub([2. 实习主要内容及进程])
    slots.body
    sub([3. 实习总结])
    s("intern-summary")
    if slots.bibliography!=none {render-bib(slots.bibliography)}
    if "appendix" in slots {slots.appendix}
  })
  if named {
    next()
    block(width:100%,stroke:stroke,inset:10pt,{
      table(columns:(86pt,1fr),stroke:stroke,align:center+horizon,inset:9pt,[成绩评定#linebreak()（百分制）],[])
      v(17pt)
      [指导教师评语：]
      s("advisor-review")
      if "advisor-review" not in slots {v(85pt)}
      block(breakable:false,align(right,[指导教师签名：　　　　　　　　#linebreak()日　期：　　　　　]))
    })
  }
}
