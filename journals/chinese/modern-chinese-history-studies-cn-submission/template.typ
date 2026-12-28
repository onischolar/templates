#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let body-size=10.3pt
  let pitch=15.7pt
  let lead=pitch - body-size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:200mm,height:290mm,margin:(x:22.4mm,top:35mm,bottom:31mm),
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
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,above:pitch,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(if h.level==1{center}else{left},pad(left:if h.level==1{0pt}else{2em},
        text(font:if h.level==1{zh-sans}else{zh-serif},weight:"regular",size:if h.level==1{12pt}else{11pt},[#n#h.body])))
    })
  }
  let cite-targets=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in cite-targets) {l.body}else{l}
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:40%,stroke:.4pt),gap:3pt,clearance:9pt)
  show footnote.entry:set text(font:zh-serif,size:8pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let full(c,font:zh-serif,size:body-size,weight:"regular",where:left,gap:lead)=block(width:100%,above:gap,below:gap,align(where,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:where==left)
    c
  }))
  let field(label,value)=if value not in (none,[], ""){
    full([#strong(label)#value])
  }
  if authors.len()>0 or (not meta.is_blind and (g("author_bio")!="" or g("contact")!="")){
    full([作者信息],font:zh-sans,size:16pt,where:center,gap:12pt)
    full(meta.title,size:16pt,where:center,gap:10pt)
    for a in authors{
      full([#a.name#if a.affiliation_list.len()>0{[　#a.affiliation_list.map(u=>u.name).dedup().join("；")]}
        #if a.at("email",default:"") not in (none,""){[　#a.email]}])
    }
    field([作者简介：],g("author_bio"))
    field([联系方式：],g("contact"))
    pagebreak()
  }
  let fund=not meta.is_blind and (g("funding")!="" or has("acknowledgements"))
  let fund-note={
    if g("funding")!=""{g("funding")}
    if has("acknowledgements"){if g("funding")!=""{linebreak()};s("acknowledgements")}
  }
  full([#meta.title#if fund and g("subtitle")==""{footnote(numbering:_=>"*",fund-note)}],
    font:zh-sans,size:22.5pt,where:center,gap:12pt)
  if g("subtitle")!=""{
    full([——#g("subtitle")#if fund{footnote(numbering:_=>"*",fund-note)}],size:14pt,where:center)
  }
  if fund{counter(footnote).update(0)}
  if has("abstract") or meta.keywords_list.len()>0{
    pad(left:12mm,{
      if has("abstract"){full([#text(font:zh-sans)[内容提要　]#s("abstract")],size:body-size)}
      if meta.keywords_list.len()>0{full([#text(font:zh-sans)[关键词　]#meta.keywords_list.join("　")],size:body-size)}
    })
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
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has("appendix"){ render-appendix(s("appendix")) }
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.bibliography
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    block(width:100%,above:5pt,below:5pt,text(style:"italic",
      if meta.at("lang",default:"zh-CN") in ("zh-TW","zh-HK","zh-Hant") { [本刊採用隨文註釋，不列文末參考文獻表。手錄書目仍保留在原稿，請將相關條目移入相應註釋。] }
      else if meta.at("lang_code",default:"zh")=="zh" { [本刊采用随文注释，不列文末参考文献表。手录书目仍保留在原稿，请将相关条目移入相应注释。] }
      else { [This journal uses notes rather than an end-of-text reference list. Your manually entered references remain in the manuscript; move the relevant entries into the corresponding notes before submission.] }
    ))
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    set text(font:latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt)
    if g("title_en")!=""{full(g("title_en"),font:latin-serif,size:12pt,weight:"bold",where:center,gap:12pt)}
    if has("abstract-en"){field([Abstract: ],s("abstract-en"))}
    if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join("; "))}
  }
}
