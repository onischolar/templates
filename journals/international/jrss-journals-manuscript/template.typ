#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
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

  set page(paper:"a4",margin:(x:25mm,top:25mm,bottom:25mm),numbering:"1",number-align:bottom+center,header:if has(g("short_title")){align(left,text(size:10pt,g("short_title")))})

  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:0pt,leading:15pt,spacing:15pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:12pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:3pt,y:4pt))
  show table:set text(size:12pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)

  // 28 lines across the 247 mm text area, pitch approximately 25pt.
  set par(leading:13pt,spacing:13pt,first-line-indent:0pt)
  show heading:set block(above:20pt,below:13pt)
  show heading:set text(size:12pt,weight:"bold")
  show figure.caption:set par(leading:10pt,spacing:10pt,justify:false)
  show table:set text(size:12pt)
  show table:set par(leading:7pt,spacing:7pt)
  set enum(numbering:"(a)")
  // Visual alt text is an explicit author-submission requirement, not invented.
  let meaningful-alt(values,title)=values.filter(a=>a not in (none,"") and a.replace(regex("[[:space:]]+")," ")!=number-text(title).replace(regex("[[:space:]]+")," ")).dedup()
  let alt-of(c) = {
    if c.func()==image {
      let a=c.at("alt",default:none)
      if a!=none and a!="" {(a,)} else {()}
    } else {
      let seq=if c.has("children"){c.children}else if c.has("body"){(c.body,)}else if c.has("child"){(c.child,)}else{()}
      seq.map(alt-of).flatten()
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==image {
      p.body
      p.captions
      let alts=meaningful-alt(alt-of(p.body),p.title)
      block(above:4pt,align(left,text(size:12pt,[*Alt text:* #if alts.len()>0{alts.join("; ")}else{[Please add a description of this figure for readers who cannot see it.]}])))
      if p.note!=none{block(above:4pt,align(left,p.note))}
      p.footnotes
    } else {
      oni-figure-layout(p)
    }
  })
  if has(meta.title){block(below:10pt,text(size:14pt,weight:"bold",meta.title))}

  if authors.len()>0 {
    block(width:100%,above:5pt,below:4pt,align(left,text(size:12pt,authors.map(a=>[#a.name#if marks(a)!=""{super(marks(a))}#if a in contacts{super("*")}]).join(", "))))
    for (i,u) in units.enumerate(){
      block(width:100%,below:3pt,align(left,text(size:12pt,[#super(str(i+1)) #u])))
    }
    for a in contacts {
      let email=a.at("email",default:"")
      if email!=""{block(width:100%,below:3pt,align(left,text(size:12pt,[#text("*") Corresponding author: #a.name, #link("mailto:"+email,email)])))}
    }
  }

  if has(s("abstract")){heading(numbering:none,outlined:false)[Abstract];s("abstract")}
  if meta.keywords_list.len()>0{block(above:6pt,[*Keywords:* #meta.keywords_list.sorted(key: lower).join(", ")])}
  slots.body
  if has(s("tables")){sec("tables",[Tables])}
  sec("data-availability",[Data Availability])
  sec("code-availability",[Code Availability])
  if not meta.is_blind{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding]);sec("competing-interests",[Competing interests]);sec("author-contributions",[Author Contributions])}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1")
    s("appendix")
  }
  bib(size:12pt,lead:13pt)
  sec("supplementary-material",[Supplementary material])
}
