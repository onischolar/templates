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
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%AD%E5%A4%96%E6%B3%95%E5%AD%A6/%E4%B8%AD%E5%A4%96%E6%B3%95%E5%AD%A6.csl")
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=9.7pt
  let pitch=16.8pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:541.08pt,height:753.37pt,margin:(x:65.6pt,top:76pt,bottom:69pt),
    header-ascent:15pt,footer-descent:15pt,
    header:context if here().page()>1{
      block(width:100%,{
        align(if calc.odd(here().page()){right}else{left},text(font:zh-serif,size:8.25pt,
          if calc.odd(here().page()){meta.title}else{[中外法学]}))
        v(1pt)
        line(length:100%,stroke:.4pt)
      })
    },
    footer:context align(if calc.odd(here().page()){right}else{left},
      text(size:9.7pt,"· " + str(counter(page).get().first()) + " ·")))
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
    let n=if h.numbering==none{[]}else{if h.supplement==[附录]{[#numbering(h.numbering, ..counter(heading).at(h.location())) ]}else{nfmt(..counter(heading).at(h.location()))}}
    block(width:100%,sticky:true,above:pitch,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      align(if h.level==1{center}else{left},pad(left:if h.level==1{0pt}else{2em},
        text(font:zh-serif,size:if h.level==1{13.1pt}else{size},weight:if h.level==2{"bold"}else{"regular"},[#n#h.body])))
    })
  }
  let cite-targets=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in cite-targets) {l.body}else{l}
  set footnote(numbering:"〔1〕")
  set footnote.entry(separator:line(length:40%,stroke:.4pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:8.25pt,top-edge:8.25pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  let full(c,font:zh-serif,size:size,weight:"regular",where:left,gap:lead)=block(
    width:100%,above:gap,below:gap,align(where,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:where==left)
      c
    })
  )
  let double-rule()={
    line(length:100%,stroke:.35pt)
    v(1.2pt)
    line(length:100%,stroke:.35pt)
  }
  v(8pt,weak:false)
  full([中外法学  #text(font:latin-serif)[Peking University Law Journal]],size:8.25pt,gap:0pt)
  v(53pt)
  pad(left:31.7pt,right:16pt,full(meta.title,size:22.51pt,gap:8pt))
  v(31pt)
  let notes=if meta.is_blind{()}else{(
    if g("author_bio")!=""{g("author_bio")},
    if g("author_bio")=="" and authors.len()>0{
      let units=authors.map(a=>a.affiliation_list.map(u=>u.name)).flatten().filter(n=>n not in (none,"")).dedup()
      if units.len()>0{units.join("；")}
    },
    if g("funding")!=""{g("funding")},
    if has("acknowledgements"){s("acknowledgements")},
  ).filter(x=>x!=none)}
  if authors.len()>0{
    pad(right:36pt,full([#authors.map(a=>a.name).join("　")#if notes.len()>0{
      footnote(numbering:_=>"*",notes.join(linebreak()))
    } ],font:zh-kai,size:11.16pt,where:right,gap:lead))
  }else if notes.len()>0{footnote(numbering:_=>"*",notes.join(linebreak()))}
  if notes.len()>0{counter(footnote).update(0)}
  if has("abstract") or meta.keywords_list.len()>0{
    v(18pt)
    block(width:100%,inset:(x:20.8pt),above:pitch,below:pitch,{
      double-rule()
      v(6pt)
      set text(font:zh-fangsong,size:8.73pt,top-edge:8.73pt,bottom-edge:0pt)
      set par(first-line-indent:(amount:2em,all:true),leading:7.2pt,spacing:7.2pt,justify:true)
      if has("abstract"){[#text(font:zh-sans)[摘　要　]#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-sans)[关 键 词　]#meta.keywords_list.join("　")]}
      v(6pt)
      double-rule()
    })
  }
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(align:(x,y)=>if y==0{center}else{left+top},inset:3pt)
  show table.cell:set text(size:8.73pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if has("appendix"){render-appendix(s("appendix"))}
  if other-style and slots.at("bibliography", default: none) not in (none, [], [ ]) {
    parbreak()
    slots.at("bibliography", default: none)
  } else if not other-style and slots.at("bib_manual", default: none) not in (none, [], [ ]) {
    let bib-lang=meta.at("lang",default:"zh-CN")
    let review-note=if bib-lang in ("zh-TW","zh-HK","zh-Hant"){[手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。]}
      else if bib-lang.starts-with("zh"){[手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。]}
      else{[Manually entered references are shown only in the complete checking copy, not in the note-style submission.]}
    block(width:100%,above:6pt,below:6pt,review-note)
    if meta.at("output_part",default:"complete")=="complete"{slots.at("bib_manual",default:none)}
  }
  if has("abstract-en") or meta.keywords_en_list.len()>0{
    block(width:100%,above:pitch,below:pitch,{
      double-rule()
      v(6pt)
      set text(font:latin-serif,size:8.73pt,top-edge:8.73pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
      if has("abstract-en"){[#strong[Abstract: ]#s("abstract-en")];parbreak()}
      if meta.keywords_en_list.len()>0{[#strong[Key Words: ]#meta.keywords_en_list.join(", ")]}
      v(6pt)
      double-rule()
    })
  }
}
