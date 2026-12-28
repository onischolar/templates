#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:[])
  let g(k,d:"") = meta.at(k,default:d)
  let has(x) = x not in (none,"",[],[ ])
  let authors = if meta.is_blind {()} else {meta.authors}
  let affiliations(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let marks(a) = affiliations(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
  let contacts = authors.filter(a=>a.at("corresponding",default:false))
  set document(title:if has(meta.title){meta.title}else{"Untitled manuscript"},author:authors.map(a=>a.name))
  let sec(k,title) = {
    if has(s(k)) {
      heading(level:1, numbering:none, outlined:false,title)
      s(k)
    }
  }
  let bib(size:10pt,lead:3pt) = {
    if has(s("bibliography")) {
      heading(level:1,numbering:none,outlined:false)[References]
      render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:1.5em)
    }
  }

  let journal=g("journal",d:"jhep")
  let cap=journal=="jcap"
  let inst=journal=="jinst"
  let basefont=if inst{latin-serif}else{("New Computer Modern",)+latin-serif}
  let margin-x=(left:if cap{85pt}else{83.34pt}, right:if cap{72pt}else{83.34pt})
  let margins=margin-x+(top:84.2pt,bottom:108pt)
  set page(paper:"a4",margin:margins,numbering:none)

  set text(font:basefont,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:(amount:17pt,all:false),leading:2.7pt,spacing:2.7pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:11pt)
  show heading:set block(above:12pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:3pt,y:4pt))
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)

  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3):set text(size:11pt)
  show heading:set block(above:15pt,below:7pt,sticky:true)
  show heading.where(level:3):set block(above:9pt,below:5pt)
  show figure.where(kind:table):set figure.caption(position:if inst{top}else{bottom})
  show figure.caption:set text(size:10pt)
  show figure.caption:set align(left)
  set figure(gap:5pt)
  show figure:set block(above:8pt,below:8pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[eq.])
  show heading.where(level:1):it=>{
    counter(math.equation).update(0)
    it
  }
  let cover=has(meta.title) or authors.len()>0 or has(s("abstract"))
  if cover {
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    block(below:0pt,text(size:10pt,smallcaps[Prepared for submission to #upper(journal)]))
    v(133pt)
    if has(meta.title){block(below:26pt,text(font:latin-sans,size:if cap{24.8pt}else{17.2pt},weight:"bold",meta.title))}
    if not cap and has(meta.title){line(length:100%,stroke:1.5pt);v(22pt)}
    if authors.len()>0 {
      let author-marks(a)=affiliations(a).map(u=>numbering("a",units.position(x=>x==u)+1)).join(",")
      block(below:8pt,text(size:if cap{14.4pt}else{11pt},weight:"bold",authors.map(a=>[#a.name#if author-marks(a)!=""{super(author-marks(a))}]).join(", ",last:" and ")))
      for (i,u) in units.enumerate(){block(inset:(left:8pt),below:4pt,text(size:10pt,style:if cap{"normal"}else{"italic"},[#super(numbering("a",i+1)) #u]))}
      let emails=authors.map(a=>a.at("email",default:"")).filter(e=>e!="")
      if emails.len()>0{block(inset:(left:8pt),above:8pt,below:12pt,[#emph[E-mail:] #emails.join(", ")])}
    }
    if has(s("abstract")){block(above:10pt,below:12pt,[#smallcaps[Abstract:] #s("abstract")])}
    if meta.keywords_list.len()>0{block(above:8pt,below:8pt,[#smallcaps[Keywords:] #meta.keywords_list.join(", ")])}
    if not meta.is_blind and not inst and has(g("arxiv_id")){block(above:8pt,[#smallcaps[ArXiv ePrint:] #g("arxiv_id")])}
    if not meta.is_blind and has(g("collaboration")){block(above:7pt,[#g("collaboration")])}
    if has(s("dedication")) and not meta.is_blind {block(above:5pt,s("dedication"))}
  }
  pagebreak(weak:true)
  set page(paper:"a4",margin:margins,numbering:"– 1 –",number-align:bottom+center,footer-descent:45pt)
  counter(page).update(1)
  if g("show_contents",d:true) {
    show outline.entry:set text(size:11pt)
    show outline.entry:set outline.entry(fill: [])
    outline(title:[Contents],depth:3,indent:15pt)
    v(10pt)
    if not cap {line(length:100%,stroke:1pt);v(12pt)}
  }
  slots.body
  if not meta.is_blind {
    sec("acknowledgements",[Acknowledgments])
    sec("funding",[Funding])
    sec("author-contributions",[Author Contributions])
    sec("competing-interests",[Competing Interests])
  }
  sec("data-availability",[Data availability])
  if has(s("appendix")){
    counter(heading).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1")
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)],supplement:[eq.])
    s("appendix")
  }
  bib(size:10pt,lead:4pt)
  sec("supplementary-material",[Supplementary Material])
}
