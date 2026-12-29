#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let ns=if named {meta.authors.map(a=>a.name)} else {()}
  let get(k)=meta.at(k,default:"")
  let priv(k)=if named {get(k)} else {""}
  let next()=pagebreak(weak:true)
  let face=zh-serif+latin-serif
  let say(t,s:18pt,f:zh-sans)=align(center,text(font:f,size:s,t))
  let outer=(x:25mm,y:25mm)
  let field(label,val,width:48pt)=grid(columns:(width,1fr),align:(left+top,center+top),text(font:zh-sans,weight:"bold",label),
    block(width:100%,stroke:(bottom:.45pt),inset:(bottom:3pt),text(font:zh-kai+latin-serif,val)))
  let footer(fmt)=context align(center,text(font:latin-serif,size:9pt,numbering(fmt,counter(page).get().first())))
  let head=align(center,{text(font:face,size:10.5pt,meta.title);v(3pt);line(length:100%,stroke:.75pt)})
  let section(t)={
    show heading:set align(center)
    show heading:set text(font:zh-sans,size:18pt,weight:"regular")
    heading(level:1,numbering:none,t)
  }
  let chapter-num=(..n)=>{
    let a=n.pos()
    if a.len()==1 {numbering("第 1 章",a.first())+h(.45em)} else {numbering("1.1",..a)}
  }
  let fig-num(n)=context {
    let c=counter(heading).get().at(0,default:0)
    if c>0 {numbering("1.1",c,n)} else {numbering("1",n)}
  }
  let eq-num(n)=context [(#fig-num(n))]
  show ref: it=>context {
    let f=it.element
    if f!=none and it.form=="normal" and (f.func()==math.equation or (f.func()==figure and f.kind in (image,table))) {
      let l=f.location()
      let c=counter(heading).at(l).at(0,default:0)
      let key=if f.func()==math.equation {math.equation} else {figure.where(kind:f.kind)}
      let n=counter(key).at(l).first()
      let num=if c>0 {numbering("1.1",c,n)} else {numbering("1",n)}
      let tag=if f.func()==math.equation {[式]} else if f.kind==image {[图]} else {[表]}
      link(l,[#tag #if f.func()==math.equation {[(#num)]} else {num}])
    } else {it}
  }
  set document(title:meta.title,author:ns)
  set page(paper:"a4",margin:outer,numbering:none,header-ascent:6mm,footer-descent:15mm)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:10pt,spacing:10pt,first-line-indent:(amount:2em,all:true))
  show heading:set par(first-line-indent:0pt)
  show heading:set text(font:face,size:12pt,weight:"bold")
  show heading:set block(above:8.3pt,below:8.3pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(font:zh-sans+latin-serif,size:18pt,weight:"regular")
  show heading.where(level:1):set block(above:0pt,below:14pt)
  show heading.where(level:2):set text(font:zh-sans+latin-serif,size:15pt,weight:"regular")
  show heading.where(level:2):set block(above:16.65pt,below:16.65pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:fig-num)
  show figure.where(kind:table):set figure(supplement:[表],numbering:fig-num)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-sans,size:10.5pt)
  show figure.caption:set figure.caption(separator:[ ])
  show table:set table(stroke:(_,y)=>(top:if y==0 {1.5pt}else{none},bottom:if y==0 {.5pt}else{none}),align:center)
  show table:set text(size:10.5pt)
  show table:set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
  set math.equation(numbering:eq-num,supplement:[式])
  {
    set text(size:16pt)
    set par(justify:false,leading:9pt,spacing:9pt,first-line-indent:0pt)
    v(17pt)
    align(center,grid(columns:(64pt,222pt),gutter:6pt,align:(left+horizon,left+horizon),
      image("school-image-1.png",width:63.8pt, alt: "湖南工程学院校徽"),image("school-image-2.png",width:221.9pt, alt: "湖南工程学院校名")))
    v(38pt)
    say([毕 业 设 计（论 文）],s:36pt)
    v(112pt)
    align(center,block(width:391pt,{
      field([题　目：],if get("cover_title_first")=="" {meta.title} else {get("cover_title_first")},width:64pt)
      v(10pt)
      field([],get("cover_title_second"),width:64pt)
      v(65pt)
      for (l,val) in (([学院：],get("college")),([专业：],get("major"))) {
        field(l,val);v(14pt)
      }
      grid(columns:(1fr,1fr),gutter:17pt,field([班级：],get("student_class")),field([学号：],priv("student_code")))
      v(14pt)
      for (l,val) in (([学生姓名：],ns.join("、")),([导师姓名：],priv("advisor")),([完成日期：],get("date"))) {
        field(l,val,width:80pt);v(14pt)
      }
    }))
  }
  if named {
    next()
    v(17pt)
    say([诚　信　声　明])
    v(34pt)
    set text(font:zh-fangsong,size:15pt,weight:"bold")
    set par(justify:true,leading:20pt,spacing:20pt,first-line-indent:(amount:2.5em,all:true))
    if "declaration" in slots {slots.declaration} else {
      [本人声明：

      1、本人所呈交的毕业设计（论文）是在老师指导下进行的研究工作及取得的研究成果；

      2、据查证，除了文中特别加以标注和致谢的地方外，毕业设计（论文）中不包含其他人已经公开发表过的研究成果，也不包含为获得其他教育机构的学位而使用过的材料；

      3、我承诺，本人提交的毕业设计（论文）中的所有内容均真实、可信。]
      v(51pt)
      set par(first-line-indent:0pt)
      [作者签名：　　　　　　　　日期：　　 年　　月　　日]
    }
  }
  next()
  set page(header:head,numbering:"i",footer:footer("i"))
  counter(page).update(1)
  say([目　录])
  v(12pt)
  {
    set par(first-line-indent:0pt,leading:5.28pt,spacing:5.28pt)
    show outline.entry.where(level:1):set text(font:zh-sans+latin-serif,weight:"regular")
    outline(title:none,depth:3,indent:1.5em)
  }
  next()
  set page(numbering:"I",footer:footer("I"))
  counter(page).update(1)
  if "abstract" in slots {
    {
      set par(first-line-indent:0pt)
      show heading: _=>say(meta.title)
      heading(outlined:true,numbering:none)[摘要]
      v(16.65pt)
      [#text(font:zh-sans,[摘要：])#slots.abstract]
      if meta.keywords_list.len()>0 {v(22pt);[关键词：#meta.keywords_list.join("；")]}
    }
    next()
  }
  if "abstract-en" in slots {
    {
      set par(first-line-indent:0pt)
      set text(font:latin-serif,lang:"en")
      show heading: _=>say(strong((if meta.at("title_en",default:"") not in (none,""){meta.title_en}else{meta.title})),f:latin-serif)
      heading(outlined:true,numbering:none)[Abstract]
      v(16.65pt)
      [#strong[Abstract: ]#slots.at("abstract-en")]
      if meta.keywords_en_list.len()>0 {v(22pt);[#strong[Keywords: ]#meta.keywords_en_list.join("; ")]}
    }
    next()
  }
  set page(numbering:"1",footer:footer("1"))
  counter(page).update(1)
  {
    counter(heading).update(0)
    set heading(numbering:chapter-num)
    show heading.where(level:1):it=>{
      if counter(heading).at(it.location()).first()>1 {next()}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    slots.body
  }
  if "conclusion" in slots {next();section([结　论]);slots.conclusion}
  if slots.bibliography!=none {next();section([参考文献]);render-bib(slots.bibliography,leading:10pt,entry-spacing:10pt)}
  if named and "acknowledgements" in slots {next();section([致　谢]);slots.acknowledgements}
  if "appendix" in slots {next();section([附录]);slots.appendix}
}
