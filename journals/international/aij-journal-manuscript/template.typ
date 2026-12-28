#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots={
    let out=slots
    for (k,safe) in (("data-availability","data-availability-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x) = units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let enname(x) = x.at("name_en", default: "")
  let en-authors = a.filter(x => has(enname(x)))
  let enunit(x) = if has(x.at("name_en", default: "")) { x.name_en } else { x.name }
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) {
      heading(numbering:none,outlined:false,level:1,label)
      render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)
    }
  }
  let contact() = {
    if not meta.is_blind {
      let val = g("correspondence")
      if has(val) { block(width:100%,val) }
      if has(s("contact-details")) { s("contact-details");parbreak() }
      for x in a {
        if has(x.at("email", default:"")) {
          block(width:100%,x.email)
        }
      }
    }
  }

  let structural = g("series",d:"general") == "73b"
  set page(paper:"a4",margin:(top:20mm,bottom:30mm,x:15mm),columns:2,numbering:if structural{"1"}else{none},number-align:right)
  set columns(gutter:6mm)
  set text(font:zh-serif,size:8pt,lang:"ja",top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:(amount:8pt,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:8pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:4pt,sticky:true)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:9pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:9pt)
  show table.cell: set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)

  show figure.caption:set text(size:8pt)
  show table:set text(size:8pt)
  if has(meta.title) or a.len()>0 or has(s("abstract")) or has(s("abstract-en")) {
    place(top,scope:"parent",float:true,{
      set par(first-line-indent:0pt,leading:4pt,spacing:3pt,justify:false)
      if structural{
        block(width:100%,below:2pt,text(size:8pt,[Journal of Structural Engineering, Vol.73B, March 2027 #h(1fr)Architectural Institute of Japan]))
        block(width:100%,below:14pt,text(size:8pt,[構造工学論文集 Vol.73B（2027年3月）#h(1fr)日本建築学会]))
      }
      if has(meta.title) {block(width:100%,above:10pt,below:6pt,align(center,text(size:10.5pt,weight:"bold",meta.title)))}
      if has(g("title_en")) {block(width:100%,below:10pt,align(center,text(size:9pt,upper(g("title_en")))))}
      if a.len()>0 {
        block(width:100%,above:9pt,below:6pt,align(center,text(size:10.5pt,a.map(x=>[#x.name#if has(marks(x)){super([＊#marks(x)])}]).join([，]))))
      }
      if en-authors.len()>0 {
        block(width:100%,above:6pt,below:10pt,align(center,text(size:9pt,style:"italic",en-authors.map(enname).join(", "))))
      }
      if has(s("abstract-en")) or has(s("abstract")){
        block(width:100%,above:4pt,below:4pt,pad(x:5mm,text(size:8pt,{
          if has(s("abstract-en")) {{set text(font:latin-serif,lang:"en");s("abstract-en")}}
          if has(s("abstract")) {
            if has(s("abstract-en")) {parbreak()}
            s("abstract")
          }
        })))
      }
      if meta.keywords_list.len()>0{block(width:100%,above:3pt,below:8pt,pad(x:5mm,text(size:8pt,style:"italic",[#strong[Keywords:] #meta.keywords_list.join(", ")])))}
    })
    if not meta.is_blind and (orgs.len()>0 or has(g("correspondence")) or has(s("contact-details"))){
      place(bottom,scope:"parent",float:true,{
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
        for (i,u) in orgs.enumerate(){block(width:100%,text(size:7pt,[＊#(i+1) #u.name #if has(u.at("name_en",default:"")){text(" / "+u.name_en)}]))}
        if has(g("correspondence")){block(width:100%,text(size:7pt,g("correspondence")))}
        if has(s("contact-details")){text(size:7pt,s("contact-details"))}
      })
    }
  }
  s("body")
  sec("acknowledgements",[謝辞])
  sec("appendix",[付録])
  sec("notes",[注])
  bib([参考文献],7pt,4pt)
  sec("data-availability",[Data Availability Statement])
}
