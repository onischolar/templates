#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),("code-availability","anonymous-code-availability"),("ai-declaration","ai-declaration-blind")) {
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
  let mode=g("document_part",d:"main")
  if mode=="supplement"{
    heading(numbering:none)[Supplementary material]
    if has(meta.title){block(strong(meta.title))}
    s("supplementary-material")
    bib(size:12pt,lead:13pt)
    return
  }
  if has(meta.title){block(below:10pt,text(size:14pt,weight:"bold",meta.title))}

  if authors.len()>0 {
    block(width:100%,above:5pt,below:4pt,align(left,text(size:12pt,authors.map(a=>[#a.name#if marks(a)!=""{super(marks(a))}#if a in contacts{super("*")}]).join(", "))))
    for (i,u) in units.enumerate(){
      block(width:100%,below:3pt,align(left,text(size:12pt,[#super(str(i+1)) #u])))
    }
    for a in authors {
      let email=a.at("email",default:"")
      let addr=a.at("address",default:"")
      let present=a.at("present_address",default:"")
      let note=a.at("note",default:"")
      if a in contacts or email!="" or addr!="" or present!="" or note!="" {
        block(width:100%,below:3pt,align(left,text(size:12pt,[#if a in contacts{[Corresponding author: ]}#a.name#if addr!=""{[, #addr]}#if email!=""{[, #link("mailto:"+email,email)]}#if present!=""{[; Present address: #present]}#if note!=""{[; #note]}])))
      }
    }
  }

  if not meta.is_blind and has(s("author-contact")){s("author-contact")}
  if mode=="cover"{
    heading(numbering:none)[Covering letter]
    if not meta.is_blind{s("cover-letter");sec("competing-interests",[Conflict of Interest]);sec("ai-declaration",[Statement on AI Use])}
    return
  }
  if has(s("abstract")){heading(numbering:none,outlined:false)[Abstract];s("abstract")}
  if meta.keywords_list.len()>0{block(above:6pt,[*Keywords:* #meta.keywords_list.sorted(key: lower).join(", ")])}
  let capture-tables(content)={
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))}
      pdf.artifact([#metadata((n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<jrss-deferred-table>])
      block(above:6pt,below:6pt,align(center,[Table #n is placed at the end of the main text.]))
    }
    show table:tbl=>pdf.artifact([
      #metadata((n:none,body:tbl,title:none,translated:none,note:none,footnotes:none))<jrss-deferred-table>
      #block(above:6pt,below:6pt,align(center,[Table is placed at the end of the main text.]))
    ])
    content
  }
  let tables-end()=context{
    let rows=query(<jrss-deferred-table>).map(x=>x.value)
    if rows.len()>0 or has(s("tables")){
      heading(numbering:none,outlined:false)[Tables]
      for r in rows {
        if r.n!=none{block(sticky:true,below:5pt,[Table #r.n#if r.title!=none{[. #r.title]}])}
        r.body
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
      }
      if has(s("tables")){s("tables")}
    }
  }
  capture-tables(slots.body)
  tables-end()
  sec("data-availability",[Data Availability])
  sec("code-availability",[Code Availability])
  if (not meta.is_blind and has(s("acknowledgements"))) or has(s("ai-declaration")) {
    heading(numbering:none)[Acknowledgements]
    if not meta.is_blind{s("acknowledgements")}
    if has(s("ai-declaration")){block(s("ai-declaration"))}
  }
  if not meta.is_blind{sec("funding",[Funding]);sec("competing-interests",[Competing interests]);sec("author-contributions",[Author Contributions])}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1")
    s("appendix")
  }
  bib(size:12pt,lead:13pt)
  if mode=="complete"{sec("supplementary-material",[Supplementary material]);if not meta.is_blind{sec("cover-letter",[Covering letter])}}else{
    if has(s("supplementary-material")){block([Supplementary material is supplied separately.])}
    if not meta.is_blind and has(s("cover-letter")){block([Covering letter is supplied separately.])}
  }
}
