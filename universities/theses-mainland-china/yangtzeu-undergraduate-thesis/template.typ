#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named { meta.authors.map(a=>a.name) } else { () }
  let g(k)=meta.at(k,default:"")
  let p(k)=if named { g(k) } else { "" }
  let english-title=if g("title_en")!=""{g("title_en")}else{g("title-en")}
  let s(k)=slots.at(k,default:[])
  let arts=g("discipline_style")=="humanities"
  let face=zh-serif+latin-serif
  let next()=pagebreak(weak:true)
  let chapter-no=state("yangtzeu.chapter",0)
  let current=state("yangtzeu.title",[])
  let num(n)={
    let k=chapter-no.get()
    if k>0 { numbering("1-1",k,n) } else { str(n) }
  }
  let fm(t)=align(center,text(font:zh-sans,size:18pt,weight:"bold",t))
  let field(k,v)=if v!="" {block(above:9pt,[#k： #v])}
  let body-foot=context align(center,text(size:10.5pt,
    [第 #counter(page).get().first() 页（共 #counter(page).final().first() 页）]))
  let body-head=context {
    let opener=query(heading.where(level:1)).find(h=>h.location().page()==here().page())
    align(center,text(size:10.5pt,
      if calc.odd(counter(page).get().first()) {
        if opener!=none { opener.body } else { current.get() }
      } else { meta.title }))
  }
  let front-foot=context {
    let limit=query(<yang-toc-end>).first().location().page()
    if here().page()<=limit {
      align(center,text(size:10.5pt,numbering("I",counter(page).get().first())))
    }
  }
  let roman-section(t)={
    let item=heading(numbering:none,level:1)[#t]
    item
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:30mm,right:25mm,top:35mm,bottom:30mm),
    numbering:"I",number-align:center+bottom,header-ascent:7mm,footer-descent:8mm,footer:front-foot)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:10pt,spacing:10pt,first-line-indent:(amount:2em,all:true))
  show heading: set text(font:zh-strong,weight:"bold")
  show heading: set par(first-line-indent:0pt)
  show heading: set block(above:6pt,below:6pt)
  show heading.where(level:1):set text(size:18pt)
  show heading.where(level:2):set text(size:16pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4):set text(size:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表],numbering:num)
  show figure.where(kind:image):set figure(supplement:[图],numbering:num)
  show figure.caption.where(kind:table):set text(font:zh-sans,size:10.5pt,weight:"bold")
  show figure.caption.where(kind:image):set text(font:zh-kai,size:10.5pt,weight:"bold")
  show table:set text(font:face,size:10.5pt,weight:"regular")
  show figure.where(kind:table): f=>{
    show table: original=>{
      let top=original.children.at(0,default:none)
      if top!=none and top.func()==table.header and not original.children.any(c=>c.func()==table.hline) {
        let n=top.children.len()
        let continuation=table.cell(colspan:n,inset:0pt,context {
          if here().page()>f.location().page() and f.numbering!=none {
            let seq=counter(figure.where(kind:table)).at(f.location())
            block(width:100%,inset:(bottom:5pt),align(center,text(font:zh-sans,size:10.5pt,weight:"bold",[表#numbering(f.numbering,..seq)（续）])))
          }
        })
        table(columns:n,align:original.align,inset:original.inset,stroke:none,
          table.header(continuation,table.hline(stroke:1pt),..top.children,table.hline(stroke:.5pt)),
          ..original.children.slice(1),table.hline(stroke:1pt))
      } else { original }
    }
    f
  }
  show math.equation.where(block:true):set math.equation(numbering:n=>[(#num(n))],supplement:[式])
  counter(page).update(1)
  {
    set par(first-line-indent:0pt)
    align(center,text(font:zh-sans,size:23pt,weight:"bold",[长江大学]))
    v(12pt)
    align(center,text(font:zh-sans,size:20pt,weight:"bold",[本科毕业论文（设计）]))
    v(1fr)
    fm(meta.title)
    if english-title!="" { v(9pt); align(center,par(justify: false, first-line-indent: 0pt, text(font:latin-serif,size:15pt,english-title))) }
    v(24pt)
    align(center,block(width:125mm,{
      if names.len()>0 { field("学生姓名",names.join("、")) }
      field("学号",p("student_code"))
      field("指导教师",p("supervisor"))
      field("申请学位",g("degree"))
      field("学科专业",p("discipline"))
      field("研究方向",g("research_direction"))
      field("培养单位",p("college"))
    }))
    v(22pt)
    align(center,g("submit_date"))
    v(1fr)
  }
  if named {
    next()
    if "declaration" in slots { s("declaration") }
    else {
      fm([原创性声明与使用授权说明])
      v(18pt)
      [本人声明：本论文在指导教师指导下独立完成，不存在抄袭、篡改或代写等学术不端行为。]
      v(18pt)
      [本人授权长江大学保存和使用本论文，提供检索服务，并按有关规定向国家有关部门送交论文复印件和电子版。]
      v(34pt)
      align(right,[学生签名：　　　　　　　　 日期：　　　　　　])
    }
  }
  if "abstract" in slots {
    next()
    {
      show heading.where(level:1): _=>fm(meta.title)
      roman-section([中文摘要])
    }
    if names.len()>0 {
      v(12pt)
      align(center,text(font:zh-fangsong,[学生：#names.join("、")#if p("college")!="" { [，#p("college")] }]))
    }
    if p("supervisor")!="" {
      align(center,text(font:zh-fangsong,[指导教师：#p("supervisor")#if p("supervisor_org")!="" { [，#p("supervisor_org")] }]))
    }
    v(12pt)
    [[摘要] #slots.abstract]
    if meta.keywords_list.len()>0 { block([[关键词] #meta.keywords_list.join("，")]) }
  }
  if "abstract-en" in slots {
    next()
    {
      let et=if english-title=="" {meta.title} else {english-title}
      show heading.where(level:1): _=>align(center,par(justify: false, first-line-indent: 0pt, text(font:latin-serif,size:18pt,weight:"bold",et)))
      roman-section([外文摘要])
    }
    {
      set text(font:latin-serif+zh-serif)
      let latin = if named {meta.authors.map(a=>a.at("name_en",default:a.at("name-en",default:a.name))).filter(x=>x!="")} else {()}
      if latin.len()>0 {
        v(12pt)
        align(center,[Student: #latin.join(", ")#if p("college_en")!="" {[, #p("college_en")]} else if p("college")!="" {[, #p("college")]}])
      }
      if p("supervisor_en")!="" or p("supervisor")!="" {
        align(center,[Supervisor: #if p("supervisor_en")!=""{p("supervisor_en")}else{p("supervisor")}#if p("supervisor_org_en")!="" {[, #p("supervisor_org_en")]}else if p("supervisor_org")!=""{[, #p("supervisor_org")]}])
      }
      v(12pt)
      [[Abstract] #s("abstract-en")]
      if meta.keywords_en_list.len()>0 { block([[Keywords] #meta.keywords_en_list.join(", ")]) }
    }
  }
  next()
  fm([目次页])
  {
    set text(font:face,size:12pt)
    set par(first-line-indent:0pt)
    show outline.entry.where(level:1):set text(font:zh-sans,weight:"bold")
    outline(title:none,depth:2,indent:2em)
  }
  [#metadata(none)<yang-toc-end>]
  pagebreak(weak:true,to:"odd")
  set page(numbering:"1",header:body-head,footer:body-foot)
  counter(page).update(1)
  {
    block(above:12pt,below:12pt,fm(meta.title))
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if not arts { numbering("1.1",..a) }
      else if a.len()==1 { numbering("一、",a.first()) }
      else if a.len()==2 { numbering("（一）",a.last()) }
      else if a.len()==3 { numbering("1.",a.last()) } else { numbering("（1）",a.last()) }
    })
    show heading.where(level:1):h=>{
      let k=counter(heading).at(h.location()).first()
      if k>1 { next() }
      chapter-no.update(k)
      current.update(h.body)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      if arts { pad(left:2em,h) } else { h }
    }
    show heading.where(level:2):h=>if arts {pad(left:2em,h)} else {h}
    show heading.where(level:3):h=>if arts {pad(left:2em,h)} else {h}
    slots.body
  }
  if slots.bibliography!=none {
    next()
    current.update([参考文献])
    show heading.where(level:1):h=>align(center,text(size:14pt,h))
    roman-section([参考文献])
    text(size:10.5pt,render-bib(slots.bibliography,leading:7.5pt,entry-spacing:7.5pt))
  }
  if named and "acknowledgements" in slots {
    next()
    current.update([致谢])
    show heading.where(level:1):h=>align(center,text(size:15pt,h))
    roman-section([致谢])
    slots.acknowledgements
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      show math.equation.where(block:true):set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if "appendix" in slots {pagebreak(weak:true);render-appendix(slots.appendix)}
}
