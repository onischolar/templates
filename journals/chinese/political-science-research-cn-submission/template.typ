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
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%94%BF%E6%B2%BB%E5%AD%A6%E7%A0%94%E7%A9%B6/%E6%94%BF%E6%B2%BB%E5%AD%A6%E7%A0%94%E7%A9%B6.csl")
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let authors=if meta.is_blind{()}else{meta.authors}
  let get(k)=meta.at(k,default:"")
  let fmt(x,s:10pt,f:zh-serif,w:"regular")=text(x,font:f,size:s,weight:w)
  let plain(x)=block(width:100%,{set par(first-line-indent:0pt);x})
  let cen(x)=align(center,plain(x))
  let width=151.5mm
  let names=authors.map(a=>a.name).join("　")
  let hasstar=not meta.is_blind and (get("funding")!="" or "acknowledgements" in slots)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:206mm,height:286mm,margin:(x:27.25mm,top:32mm,bottom:32mm),
    numbering:none,header:none,footer-descent:10mm,
    footer:context align(right,fmt([· #counter(page).display() ·],s:9.5pt)))
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.8pt,spacing:5.8pt)
  let hnum(..n)={
    let a=n.pos();let i=a.last()
    if a.len()==1{[#numbering("一",i)、]}else if a.len()==2{[（#numbering("一",i)）]}
    else if a.len()==3{[#i. ]}else{[（#i）]}
  }
  set heading(numbering:hnum)
  show heading:h=>context{
    let l=h.level
    let b=if h.numbering==none{[]}else{if h.supplement==[附录]{[#numbering(h.numbering, ..counter(heading).at(h.location())) ]}else{hnum(..counter(heading).at(h.location()))}}
    block(width:100%,sticky:true,above:if l==1{19pt}else{6pt},below:if l==1{13pt}else{6pt},
      if l==1{cen(fmt([#b#h.body],s:13pt,f:zh-sans))}
      else{plain(pad(left:2em,fmt([#b#h.body],f:zh-sans)))})
  }
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else{str(n)}
  set footnote.entry(gap:3pt,indent:1em)
  let native=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in native) {l.body}else{l}
  show footnote.entry:e=>context{
    let loc=e.note.location()
    let n=counter(footnote).at(loc).first()
    let mark=numbering(e.note.numbering,..counter(footnote).at(e.note.location()))
    set text(font:zh-serif,size:8pt)
    set par(first-line-indent:0pt,leading:4.8pt,spacing:4.8pt)
    block([#link(loc,numbering(e.note.numbering,..counter(footnote).at(e.note.location())))#h(.6em)#e.note.body])
  }
  let flatten(b)={
    if b.func()==footnote{flatten(b.body)}
    else if not other-style and (b.func()==link and b.dest in native) {flatten(b.body)}
    else if b.func()==[].func(){b.children.map(flatten).join()}
    else if b.func()==par{par(flatten(b.body))}
    else{b}
  }
  let notes(b)={
    if b.func()==footnote{footnote(flatten(b.body))}
    else if b.func()==[].func(){b.children.map(notes).join()}
    else if b.func()==par{par(notes(b.body))}
    else{b}
  }
  let note={
    if get("funding")!=""{get("funding")}
    if "acknowledgements" in slots{if get("funding")!=""{linebreak()};slots.acknowledgements}
  }
  v(12pt)
  cen([#fmt(meta.title,s:20pt)#if hasstar and get("subtitle")==""{footnote(numbering:_=>"*",note)}])
  if get("subtitle")!=""{
    v(8pt)
    cen([#fmt([——#get("subtitle")],s:13pt,f:zh-fangsong)#if hasstar{footnote(numbering:_=>"*",note)}])
  }
  if authors.len()>0{v(20pt);cen(fmt(names,s:13pt,f:zh-kai))}
  if "abstract" in slots or meta.keywords_list.len()>0{
    v(20pt)
    line(length:100%,stroke:.7pt)
    v(-3pt)
    line(length:100%,stroke:.35pt)
    block(width:100%,inset:(x:7mm,y:5pt),{
      set text(font:zh-kai,size:10pt)
      set par(first-line-indent:0pt,leading:5.8pt,spacing:5.8pt)
      if "abstract" in slots{[#fmt([内容提要：],f:zh-sans)#slots.abstract]}
      if meta.keywords_list.len()>0{par([#fmt([关键词：],f:zh-sans)#meta.keywords_list.join("　")])}
    })
    line(length:100%,stroke:.35pt)
    v(-3pt)
    line(length:100%,stroke:.7pt)
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.6em))
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set block(above:12pt,below:12pt)
  show figure.where(kind:image):f=>{
    show figure.caption:c=>cen(fmt(c,s:8.5pt,f:zh-sans,w:"bold"))
    f
  }
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>context{
    set table(align:left+top,inset:(x:3pt,y:3pt),stroke:(_,y)=>(bottom:if y==0{.5pt}else{none}))
    show table:set text(size:9pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    show figure.caption:c=>block(width:100%,sticky:true,above:0pt,below:0pt,
      cen(fmt(c,s:9pt,f:zh-sans,w:"bold")))
    let kids=f.body.at("children",default:())
    let t=if kids.len()>0 and kids.first().func()==table{kids.first()}else{none}
    if t!=none and f.caption!=none{
      let same=t.columns.all(x=>x==auto)
      let w=if same{width}else{measure(t,width:width).width}
      show table.cell:c=>context{
        let head=c.y==0
        let continued=head and here().page()>f.location().page()
        let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let label=block(width:w,above:0pt,below:0pt,align(left,fmt([续表 #no],s:9pt,f:zh-sans,w:"bold")))
        let extra=if continued{measure(label,width:w).height+6pt}else{0pt}
        block(width:if same{w*c.colspan/t.columns.len()}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued{place(top+left,pdf.artifact(label))}
            place(top+left,dy:extra - 2pt,pdf.artifact(line(length:w,stroke:.5pt)))
          }
          if continued{v(extra,weak:false)}
          c
        })
      }
      block(above:12pt,below:12pt,breakable:true,f)
    }else{block(above:12pt,below:12pt,breakable:true,f)}
  }
  notes(slots.body)
  if "appendix" in slots{
    v(10pt)
    render-appendix(notes(slots.appendix))
  }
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
  if authors.len()>0{
    v(10pt)
    set text(font:zh-fangsong,size:10pt)
    let postal=get("postal_codes").replace("；",";").split(";")
    let rows=authors.enumerate().map(((i,a))=>{
      let unit=a.affiliation_list.map(u=>u.name).dedup().join("；")
      let zip=postal.at(i,default:"")
      let mail=a.at("email",default:"")
      [#a.name#if unit not in (none,""){[，#unit]}#if zip!=""{[（#zip）]}#if mail!=""{[，#mail]}]
    })
    par([作者：#rows.join("；")。])
  }
  if "abstract-en" in slots or get("title_en")!=""{
    v(16pt)
    if get("title_en")!=""{cen(fmt(get("title_en"),s:12pt,f:latin-serif,w:"bold"));v(6pt)}
    if authors.len()>0 and get("author_names_en")!=""{cen(fmt(get("author_names_en"),s:10pt,f:latin-serif));v(6pt)}
    set text(font:latin-serif,size:10pt,lang:"en")
    set par(first-line-indent:(amount:2em,all:true),leading:6.5pt,spacing:6.5pt)
    if "abstract-en" in slots{[*Abstract:* #slots.at("abstract-en")]}
    if meta.keywords_en_list.len()>0{par([*Key words:* #meta.keywords_en_list.join("; ")])}
  }
}
