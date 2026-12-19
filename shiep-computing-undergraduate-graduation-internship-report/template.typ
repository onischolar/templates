#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind {()} else {meta.authors.map(a=>a.name)}
  let p(k,default:"")=meta.at(k,default:default)
  let personal(k)=if blind {""} else {p(k)}
  let part(k)=slots.at(k,default:[])
  let net=p("track")=="security-network"
  let serif=zh-serif+latin-serif
  let sans=zh-sans+latin-sans
  set document(title:meta.title,author:names)
  set text(font:serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:if net {12pt} else {18pt},spacing:if net {12pt} else {18pt})
  show heading:set text(font:sans,size:12pt,weight:"bold")
  show heading:set block(above:10pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  let sheet=(paper:"a4",numbering:none,header:none,footer:none)
  let line-field(val)=block(width:100%,stroke:(bottom:.8pt),inset:(bottom:3pt),above:0pt,below:0pt,if val=="" {[#h(1em)]} else {val})
  page(..sheet,margin:(left:83.5pt,right:83.4pt,top:90pt,bottom:45pt),{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    v(17pt)
    align(center,text(font:sans,weight:"bold",size:42pt)[上海电力大学])
    v(42pt)
    align(center,text(font:sans,weight:"bold",size:36pt)[本科毕业实习报告])
    v(117pt)
    align(center,pad(left:33pt,image("school-emblem.png",width:136.55pt)))
    v(69pt)
    pad(left:54.5pt,right:71pt,block(width:100%,{
      set text(size:14pt)
      grid(columns:(70pt,1fr),row-gutter:14pt,align:left+bottom,
        [院　　系：],p("dept"),
        [专业年级：],line-field(p("major_year")),
        [学生姓名：],grid(columns:(1fr,41pt,72pt),align:left+bottom,line-field(names.join("、")),[学号：],line-field(personal("student_id"))),
        [指导教师：],line-field(personal("advisor")),
        [实习单位：],line-field(personal("workplace")),
      )
      v(17pt)
      align(right,p("date",default:"年　　月　　日"))
    }))
  })
  set page(..sheet,margin:(left:88.5pt,right:88.4pt,top:108pt,bottom:77pt),
    background:place(top+left,dx:83.5pt,dy:101.55pt,rect(width:428.4pt,height:668.6pt,stroke:.5pt)))
  let top(title,n,hint,body)={
    block(sticky:true,above:0pt,below:4pt,text(size:14pt)[#n、#h(.5em)#title#text(size:12pt,hint)])
    body
  }
  let industry=[
    （简单介绍实习单位及所在行业的国内外发展现状、发展前景等，描述所涉及的职业道德规范和社会责任，#if net [约 500 字] else [不少于 500 字]。）
  ]
  if net {top([实习单位及行业介绍],[一],industry,{slots.body;part("industry")})}
  else {
    top([引言],[一],[（简述毕业实习的背景、意义、目的，以及实习情况等，不少于 500 字）。],slots.body)
    pagebreak(weak:true)
    top([实习单位及行业介绍],[二],industry,{
      if part("industry")==[]{
        [1. 实习单位介绍];v(140pt);[2. 行业发展现状和前景];v(140pt);[3. 职业道德规范和社会责任]
      }else{part("industry")}
    })
  }
  pagebreak(weak:true)
  top([相关技术介绍],if net{[二]}else{[三]},[（描述实习所涉及技术，列举相关技术的#if net [国内外] else [国际]发展趋势、研究热点，相关的技术标准体系、知识产权、产业政策和法律法规等。#if net [约 1000 字，可扩页。] else [不少于 1000 字。]）],{
    if not net and part("technology")==[] {[1. 相关技术];v(133pt);[2. 技术标准和法律法规等]}
    else {part("technology")}
  })
  pagebreak(weak:true)
  top([实习过程及成果],if net{[三]}else{[四]},[（描述实习过程、所做工作及成果，简要描述团队合作和沟通情况，#if net [约 500 字] else [不少于 1000 字]。）],part("practice"))
  if net {v(112pt)} else {pagebreak(weak:true)}
  top([实习总结及体会],if net{[四]}else{[五]},[（#if net [约 500 字] else [不少于 500 字]。）],part("reflection"))
  if slots.bibliography not in (none,[]) {heading([参考文献],numbering:none);render-bib(slots.bibliography)}
}
