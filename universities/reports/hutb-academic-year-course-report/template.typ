#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  // Put the lower rule on the header row so it repeats with the header.
  let named=not meta.is_blind
  let get(k)=meta.at(k,default:"")
  let pr(k)=if named {get(k)} else {""}
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let s(k)=slots.at(k,default:[])
  let next()=pagebreak(weak:true)
  let song=zh-serif+latin-serif
  let hei=zh-sans+latin-serif
  let eng=latin-serif+zh-serif
  let hh(t)=text(font:hei,size:14pt,weight:"bold",t)
  let kind=get("report_kind")
  let num(..n)={
    let a=n.pos();let v=a.last()
    if a.len()==4 and v < 21 {str.from-unicode(9331+v)}
    else if a.len()>=5 and v < 21 {str.from-unicode(9311+v)}
    else if a.len()>=4 {numbering("（1）",v)}
    else if kind in ("course","english") {numbering(if a.len()==1 {"1."} else {"1.1"},..a)}
    else if a.len()==1 {numbering("一、",v)}
    else if a.len()==2 {numbering("（一）",v)}
    else {numbering("1.",v)}
  }
  set document(title:meta.title,author:names)
  set text(font:song,size:14pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:10pt,spacing:10pt)
  show heading:set text(font:hei,size:14pt,weight:"bold")
  show heading:set block(above:10pt,below:10pt)
  show heading:set par(first-line-indent:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set text(font:song,size:10.5pt)
  set math.equation(numbering:n=>[（公式 #n）])
  show footnote.entry:set text(font:song,size:9pt)
  {
    set page(width:420mm,height:297mm,margin:(left:240mm,right:30mm,top:25.4mm,bottom:25mm),header:none,footer:none)
    set par(first-line-indent:0pt)
    align(center,image("wordmark.png",width:236.3pt,height:49.35pt,alt:"湖南工商大学"))
    v(78pt)
    align(center,text(font:hei,size:54pt,weight:"bold",if kind=="course" {[课 程 设 计]} else {[学 年 论 文]}))
    v(100pt)
    align(center,block(width:305pt,{
      set text(font:hei,size:16pt,weight:"bold")
      let field(k,x)=grid(columns:(73pt,1fr),align:(left+bottom,left+bottom),[#k],
        block(width:100%,stroke:(bottom:(thickness:.55pt,dash:"dotted")),inset:(bottom:2pt),text(font:song,size:16pt,weight:"regular",[#x])))
      for (k,x) in (("题　目",meta.title),("学生姓名",names.join("、")),("学　号",pr("student_code")),("学　院",get("school")),
        ("专业班级",pr("major_class")),("指导教师",pr("advisor")),("职　称",pr("advisor_title"))) {
        field(k,x);v(7pt)
      }
    }))
    v(16pt)
    align(center,text(font:hei,size:16pt,weight:"bold",if get("submit_date")=="" {[　　年　　月]} else [#get("submit_date")]))
  }
  set page(paper:"a4",margin:(left:30mm,right:20mm,top:30mm,bottom:25mm),numbering:"1",
    header:align(center,text(font:song,size:10.5pt,[湖南工商大学学年论文（课程设计）])),
    footer:context align(center,text(font:song,size:10.5pt,[第 #counter(page).display() 页 共 #counter(page).final().first() 页])),
  )
  counter(page).update(1)
  align(center,text(font:song,size:18pt,meta.title))
  v(21pt)
  if "abstract" in slots {
    [#hh([［内容摘要］])#slots.abstract]
    if meta.keywords_list.len()>0 {parbreak();[#hh([［关键词］])#meta.keywords_list.join("；")]}
  }
  if "abstract-en" in slots {
    set text(font:eng)
    set par(justify:false)
    [#text(weight:"bold",[［ABSTRACT］])#slots.at("abstract-en")]
    if meta.keywords_en_list.len()>0 {parbreak();[#text(weight:"bold",[［KEY WORDS］])#meta.keywords_en_list.join("; ")]}
  }
  v(17pt)
  {
    set heading(numbering:num)
    slots.body
  }
  if slots.bibliography!=none {
    v(30pt)
    align(center,hh([参考文献]))
    render-bib(slots.bibliography)
  }
  if "appendix" in slots {slots.appendix}
  if named {
    next()
    set par(first-line-indent:0pt)
    align(center,text(font:hei,size:16pt,weight:"bold",[湖南工商大学学年论文（课程设计）评审表]))
    v(16pt)
    let span(n,t)=table.cell(colspan:n,t)
    let review-entry=block(width:100%,inset:7pt,{
      s("review")
      if "review" not in slots {v(165pt)}
    })
    table(columns:(43pt,1fr,38pt,1fr,57pt,1fr),stroke:.55pt,inset:6pt,align:center+horizon,
      table.cell(rowspan:2,[姓名]),table.cell(rowspan:2,[#names.join("、")]),
      table.cell(rowspan:2,[学院]),table.cell(rowspan:2,get("school")),[学　号],pr("student_code"),[专业班级],pr("major_class"),
      [题目],span(5,meta.title),
      [评#linebreak()审#linebreak()意#linebreak()见],span(5,review-entry),
      [评审成绩],span(5,s("grade")),
      [指导教师],[],[职称],[],[时间],[　年　月　日])
  }
}
