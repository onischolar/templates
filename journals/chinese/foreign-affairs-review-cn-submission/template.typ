#import "/__oni__/prelude.typ": *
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
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%A4%96%E4%BA%A4%E8%AF%84%E8%AE%BA/%E5%A4%96%E4%BA%A4%E8%AF%84%E8%AE%BA.csl")
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let body-size=9.7pt
  let pitch=17.6pt
  let lead=pitch - body-size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:182mm,height:258mm,margin:(x:27.65mm,top:28mm,bottom:27mm),
    numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:body-size,lang:"zh",top-edge:1em,bottom-edge:0pt)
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
    let n=if h.numbering==none{[]}else{if h.supplement==[附录]{[#numbering(h.numbering, ..counter(heading).at(h.location())) ]}else{nfmt(..counter(heading).at(h.location()))}}
    block(width:100%,sticky:true,above:pitch,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(if h.level==1{center}else{left},pad(left:if h.level==1{0pt}else{2em},
        text(font:zh-sans,weight:"regular",size:if h.level==1{13pt}else{body-size},[#n#h.body])))
    })
  }
  let hasstar=not meta.is_blind and (authors.len()>0 or g("funding")!="" or g("author_bio")!="" or g("contact")!="" or has("acknowledgements"))
  let cite-targets=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in cite-targets) {l.body}else{l}
  set footnote.entry(separator:line(length:25%,stroke:.4pt),gap:2.5pt,clearance:9pt)
  show footnote.entry:set text(font:zh-serif,size:7.28pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let full(c,font:zh-serif,size:body-size,weight:"regular",where:left,gap:lead)=block(width:100%,above:gap,below:gap,align(where,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:where==left)
    c
  }))
  let star-note={
    if authors.len()>0{
      authors.map(a=>[
        #a.name#if a.affiliation_list.len()>0{[，#a.affiliation_list.map(u=>u.name).dedup().join("；")]}
        #if a.at("email",default:"") not in (none,""){[，#a.email]}
      ]).join("；")
      if g("postal_codes")!=""{[（#g("postal_codes")）]}
      [。]
    }
    if g("author_bio")!=""{[#g("author_bio")。]}
    if g("contact")!=""{[#g("contact")。]}
    if g("funding")!=""{[#g("funding")。]}
    if has("acknowledgements"){s("acknowledgements")}
  }
  full([#meta.title#if hasstar and authors.len()==0 and g("subtitle")==""{footnote(numbering:_=>"*",star-note)}],
    font:zh-sans,size:19.7pt,where:left,gap:12pt)
  if g("subtitle")!=""{
    full([——#g("subtitle")#if hasstar and authors.len()==0{footnote(numbering:_=>"*",star-note)}],size:14pt,where:left)
  }
  if authors.len()>0{
    full([#authors.map(a=>a.name).join("　")#if hasstar{footnote(numbering:_=>"*",star-note)}],font:zh-kai,size:13.1pt,where:left,gap:pitch)
  }
  counter(footnote).update(0)
  if has("abstract") or meta.keywords_list.len()>0{
    block(width:100%,inset:(x:7.4mm),above:pitch,below:pitch,{
      set text(font:zh-fangsong)
      set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead)
      if has("abstract"){[#text(font:zh-sans)[摘　要　]#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-sans)[关键词　]#meta.keywords_list.join("　")]}
    })
    // Ordinary published papers start the main text on the leaf after the abstract.
    if has("body"){pagebreak(weak:true)}
  }
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:c=>block(width:100%,sticky:true,align(center,{
    set text(size:9pt,weight:"regular")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  show figure:set block(above:pitch,below:pitch)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if has("appendix"){render-appendix(s("appendix"))}
  if other-style and slots.at("bibliography", default: none) not in (none, [], [ ]) {
    parbreak()
    slots.at("bibliography", default: none)
  } else if not other-style and slots.at("bib_manual", default: none) not in (none, [], [ ]) {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    set text(font:latin-serif,size:9.7pt,top-edge:1em,bottom-edge:0pt)
    if g("title_en")!=""{full(g("title_en"),font:latin-serif,size:12pt,weight:"bold",where:left,gap:12pt)}
    if authors.len()>0{
      let en=authors.map(a=>a.at("name_en",default:"")).filter(x=>x not in (none,""))
      if en.len()>0{full(en.join("　"),font:latin-serif,size:10pt)}
    }
    if has("abstract-en"){full([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{full([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
