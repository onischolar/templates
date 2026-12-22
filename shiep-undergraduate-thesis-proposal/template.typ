#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let author=if named{meta.authors.map(a=>a.name)}else{()}
  let get(k)=meta.at(k,default:"")
  let priv(k)=if named{get(k)}else{""}
  let take(k)=slots.at(k,default:[])
  let ser=zh-serif+latin-serif
  let sans=zh-sans+latin-sans
  let stroke=.5pt
  let props=(paper:"a4",header:none,numbering:none,footer-descent:0%,footer:context align(center,
    text(font:ser,size:10.5pt)[#counter(page).display("1") / #counter(page).final().first()]))
  set document(title:meta.title,author:author)
  set text(font:ser,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:7pt,spacing:7pt,justify:true)
  show heading:set text(font:sans,size:12pt,weight:"bold")
  show heading:set block(above:8pt,below:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  let cap(l,x)=grid(columns:(91pt,1fr),align:left+horizon,l,block(width:100%,above:0pt,below:0pt,inset:(bottom:2pt),
    stroke:(bottom:.6pt),if x==""{[#h(1em)]}else{x}))
  page(..props,margin:(left:72pt,right:72pt,top:72pt,bottom:65pt),{
    place(top+left,image("proposal-emblem.png",width:83.1pt))
    v(41pt)
    align(center,pad(right:33pt,text(font:sans,size:42pt,weight:"bold")[上海电力大学]))
    v(49pt)
    align(center,text(font:sans,size:36pt,weight:"bold")[本科毕业设计（论文）])
    v(42pt)
    align(center,text(font:sans,size:36pt,weight:"bold")[开题报告])
    v(56pt)
    pad(left:42pt,right:35pt,block(width:100%,{
      set text(size:14pt)
      set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
      let d(l1,v1,l2,v2)=grid(columns:(1fr,1fr),column-gutter:15pt,cap(l1,v1),cap(l2,v2))
      for row in (
        cap([课题名称：],meta.title),cap([学院（部）：],get("college")),
        grid(columns:(1.55fr,1fr),align:left+horizon,column-gutter:12pt,cap([学生姓名：],author.join("、")),cap([学号：],priv("student_id"))),
        d([专　　业：],get("major"),[班级：],priv("student_class")),
        d([联系电话：],priv("phone"),[Email：],priv("email")),
        cap([毕业设计地点：],priv("site")),cap([毕业设计单位：],priv("organization")),
        cap([校内指导教师：],priv("advisor")),cap([校外指导教师：],priv("external_advisor")),
      ) {block(above:0pt,below:0pt,row);v(10pt)}
      v(4pt)
      align(center,if priv("date")=="" {[20　年　月　日]}else{priv("date")})
    }))
  })
  set page(..props,margin:(left:83.5pt,right:83.5pt,top:87pt,bottom:84.8pt))
  let wrap(label,contents,empty:0pt,ensure:none)=block(width:100%,above:0pt,below:0pt,
    inset:(x:9pt,y:13pt),stroke:stroke,breakable:true,{
      block(sticky:true,above:0pt,below:7pt,label)
      if contents==[] and empty>0pt {v(empty)} else {contents}
      if ensure!=none and contents==[] {v(ensure)}
    })
  wrap([一、选题依据（选题的背景、意义、目的、国内外现状分析等，不少于 1000 字。）],take("rationale"),empty:631pt)
  pagebreak(weak:true)
  wrap([二、研究（或设计）的主要内容和方法],{
    block(sticky:true,above:0pt,below:8pt)[1. 研究目标和研究内容]
    slots.body
    block(sticky:true,above:14pt,below:8pt)[2. 拟采取的研究方法、技术路线和/或实验方案]
    if take("methods")==[]{v(56pt)}else{take("methods")}
  })
  pagebreak(weak:true)
  let b=if slots.bibliography not in (none,[]) {oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:7pt,entry-spacing:7pt)}else{[]}
  wrap([三、中外文参考文献（主要的文献 10 篇以上，其中外文文献至少 2 篇、学术期刊不少于 4 篇；且应与任务书的参考文件有所区别）],b,empty:109pt)
  wrap([四、进度安排],{
    if take("plan")==[] {v(52pt)}else{take("plan")}
    if named {
      align(right,[学生签字：　　　　　])
      align(right,[完成日期：#if priv("completion_date")=="" {[　年　月　日]}else{priv("completion_date")}])
    }
  })
  table(columns:(1fr,1fr),inset:(x:8pt,y:11pt),stroke:stroke,
    [五、附件（请另附页，单独成册。）#linebreak()1. 文献综述（不少于 2000 字）#linebreak()2. 外文文献翻译（8000 英文字符）#linebreak()3. 开题答辩 PPT 文件（学院（部）选择安排）],
    table.cell(align:left+top,if named {[指导教师评语及评价。#linebreak()#take("advisor-comment")#linebreak()#box(width:100%,align(center,[优　良　中　及格　不及格]))]}else{[]}),
    if named {[校外导师（签字/日期）：]}else{[]},if named {[校内导师（签字/日期）：]}else{[]})
  for (k,label) in (("literature-review",[文献综述]),("translation",[外文文献翻译]),("defense-attachment",[开题答辩 PPT 文件])) {
    if take(k)!=[] {
      pagebreak(weak:true)
      align(center,text(font:sans,size:16pt,weight:"bold",label))
      v(10pt)
      take(k)
    }
  }
}
