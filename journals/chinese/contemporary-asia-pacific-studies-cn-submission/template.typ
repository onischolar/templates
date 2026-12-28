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
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%BD%93%E4%BB%A3%E4%BA%9A%E5%A4%AA/%E5%BD%93%E4%BB%A3%E4%BA%9A%E5%A4%AA.csl")
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=10pt
  let pitch=16.3pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:175mm,height:250mm,margin:(x:26mm,top:32mm,bottom:34mm),
    numbering:"1",footer:context align(center,text(font:latin-serif,size:9.7pt,
      [— #counter(page).get().first() —])))
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let section(..n)={
    let p=n.pos()
    let v=p.last()
    if p.len()==1{[#numbering("一",v)、]}
    else if p.len()==2{[（#numbering("一",v)）]}
    else if p.len()==3{[#v. ]}
    else{[（#v）]}
  }
  set heading(numbering:section)
  show heading:hd=>context{
    let n=if hd.numbering==none{[]}else{if hd.supplement==[附录]{[#numbering(hd.numbering, ..counter(heading).at(hd.location())) ]}else{section(..counter(heading).at(hd.location()))}}
    let fs=if hd.level==1{13pt}else if hd.level==2{11pt}else{size}
    block(width:100%,sticky:true,above:if hd.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      align(if hd.level==1{center}else{left},
        pad(left:if hd.level==1{0pt}else{2em},
          text(font:if hd.level < 3{zh-sans}else{zh-serif},
            weight:if hd.level < 3{"bold"}else{"regular"},size:fs,
            top-edge:fs,bottom-edge:0pt,[#n#hd.body])))
    })
  }
  let cite-targets=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in cite-targets) {l.body}else{l}
  let circ(n)=if n <= 20{numbering("①",n)}else{str(n)}
  let notes=(
    if not meta.is_blind and g("funding")!=""{g("funding")},
    if not meta.is_blind and has("acknowledgements"){s("acknowledgements")},
  ).filter(x=>x!=none)
  let has-note=notes.len()>0
  set footnote.entry(separator:line(length:38%,stroke:.4pt),gap:2pt,clearance:9pt)
  show footnote.entry:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let full(c,font:zh-serif,fs:size,weight:"regular",where:left,gap:lead,sticky:false)=block(
    width:100%,above:gap,below:gap,sticky:sticky,align(where,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(6pt,pitch - fs),spacing:lead,justify:where==left)
      c
    }))
  full([#meta.title#if has-note{footnote(numbering:_=>"*",notes.join(linebreak()))}],
    font:zh-sans,fs:22.5pt,weight:"bold",where:center,gap:14pt,sticky:true)
  if g("subtitle")!=""{full([——#g("subtitle")],font:zh-sans,fs:18pt,
      where:center,gap:10pt,sticky:true)}
  if authors.len()>0{full(authors.map(a=>a.name).join("　"),font:zh-kai,fs:11pt,
      where:center,gap:14pt,sticky:true)}
  if has("abstract") or meta.keywords_list.len()>0 or authors.len()>0{
    block(width:100%,above:14pt,below:16pt,pad(x:8mm,{
      set text(font:zh-fangsong,size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
      set par(first-line-indent:(amount:2em,all:true),leading:6.4pt,spacing:6.4pt,justify:true)
      if has("abstract"){[#text(font:zh-sans,weight:"bold")[内容提要：]#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-sans,weight:"bold")[关键词：]#meta.keywords_list.join("　")];parbreak()}
      if authors.len()>0{
        [#text(font:zh-sans,weight:"bold")[作者简介：]#if g("author_bio")!=""{g("author_bio")} else{authors.map(a=>[#a.name#if a.affiliation_list.len()>0{
            [，#a.affiliation_list.map(u=>u.name).dedup().join("；")]
          }]).join("；")}]
        parbreak()
        if g("contact")!=""{[#text(font:zh-sans,weight:"bold")[联系方式：]#g("contact")]}
      }
    }))
  }
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:lead,below:lead)
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:.35pt,align:(x,y)=>if y==0{center}else{left+top},inset:3pt)
  show table.cell:set text(font:zh-serif,size:8.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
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
    set text(font:latin-serif,size:10pt,lang:"en")
    if g("title_en")!=""{full(g("title_en"),font:latin-serif,fs:12pt,
      weight:"bold",gap:pitch,sticky:true)}
    let a=authors.filter(a=>a.at("name_en",default:"") not in (none,"")).map(a=>a.name_en)
    if a.len()>0{full(a.join(", "),font:latin-serif,where:right,sticky:true)}
    if has("abstract-en"){full([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{full([#strong[Key Words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
    let bios=authors.filter(a=>a.at("name_en",default:"") not in (none,"")).map(a=>{
      let u=a.affiliation_list.map(x=>x.at("name_en",default:"")).filter(x=>x not in (none,""))
      [#a.name_en#if u.len()>0{[, #u.join("; ")]}]
    })
    if bios.len()>0{full([#strong[About the Authors:] #bios.join("; ")],font:latin-serif)}
  }
}
