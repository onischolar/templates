#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let p(k, default: "") = meta.at(k, default: default)
  let named = not meta.is_blind
  let doctor = p("doctoral", default:false)
  let kind = if doctor {"博士"} else {"硕士"}
  let typ = kind + "学位论文"
  let degree = p("degree_type",default:"学术学位")
  let nam = if named {meta.authors.map(a=>a.name).join("、")} else {""}
  let geo = (x:3.2cm,y:3.8cm)
  set document(title:meta.title,author:if named {meta.authors.map(a=>a.name)} else {()})
  set text(font:latin-serif+zh-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:9.6pt,spacing:9.6pt,first-line-indent:(amount:2em,all:true))
  let linefield(title,val)=grid(columns:(42mm,1fr),[#title：],block(width:100%,below:0pt,stroke:(bottom:.5pt),inset:(bottom:2pt),val))
  let cover() = page(paper:"a4",margin:geo,header:none,footer:none)[
    #set par(first-line-indent:0pt,justify:false,spacing:5pt,leading:5pt)
    #grid(columns:(1fr,auto),[分类号：#p("clc")],[单位代码：10312],
      [密　级：#p("confidentiality")],[学　　号：#if named {p("student_id")}])
    #v(23pt)
    #align(center)[#image("seal.jpg",width:17mm)#h(5mm)#image("wordmark.jpg",width:50mm)
      #v(24pt)
      #text(size:36pt,font:zh-serif,weight:"bold",typ)
      #v(12pt)
      #text(size:17pt,font:zh-serif)[（#degree）]]
    #v(32pt)
    #text(font:zh-fangsong,size:18pt,linefield("题　　目",meta.title))
    #v(13pt)
    #text(font:zh-fangsong,size:16pt)[
      #linefield("研 究 生",nam)#v(10pt)
      #linefield("指导教师",if named {p("supervisor")} else {""})#v(10pt)
      #linefield("学科专业",p("discipline"))#v(10pt)
      #linefield("学院名称",if named {p("school")} else {""})#v(10pt)
      #linefield("论文答辩时间",if named {p("defense_date")} else {""})]
  ]
  cover()
  if named {
    cover()
    if p("declaration_pdf") != ""{oni-embed-pdf-pages(p("declaration_pdf"))}
    else{
      page(paper:"a4",margin:geo,header:none,footer:none)[
        #align(center,text(font:zh-sans,size:16pt)[南京医科大学\ 学位论文原创性声明])
        #v(16pt)
        本人郑重声明：所呈交的论文是本人在导师的指导下，独立进行研究工作所取得的成果。除了文中特别加以标注引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写的成果作品。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律后果由本人承担。
        #v(7pt)
        #align(right)[作者签名：　　　　　　日期：　　年　　月　　日\ 导师签名：　　　　　　日期：　　年　　月　　日]
        #v(16pt)
        #align(center,text(font:zh-sans,size:16pt)[学位论文版权使用授权书])
        #v(12pt)
        本学位论文作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权南京医科大学将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。
        #v(7pt)
        本学位论文属于（请在以下相应方框内打“√”）：\
        1、公开□。\
        2、申请并批准了内部□，在　　年后适用本授权书。\
        3、申请并批准了按“涉密论文”处理□，在　　年后解密适用本授权书。
        #v(7pt)
        #align(right)[作者签名：　　　　　　日期：　　年　　月　　日\ 导师签名：　　　　　　日期：　　年　　月　　日]
      ]
    }
  }
  let head = align(right,text(size:9pt,font:zh-serif,"南京医科大学"+typ))
  let foot = context align(center,text(size:10.5pt,font:latin-serif,str(counter(page).get().first())))
  set page(paper:"a4",margin:geo,header:head,footer:none,header-ascent:1cm,footer-descent:1cm)
  set heading(numbering:"1.1")
  show heading: set text(font:zh-sans,size:16pt)
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1): set align(center)
  show heading: set block(above:15pt,below:10pt)
  show outline: set par(first-line-indent:0pt)
  show outline.entry: set text(size:12pt)
  show outline.entry: set block(above:4pt,below:4pt)
  show table: set text(size:10.5pt)
  set table(inset:(x:.4em,y:3pt))
  show table.cell: set par(first-line-indent:0pt)
  show figure.where(kind:image): set figure(numbering:"1",supplement:[图])
  show figure.where(kind:table): set figure(numbering:"1",supplement:[表])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,justify:false)
  show figure.caption: set text(size:10.5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set footnote(numbering:n=>context{
    let notes=query(footnote)
    if n>0 and n<=notes.len() {
      let page=notes.at(n - 1).location().page()
      str(notes.slice(0,n).filter(f=>f.location().page()==page).len())
    }else{str(n)}
  })
  show footnote.entry: set text(size:9pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:3pt)
  let h(title)=heading(numbering:none,title)
  outline(depth:3,title:[目　录])
  pagebreak(weak:true)
  set page(footer:foot)
  counter(page).update(1)
  if "abstract" in slots{
    h([中文摘要])
    slots.abstract
    if meta.keywords_list.len()>0{parbreak();v(9.6pt);[*关键词：*#meta.keywords_list.join("；")]}
    pagebreak(weak:true)
  }
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    if p("title_en")!="" {align(center,text(size:16pt,p("title_en")))}
    show heading:set text(font:latin-serif,size:16pt)
    h([ABSTRACT])
    slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{parbreak();v(9.6pt);[*Keywords:* #meta.keywords_en_list.join("; ")]}
    pagebreak(weak:true)
  }
  let part(key,title) = if key in slots{pagebreak(weak:true);if key in ("introduction","conclusion"){let intro-content=slots.at(key)
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
    if intro-titled{for item in intro-nodes{
      if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
    }}else{h(title);intro-content}}else{h(title);slots.at(key)}}
  part("introduction",[前言])
  pagebreak(weak:true)
  if slots.body.func()==[].func() {
    let prior = false
    for x in slots.body.children{
      if x.func()==heading and x.at("depth",default:1)==1{
        if prior {pagebreak(weak:true)}
        prior=true
      }
      x
    }
  }else{slots.body}
  part("conclusion",[结论])
  if slots.bib_entries.len()>0{
    pagebreak(weak:true)
    h([参考文献])
    set par(first-line-indent:0pt)
    render-bib(slots.at("bib_manual", default: none),size:12pt,leading:6pt,entry-spacing:9.6pt)
    for e in slots.bib_entries {
      block(width:100%,breakable:true,below:9.6pt,{
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
      })
    }
  }else if slots.at("bibliography",default:none) not in (none,[],[ ]){pagebreak(weak:true);h([参考文献]);render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:9.6pt)}
  part("literature-review",[文献综述])
  if "appendix" in slots {
    counter(heading).update(0)
    set heading(numbering: "A.1")
    part("appendix",[附录])
  }
  if named {part("publications",[攻读学位期间发表文章情况]);part("acknowledgements",[致谢])}
  if named and doctor and p("spine",default:false) {
    page(paper:"a4",margin:geo,header:none,footer:none)[
      #align(center+horizon,rotate(90deg,reflow:true,grid(columns:(96mm,39mm,62mm),column-gutter:5mm,align:center+horizon,
        text(font:zh-serif,size:12pt,meta.title),text(font:zh-serif,size:12pt,nam),text(font:zh-serif,size:12pt)[南京医科大学博士学位论文])))
    ]
  }
}
