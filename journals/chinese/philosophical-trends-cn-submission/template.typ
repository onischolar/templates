#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let body-size=11.84pt
  let pitch=19.2pt
  let lead=pitch - body-size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:210mm,height:285mm,margin:(x:28.6mm,top:25.5mm,bottom:29mm),
    numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:body-size,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let nfmt(..n)={
    let p=n.pos()
    let i=p.last()
    if p.len()==1{[#numbering("一",i)　]}
    else if p.len()==2{[（#numbering("一",i)）]}
    else if p.len()==3{[#i. ]}
    else{[（#i）]}
  }
  set heading(numbering:nfmt)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else if h.numbering==nfmt {nfmt(..counter(heading).at(h.location()))} else {[#numbering(h.numbering,..counter(heading).at(h.location())) ]}
    block(width:100%,sticky:true,above:pitch,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(if h.level==1{center}else{left},pad(left:if h.level==1{0pt}else{2em},
        text(font:if h.level==1{zh-sans}else{zh-serif},weight:"regular",size:if h.level==1{13.7pt}else{body-size},[#n#h.body])))
    })
  }
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:40%,stroke:.4pt),gap:3pt,clearance:9pt)
  show footnote.entry:set text(font:zh-serif,size:10.3pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let full(c,font:zh-serif,size:body-size,weight:"regular",where:left,gap:lead)=block(width:100%,above:gap,below:gap,align(where,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:where==left)
    c
  }))
  let field(label,value)=if value not in (none,[], ""){
    full([#text(font:zh-sans)[#label]#value])
  }
  if not meta.is_blind{
    field([作者联系方式：],g("contact"))
    field([作者简介：],g("author_bio"))
    for a in authors{
      if a.at("email",default:"") not in (none,""){full([#a.name　#a.email],size:10.3pt)}
    }
  }
  let fund=not meta.is_blind and (g("funding")!="" or has("acknowledgements"))
  let fund-note={
    if g("funding")!=""{g("funding")}
    if has("acknowledgements"){if g("funding")!=""{linebreak()};s("acknowledgements")}
  }
  full([#meta.title#if fund and g("subtitle")==""{footnote(numbering:_=>"*",fund-note)}],
    size:19.7pt,weight:"regular",where:center,gap:12pt)
  if g("subtitle")!=""{
    full([——#g("subtitle")#if fund{footnote(numbering:_=>"*",fund-note)}],font:zh-fangsong,size:14.75pt,where:center)
  }
  if fund{counter(footnote).update(0)}
  if authors.len()>0{full(authors.map(a=>a.name).join("　"),font:zh-kai,size:14.75pt,where:center,gap:pitch)}
  if has("abstract") or meta.keywords_list.len()>0 or g("classification")!=""{
    block(width:100%,inset:(x:8.5mm),above:pitch,below:pitch,{
      set text(font:zh-kai)
      set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead)
      if has("abstract"){[#text(font:zh-sans)[［摘　要］]#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-sans)[［关键词］]#meta.keywords_list.join("　")];parbreak()}
      if g("classification")!=""{[#text(font:zh-sans)[［中图分类号］]#g("classification")]}
    })
  }
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:c=>block(width:100%,sticky:true,align(center,{
    set text(size:10.3pt,weight:"regular")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  show figure:set block(above:pitch,below:pitch)
  show table.cell:set text(size:10.3pt)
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
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:10.3pt)[参考文献])
    render-bib(s("bibliography"),size:10.3pt,leading:7pt,hanging-indent:1em)
  }
  if authors.len()>0{
    let units=authors.map(a=>a.affiliation_list.map(u=>u.name)).flatten().dedup()
    if units.len()>0{full([（作者单位：#units.join("；")）],font:zh-kai,where:right,gap:pitch)}
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    set text(font:latin-serif,size:10.5pt,top-edge:1em,bottom-edge:0pt)
    if g("title_en")!=""{full(g("title_en"),font:latin-serif,size:12pt,weight:"bold",where:center,gap:12pt)}
    if has("abstract-en"){full([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{full([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
