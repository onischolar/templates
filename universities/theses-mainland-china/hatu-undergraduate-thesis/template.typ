#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let named=not meta.is_blind
  let p(k)=if named {g(k)} else {""}
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let arts=g("discipline_style")=="humanities"
  let face=zh-serif+latin-serif
  let next()=pagebreak(weak:true)
  let ht(t,sz:16pt)=align(center,text(font:zh-sans,size:sz,weight:"bold",t))
  let field(k,v)=grid(columns:(35mm,1fr),align:(left+bottom,center+bottom),
    [#k：],block(width:100%,inset:(bottom:3pt),stroke:(bottom:.65pt),[#v]))
  let roman=context align(center,text(font:face,size:10.5pt,numbering("I",counter(page).get().first())))
  let arabic=context align(center,text(font:face,size:10.5pt,str(counter(page).get().first())))
  let header=align(center,{
    text(font:face,size:10.5pt,meta.title)
    v(2pt)
    line(length:100%,stroke:.5pt)
  })
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:30mm,right:20mm,top:30mm,bottom:30mm),
    numbering:none,header-ascent:10mm,footer-descent:10mm)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:9pt,spacing:9pt,first-line-indent:(amount:2em,all:true))
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:9pt,below:9pt)
  show heading:set text(font:zh-sans,weight:"bold")
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4):set text(size:12pt)
  set footnote(numbering:n=>[［注#n］])
  set footnote.entry(separator:line(length:50%,stroke:.5pt))
  show footnote.entry:set text(font:face,size:9pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show math.equation.where(block:true):set math.equation(numbering:"(1)",supplement:[式])
  show figure.caption:set text(font:zh-sans,weight:"bold",size:10.5pt)
  show table:set text(font:face,size:10.5pt,weight:"regular")
  show figure.where(kind:table):f=>{
    show table: t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(c=>c.func()==table.hline) {
        table(columns:h.children.len(),inset:t.inset,align:center,stroke:none,
          table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.5pt)),
          ..t.children.slice(1),table.hline(stroke:1pt))
      } else {t}
    }
    f
  }
  {
    set par(first-line-indent:0pt)
    v(2em)
    ht([湖南应用技术学院],sz:24pt)
    align(center,text(font:latin-serif,size:14pt,[Hunan Applied Technology University]))
    v(1em)
    ht([本科生毕业设计（论文）],sz:22pt)
    v(2.5em)
    align(center,block(width:123mm,{
      for (k,vv) in (("题　　目",text(size:14pt,meta.title)),("学生姓名",names.join("、")),
        ("学　　号",p("student_code")),("学　　院",p("college")),("专业班级",p("major_class")),("指导教师",p("advisor"))) {
        v(10pt); field(k,vv)
      }
    }))
    v(2.5em)
    align(center,text(size:14pt,[完成时间：#if g("submit_date")=="" {[　　　　年　　　月]} else {[#g("submit_date")]}]))
  }
  if named {
    next()
    if "declaration" in slots {slots.declaration}
    else {
      ht([湖南应用技术学院],sz:18pt)
      ht([毕业设计（论文）诚信承诺书])
      v(22pt)
      [本人承诺遵循《湖南应用技术学院毕业设计（论文）工作条例》的规定，恪守学术规范，在完成毕业设计（论文）过程中，不弄虚作假，不做伪造或篡改实验数据等违背科学精神的事情；除毕业设计（论文）内容中特别注明和引用外，不剽窃、抄袭他人的学术观点、思想和成果，独立自主完成毕业设计（论文）。如有违反学术道德的行为发生，我同意学校按《湖南应用技术学院本科生学位论文作假行为处理实施细则》和《湖南应用技术学院学生违纪处分办法》的相关条款进行处理，并承担相应的法律责任。]
      v(28pt)
      align(right,[承诺人签名：　　　　　　　])
      v(12pt)
      align(right,[　　　年　　月　　日])
    }
  }
  context if query(heading.where(outlined:true)).len()>0 {
    next()
    set page(numbering:"I",footer:roman)
    counter(page).update(1)
    v(1em)
    ht([目　　录])
    v(2em)
    {
      set par(first-line-indent:0pt)
      show outline.entry:set block(above:6pt,below:6pt)
      show outline.entry:set text(font:face,size:12pt,weight:"regular")
      outline(title:none,depth:2,indent:2em)
    }
  }
  next()
  set page(numbering:"1",header:header,footer:arabic)
  counter(page).update(1)
  if "abstract" in slots {
    heading(numbering:none)[摘要]
    slots.abstract
    if meta.keywords_list.len()>0 {par([#text(font:zh-sans,weight:"bold",[关键词：])#meta.keywords_list.join("；")])}
    next()
  }
  if "abstract-en" in slots {
    {
      show heading.where(level:1):set text(font:latin-serif)
      set text(font:latin-serif+zh-serif)
      heading(numbering:none)[Abstract]
      slots.at("abstract-en")
      if meta.keywords_en_list.len()>0 {par([*Keywords:* #meta.keywords_en_list.join(", ")])}
    }
    next()
  }
  {
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if not arts {numbering("1.1",..a)}
      else if a.len()==1 {numbering("一、",a.first())}
      else if a.len()==2 {numbering("（一）",a.last())}
      else if a.len()==3 {numbering("1.",a.last())} else {numbering("（1）",a.last())}
    })
    show heading.where(level:1):h=>{
      if not arts and counter(heading).at(h.location()).first()>1 {next()}
      h
    }
    slots.body
  }
  if slots.bibliography!=none {
    next()
    heading(numbering:none)[参考文献]
    set text(size:10.5pt)
    set par(first-line-indent:0pt,hanging-indent:2em)
    render-bib(slots.bibliography,leading:9pt,entry-spacing:9pt)
  }
  if named and "acknowledgements" in slots {
    next()
    heading(numbering:none)[致谢]
    slots.acknowledgements
  }
  if "appendix" in slots {
    next()
    heading(numbering:none)[附录]
    {set heading(outlined:false); slots.appendix}
  }
}
