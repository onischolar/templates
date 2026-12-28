#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=10.5pt
  let pitch=16.5pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let nfmt(..n)={
    let p=n.pos()
    let i=p.last()
    if p.len()==1{[#numbering("一",i)、]}
    else if p.len()==2{[（#numbering("一",i)）]}
    else if p.len()==3{[#i. ]}
    else{[（#i）]}
  }
  set heading(numbering:nfmt)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else if h.numbering==nfmt {nfmt(..counter(heading).at(h.location()))} else {[#numbering(h.numbering,..counter(heading).at(h.location())) ]}
    block(width:100%,sticky:true,above:pitch,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      align(if h.level==1{center}else{left},text(font:zh-sans,size:if h.level==1{12pt}else{size},[#n#h.body]))
    })
  }
  let foot=counter(footnote)
  set footnote.entry(separator:line(length:40%,stroke:.4pt),gap:4pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let full(c,font:zh-serif,size:size,weight:"regular",where:left,gap:lead)=block(
    width:100%,above:gap,below:gap,align(where,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(3pt,pitch - size),spacing:lead,justify:where==left)
      c
    })
  )
  let notes=if meta.is_blind{()}else{(
    if g("funding")!=""{[［基金项目］#g("funding")]},
    if g("author_bio")!=""{[［作者简介］#g("author_bio")]},
    if g("author_bio")=="" and authors.len()>0{
      [［作者简介］#authors.map(a=>[
        #a.name#if a.affiliation_list.len()>0{[，#a.affiliation_list.map(u=>u.name).dedup().join("；")]}
      ]).join("；")]
    },
    if has("acknowledgements"){[致谢：#s("acknowledgements")]},
  ).filter(x=>x!=none)}
  full([#meta.title#if notes.len()>0{
    footnote(numbering:_=>if g("funding")!=""{"*"}else{""},notes.join(linebreak()))
  }],font:zh-serif,size:16pt,weight:"bold",where:center,gap:12pt)
  if notes.len()>0{counter(footnote).update(0)}
  if authors.len()>0{full(authors.map(a=>a.name).join("　"),font:zh-kai,size:11pt,where:center)}
  if has("abstract") or meta.keywords_list.len()>0{
    block(width:100%,above:pitch,below:pitch,{
      set text(font:zh-kai,size:size,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead)
      if has("abstract"){[#text(font:zh-sans)[摘要：]#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-sans)[关键词：]#meta.keywords_list.join("；")]}
    })
  }
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if has("appendix"){
    let app-label = [附录]
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,align(center,text(font:zh-sans,size:10.5pt)[参考文献]))
    render-bib(s("bibliography"),size:9pt,leading:6pt,hanging-indent:2em)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    if g("title_en")!=""{full(g("title_en"),font:latin-serif,size:14pt,weight:"bold",where:center,gap:10pt)}
    if has("abstract-en"){full([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{
      full([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)
    }
  }
  if not meta.is_blind{
    if g("contact")!=""{full([联系方式：#g("contact")])}
    for a in authors{
      if a.at("email",default:"") not in (none,""){full([#a.name　#a.email])}
    }
  }
}
