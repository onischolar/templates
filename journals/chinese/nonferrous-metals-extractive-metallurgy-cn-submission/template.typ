#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  // Notes in the front matter remain readable without relying on page-bottom
  // placement inside a floating full-width block.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let p(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let review=p("layout",default:"journal")=="review"
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let entries=authors.map(a=>a.affiliation_list).flatten()
  let units=entries.map(a=>a.name).filter(has).dedup()
  let english-unit(u)={
    let item=entries.find(a=>a.name==u and has(a.at("name_en",default:none)))
    if item==none{none}else{item.name_en}
  }
  let person(a,en:false)={
    let n=if en{a.name_en}else{a.name}
    let nums=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#n#if units.len()>1 and nums.len()>0{super(nums.join(", "))}#if a.at("corresponding",default:false){super("*")}]
  }
  let unit-lines(en:false)=units.enumerate().filter(((i,u))=>not en or has(english-unit(u))).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{english-unit(u)}else{u}]).join(linebreak())
  let body-size=if review{12pt}else{10.5pt}
  let line-size=if review{24pt}else{16pt}
  let lead=line-size - body-size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:if review{25.4mm}else{20mm},y:25.4mm),columns:if review{1}else{2},numbering:"1",number-align:center+bottom)
  set columns(gutter:7mm)
  set text(font:zh-serif,size:body-size,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(c,font:zh-serif,size:body-size,weight:"regular",pos:left,above:0pt,below:lead,inset:0pt,sticky:false)=block(width:100%,above:above,below:below,inset:(left:inset,right:inset),sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:pos==left)
    align(pos,c)
  })
  let front={
    if p("article_type",default:"research")=="special" and has(p("special_issue")){row(p("special_issue"),weight:"bold",pos:left)}
    row(meta.title,size:if review{16pt}else{18pt},weight:"bold",pos:center,above:2pt,below:12pt,sticky:true)
    if authors.len()>0{row(authors.map(a=>person(a)).join("，"),size:12pt,pos:center,below:8pt)}
    if units.len()>0{row([（#unit-lines()）],size:if review{12pt}else{10pt},pos:center,below:12pt)}
    if has(s("abstract")){row([#strong[摘要：]#s("abstract")],size:if review{12pt}else{9pt},inset:if review{0pt}else{7mm})}
    if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],size:if review{12pt}else{9pt},inset:if review{0pt}else{7mm})}
    if has(p("clc")) or has(p("document_code")){row([#if has(p("clc")){[#strong[中图分类号：]#p("clc")]} #h(2em) #if has(p("document_code")){[#strong[文献标志码：]#p("document_code")]}],size:if review{12pt}else{9pt},inset:if review{0pt}else{7mm})}
    if review and has(p("format_reason")){row([#strong[排版说明：]#p("format_reason")])}
  }
  let note-fields=(("funding","基金项目"),("author_bio","作者简介"),("correspondence","通信作者"))
  let note-content={
    if not review {line(length:38%,stroke:0.5pt)}
    for (k,l) in note-fields {
      if has(p(k)){row([#l：#p(k)],size:if review{10.5pt}else{9pt},below:2pt)}
    }
  }
  let notes-present=named and note-fields.any(((k,l))=>has(p(k)))
  if review {
    front
    if notes-present {
      footnote(numbering:_=>[],note-content)
      counter(footnote).update(0)
    }
  }else{
    context {
      let h=measure(front,width:170mm).height
      let nh=if notes-present{measure(note-content,width:170mm).height}else{0pt}
      if h+nh>530pt {
        set page(columns:1)
        front
        if notes-present{note-content}
      }else{
        place(top,scope:"parent",float:true,clearance:10pt,front)
        if notes-present{place(bottom,scope:"parent",float:true,clearance:8pt,note-content)}
      }
    }
  }
  set heading(numbering:"1.1.1",supplement:[节])
  show heading:set text(font:zh-sans,size:body-size,weight:"bold")
  show heading.where(level:1):set text(size:if review{12pt}else{12pt})
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:lead,below:lead)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:if review{10.5pt}else{9pt},weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:lead)
  show figure.caption:set align(center)
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table:set text(size:if review{10.5pt}else{9pt})
  show table:set par(first-line-indent:0pt,leading:if review{5.25pt}else{4.5pt},justify:false)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  s("body")
  if named and has(s("acknowledgements")){
    row([致谢],weight:"bold",above:lead,sticky:true)
    s("acknowledgements")
  }
  if has(s("symbols")){
    row([符号说明],weight:"bold",above:lead,sticky:true)
    s("symbols")
  }
  if has(s("appendix")){
    render-appendix(s("appendix"))
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献],weight:"bold",pos:center,above:lead,sticky:true)
    render-bib(s("bibliography"),size:if review{12pt}else{9pt},leading:if review{12pt}else{4.5pt},hanging-indent:2em)
  }
  if named and has(p("contribution")){row([#strong[作者贡献：]#p("contribution")],above:lead)}
  if has(p("conflict")){row([#strong[利益冲突：]#p("conflict")],above:lead)}
  if has(p("statement")){row([#strong[声明：]#p("statement")],above:lead)}
  if has(p("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    {
      set page(columns:1)
      pagebreak(weak:true)
      set text(font:latin-serif,lang:"en")
      if has(p("title_en")){row(p("title_en"),font:latin-serif,size:if review{16pt}else{15pt},weight:"bold",pos:center,below:12pt,sticky:true)}
      let ens=authors.filter(a=>has(a.at("name_en",default:none)))
      if ens.len()>0{row(ens.map(a=>person(a,en:true)).join(", "),font:latin-serif,size:11pt,pos:center)}
      if units.any(u=>has(english-unit(u))){row([(#unit-lines(en:true))],font:latin-serif,size:10.5pt,pos:center,below:12pt)}
      if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:if review{12pt}else{10.5pt})}
      if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:if review{12pt}else{10.5pt})}
      if named {
        for (k,l) in (("funding_en","Foundation item"),("author_en","First author"),("correspondence_en","Corresponding author")) {
          if has(p(k)){row([#strong[#l:] #p(k)],font:latin-serif,size:9pt)}
        }
      }
    }
  }
}
