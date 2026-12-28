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
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let body-size=12pt
  let pitch=21pt
  let lead=pitch - body-size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:26mm,top:30mm,bottom:28mm),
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
  set heading(numbering:if g("sections")=="unnumbered"{none}else{nfmt})
  show heading:h=>context{
    let special=h.level==1 and h.body in ([引子],[引言],[结论],[结语])
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,above:pitch,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(if h.level==1{center}else{left},text(font:zh-sans,size:if h.level==1{13pt}else{12pt},[#n#h.body]))
    })
  }
  let cite-targets=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in cite-targets) {l.body}else{l}
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:44%,stroke:.4pt),gap:4pt,clearance:12pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let full(c,font:zh-serif,size:body-size,weight:"regular",where:left,gap:lead)=block(
    width:100%,above:gap,below:gap,align(where,{
      set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:where==left)
      c
    })
  )
  full(meta.title,font:zh-sans,size:19pt,weight:"bold",gap:10pt)
  if g("subtitle")!=""{
    line(length:100%,stroke:.45pt)
    full([——#g("subtitle")],font:zh-kai,size:16pt,where:right,gap:7pt)
  }
  if has("abstract") or meta.keywords_list.len()>0{
    block(width:100%,inset:(x:9mm),above:pitch,below:pitch,{
      set text(font:zh-kai,size:11pt)
      set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
      if has("abstract"){[#text(font:zh-sans)[内容提要：]#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-sans)[关键词：]#meta.keywords_list.join("　")]}
    })
  }
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:c=>block(width:100%,sticky:true,align(center,{
    set text(size:10pt,weight:"regular")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  show figure:set block(above:pitch,below:pitch)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  let content-body=s("body")
    let unnumbered-parent=false
    for item in content-body.at("children",default:(content-body,)){
      if item.func()==heading{
        if item.depth==1{unnumbered-parent=item.body in ([引子],[引言],[结论],[结语])}
        if item.depth==1 and unnumbered-parent{{set heading(numbering:none);item}}else{item}
      }else{item}
    }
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
  if not meta.is_blind{
    if g("funding")!=""{full([基金项目：#g("funding")])}
    if has("acknowledgements"){full([致谢：#s("acknowledgements")])}
    for a in authors{
      let units=a.affiliation_list.map(u=>u.name).filter(n=>n not in (none,"")).dedup()
      full([#a.name#if units.len()>0{[　#units.join("；")]}#if g("postcode")!=""{[　#g("postcode")]}],
        font:zh-kai,where:right)
    }
  }
}
