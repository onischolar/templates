#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=meta.at(k,default:"")
  let p(k)=if named {g(k)} else {""}
  let f(k,v)=grid(columns:(27mm,1fr),align:(left+bottom,left+bottom),
    [#k：],block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),[#v]))
  let face=zh-serif+latin-serif
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:25.4mm,numbering:none,binding:left)
  set text(font:face,size:14pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2.25pt,spacing:2.25pt,first-line-indent:(amount:2em,all:true))
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:10pt,below:7pt)
  show heading.where(level:1):set text(font:zh-sans,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:face,size:14pt,weight:"bold")
  show heading.where(level:3):set text(size:14pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption:set text(size:10.5pt)
  {
    set par(first-line-indent:0pt)
    align(right,text(size:16pt,[编号：#p("report_no")]))
    v(96pt)
    align(center,text(size:26pt,weight:"bold",[河南工业贸易职业学院]))
    v(17pt)
    align(center,text(size:26pt,weight:"bold",[学生实习报告]))
    v(33pt)
    align(center,block(width:102mm,{
      set text(size:16pt)
      for (k,vv) in (("姓　名",names.join("、")),("学　院",g("college")),("专　业",g("major")),
        ("班　级",p("class_name")),("学　号",p("student_code")),("指导教师",p("advisor"))) {
        f(k,vv)
        v(7pt)
      }
    }))
    v(45pt)
    align(center,if g("report_date")=="" {[　　年　　月　　日]} else {[#g("report_date")]})
  }
  pagebreak(weak:true)
  align(center,text(font:zh-sans,size:16pt,[实习报告]))
  align(center,[（全文不少于2000字）])
  heading(numbering:none)[一、实习基本情况]
  for (k,vv) in (("实习时间",g("intern_time")),("实习地点",g("intern_location")),("实习岗位",g("intern_role"))) {
    par([#k：#vv])
  }
  par([公司简介：（不超过200字）])
  if "company-profile" in slots {slots.at("company-profile")}
  heading(numbering:none)[二、实习经历与体会]
  par([主要工作内容（不少于1000字）])
  {
    set heading(numbering:"1.1")
    slots.body
  }
  heading(numbering:none)[三、实习总结]
  if "internship-summary" in slots {slots.at("internship-summary")}
  if slots.bibliography!=none {
    heading(numbering:none)[参考文献]
    render-bib(slots.bibliography)
  }
  if "appendix" in slots { slots.appendix }
  if named and "internship-photo" in slots {
    pagebreak(weak:true)
    slots.at("internship-photo")
  }
}
