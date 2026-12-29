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
  let h0(t,sz:16pt,f:zh-sans)=align(center,text(font:f,size:sz,weight:"bold",t))
  let field(k,v)=grid(columns:(29mm,1fr),align:(left+bottom,center+bottom),
    [#k：],block(width:100%,inset:(bottom:2pt),stroke:(bottom:.55pt),[#v]))
  let roman=context align(center,text(size:10.5pt,numbering("I",counter(page).get().first())))
  let arabic=context align(center,text(size:10.5pt,str(counter(page).get().first())))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:30mm,y:25mm),numbering:none)
  set text(font:face,size:10.5pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:9.5pt,spacing:9.5pt,first-line-indent:(amount:2em,all:true))
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:9.5pt,below:9.5pt)
  show heading:set text(font:zh-sans,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:10.5pt)
  show heading.where(level:4):set text(size:10.5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set text(font:zh-sans,size:9pt,weight:"bold")
  show figure.caption:c=>context {
    if query(figure.where(kind:c.kind)).len()==1 and c.kind in (image,table) {align(center,c.body)} else {c}
  }
  show table:set text(font:face,size:9pt,weight:"regular")
  show figure.where(kind:table):f=>context {
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(c=>c.func()==table.hline) {
        table(columns:h.children.len(),align:t.align,inset:t.inset,stroke:none,
          table.header(table.hline(stroke:1.5pt),..h.children,table.hline(stroke:.5pt)),
          ..t.children.slice(1),table.hline(stroke:1.5pt))
      } else {t}
    }
    let height=measure(block(width:150mm,f)).height
    if height<=247mm {block(breakable:false,f)} else {f}
  }
  show math.equation.where(block:true):set math.equation(numbering:"(1)",supplement:[式])
  {
    set par(first-line-indent:0pt)
    block(width:100%,inset:(left:2pt),image("assets/school-emblem.png",width:64.8pt,alt:"河南农业大学校徽"))
    v(35pt)
    align(center,image("assets/school-wordmark.png",width:297.7pt,alt:"河南农业大学"))
    v(14pt)
    h0([本科生毕业论文（设计）],sz:26pt)
    v(28pt)
    h0(meta.title,sz:18pt)
    if english-title!="" {v(8pt);align(center,par(justify: false,first-line-indent:0pt,text(font:latin-serif,size:18pt,weight:"bold",english-title)))} else {v(42pt)}
    v(50pt)
    align(center,block(width:100mm,{
      set text(size:15pt)
      for (k,vv) in (("学　　院",p("college")),("学生姓名",names.join("、")),("学　　号",p("student_code")),
        ("专　　业",p("major")),("指导教师",p("advisor"))) {
        field(k,vv);v(8.5pt)
      }
    }))
    v(37pt)
    align(center,text(size:15pt,[撰写日期：#g("submit_date")]))
  }
  next()
  v(1em)
  h0([目　　录])
  v(1.5em)
  {
    set text(font:face,size:12pt)
    set par(first-line-indent:0pt)
    show outline.entry:set text(font:face,size:12pt,weight:"regular")
    show outline.entry:set block(above:9pt,below:9pt)
    outline(title:none,depth:3,indent:2em)
  }
  next()
  set page(numbering:"I",footer:roman)
  counter(page).update(1)
  if "abstract" in slots {
    v(1em)
    {
      show heading.where(level:1):h=>h0(h.body)
      heading(numbering:none)[摘　　要]
    }
    slots.abstract
    if meta.keywords_list.len()>0 {par([#text(font:zh-sans,weight:"bold",[关键词：])#meta.keywords_list.join("；")])}
    next()
  }
  if "abstract-en" in slots {
    v(1em)
    {
      set text(font:latin-serif+zh-serif)
      show heading.where(level:1):h=>h0(h.body,f:latin-serif)
      heading(numbering:none)[Abstract]
      slots.at("abstract-en")
      if meta.keywords_en_list.len()>0 {par([*Key words:* #meta.keywords_en_list.join("; ")])}
    }
    next()
  }
  set page(numbering:"1",footer:arabic)
  counter(page).update(1)
  {
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if a.len()<=4 {numbering("1.1",..a)}
      else if a.len()==5 {numbering("（1）",a.last())} else {numbering("1）",a.last())}
    })
    slots.body
  }
  if slots.bibliography!=none {
    next()
    v(1em)
    {
      show heading.where(level:1):h=>h0(h.body,sz:14pt)
      heading(numbering:none)[参考文献]
    }
    render-bib(slots.bibliography,leading:9.5pt,entry-spacing:9.5pt)
  }
  if named and "acknowledgements" in slots {
    next()
    v(1em)
    {
      show heading.where(level:1):h=>h0(h.body)
      heading(numbering:none)[致　　谢]
    }
    set text(size:12pt)
    set par(leading:8pt,spacing:8pt)
    slots.acknowledgements
  }
  if "appendix" in slots {
    next()
    {show heading.where(level:1):h=>h0(h.body);heading(numbering:none)[附录]}
    {set heading(outlined:false);slots.appendix}
  }
  if named {
    for key in ("declaration","authorisation","ai-disclosure") {
      if key in slots {next();slots.at(key)}
    }
  }
}
