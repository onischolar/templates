#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  let part=meta.at("document_part",default:"main")
  let named=not meta.is_blind
  let authors=if named {meta.authors} else {()}
  let title=meta.title
  let corr=authors.filter(a=>a.at("corresponding",default:false))
  let c-mail=corr.filter(a=>a.at("email",default:"")!="")
  let affine(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(t=>t!="").dedup()
  let places=authors.map(affine).flatten().dedup()
  let cm=latin-serif
  let lead=if meta.at("double_spacing",default:false) {12pt} else {4pt}
  set document(title:title,author:authors.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:1in,footer-descent:22pt,
    footer:context align(center,text(font:cm,size:10pt,counter(page).display("1"))))
  set text(font:cm,size:10pt,lang:meta.lang_code,hyphenate:true,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:15pt,justify:true)
  set heading(numbering:if meta.at("number_sections",default:false) {"1.1"} else {none})
  show heading: set text(weight:"bold",size:14.4pt)
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:18pt,below:10pt,sticky:true)
  show heading.where(level:2): set text(size:12pt)
  show heading.where(level:2): set block(above:14pt,below:7pt)
  show heading.where(level:3): set text(size:10pt)
  show heading.where(level:3): set block(above:10pt,below:5pt)
  show heading.where(level:4): set text(size:10pt,style:"italic")
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size:10pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)")
  set figure.caption(separator:[: ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt)
  set table(inset:(x:4pt,y:3pt),stroke:(_,y)=>(top:if y==0{0.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:3pt)
  show: oni-figures
  show footnote.entry:set text(size:8pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:10.4pt,spacing:10.4pt)
  show raw: set text(font:mono-stack,size:9pt)
  show raw.where(block:true): oni-raw-block
  if part=="cover-letter" {
    set par(first-line-indent:0pt,justify:false)
    heading[Cover letter]
    if title!="" {block(width:100%,below:12pt,align(center,text(size:14pt,title)))}
    if named {
      if authors.len()>0 {authors.map(a=>a.name).join(", ");parbreak()}
      if places.len()>0 {places.join("; ");parbreak()}
      if c-mail.len()>0 {c-mail.map(a=>link("mailto:"+a.email,a.email)).join("; ");parbreak()}
      if meta.at("corresponding_postal_address",default:"")!="" {meta.corresponding_postal_address;parbreak()}
      if meta.at("corresponding_phone",default:"")!="" {meta.corresponding_phone;parbreak()}
      if "cover-letter" in slots {slots.at("cover-letter");parbreak()}
      if "word-count-statement" in slots {heading[Word count statement];slots.at("word-count-statement")}
    }
  } else if part=="supporting" {
    set par(first-line-indent:0pt)
    heading[Supporting Information]
    if title!="" {block(width:100%,below:10pt,align(center,text(size:17.28pt,title)))}
    if named and authors.len()>0 {block(width:100%,below:12pt,align(center,authors.map(a=>a.name).join(", ")))}
    if "supplementary-information" in slots {slots.at("supplementary-information")}
    if "supporting-information" in slots {
      if "supplementary-information" in slots {parbreak()}
      slots.at("supporting-information")
    }
    if slots.bibliography!=none and slots.bibliography!=[] {
      heading[References]
      render-bib(slots.bibliography,size:10pt,leading:13pt,entry-spacing:13pt)
    }else if slots.at("bib_manual",default:none)!=none{heading[References];{set par(leading:13pt,spacing:13pt,first-line-indent:0pt);slots.at("bib_manual")}}
  } else if part=="toc-graphic" {
    set page(width:3.25in,height:1.75in,margin:0pt,footer:none,header:none,numbering:none)
    show figure: f=>f.body
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    if "toc-graphic" in slots {
      let w=3.25in
      let h0=1.75in
      context {
        let img=block(width:w,breakable:false,slots.at("toc-graphic"))
        let h1=measure(img,width:w).height
        let k=if h1<=h0 {100%} else {h0/h1*100%}
        align(center+horizon,scale(x:k,y:k,reflow:true,img))
      }
    }
  } else {
  {
    set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:3pt)
    v(38pt)
    block(width:100%,sticky:authors.len()>0,align(center,{
      set par(leading:8.2pt)
      text(size:17.28pt,title)
    }))
    if named and authors.len()>0 {
      v(12pt)
      block(width:100%,align(center,text(size:12pt,authors.map(a=>{
        let ids=affine(a).map(v=>str(places.position(b=>b==v)+1)).join(",")
        [#a.name#if a in corr {super("*")}#if ids!="" {super(ids)}]
      }).join(", ",last:", and "))))
      if places.len()>0 {
        v(8pt)
        for (i,p) in places.enumerate() {
          block(width:100%,align(center,text(size:12pt)[#super(str(i+1))#p]))
        }
      }
      if c-mail.len()>0 {
        v(18pt)
        block(width:100%,align(center,text(size:12pt)[\*Email: #c-mail.map(a=>link("mailto:"+a.email,a.email)).join("; ")]))
      }
      if "author-note" in slots {block(width:100%,align(center,text(size:10pt,slots.at("author-note"))))}
    }
    if "abstract" in slots or "conspectus-graphic" in slots {
      v(16pt)
      pad(x:25pt,{
        set text(size:9pt)
        set par(first-line-indent:15pt,justify:true,leading:3.8pt,spacing:4pt)
        block(width:100%,sticky:true,align(center,strong([Conspectus])))
        if "abstract" in slots {slots.abstract}
        if "conspectus-graphic" in slots {
          parbreak()
          set figure(numbering:none)
          slots.at("conspectus-graphic")
        }
      })
    }
  }
  if "key-references" in slots {heading[Key References];slots.at("key-references")}
  if meta.keywords_list.len()>0 {heading[Keywords]; meta.keywords_list.join(", ")}
  if named and meta.at("corresponding_postal_address",default:"")!="" {block(text(size:10pt)[Correspondence: #meta.corresponding_postal_address])}
  if named and meta.at("corresponding_phone",default:"")!="" {block(text(size:10pt)[Telephone: #meta.corresponding_phone])}
  if "abbreviations" in slots {heading[Abbreviations];slots.at("abbreviations")}
  let s(k) = slots.at(k, default:none)
  let has(v) = v not in (none, [], [ ], "")
  let groups(c, artwork: false) = if not has(c) { () } else {
    c.at("children", default: (c,)).fold(([],), (acc, el) => {
      if el.func() == parbreak { acc + ([],) }
      else if artwork and (el.func() in (figure, table) or (el.has("child") and el.child.func() == (context none).func())) { acc + (el, []) }
      else { acc.slice(0, -1) + (acc.last() + el,) }
    }).filter(has)
  }
  let references(c) = if c.func() == ref { (c.target,) }
    else if c.has("children") { c.children.map(references).flatten() }
    else if c.has("body") { references(c.body) }
    else if c.has("child") { references(c.child) }
    else { () }
  let print-narrative(parts) = context {
    let art = ("schemes", "charts", "graphs").map(k => groups(s(k), artwork: true).enumerate().map(((i, c)) => (key:k, index:i, body:c))).flatten()
    let paragraphs = parts.map(groups).flatten()
    let found = query(<acs-artwork-position>).map(m => m.value)
    let main-found = query(<acs-main-position>).map(m => m.value)
    let target-first = art.map(chunk => {
      let token = (chunk.key, chunk.index)
      paragraphs.position(paragraph => found.any(m => {
        (m.key, m.index) == token and m.target != none and m.target in references(paragraph) and found.filter(x => x.target == m.target).len() == 1 and m.target not in main-found
      }))
    })
    let put(i, placed) = {
      let chunk = art.at(i)
      let special = chunk.key in ("schemes", "charts")
      let label = if chunk.key == "schemes" { [Scheme] } else if chunk.key == "charts" { [Chart] } else { [Figure] }
      let number = placed.filter(j => art.at(j).key == chunk.key and found.any(m => (m.key, m.index) == (chunk.key, art.at(j).index) and m.image)).len() + 1
      show figure.where(kind:image): set figure(supplement:label, numbering: _ => str(number)) if special
      show figure.where(kind:image): set figure.caption(position:top) if special
      show figure: f => context {
        pdf.artifact([#metadata((key:chunk.key,index:chunk.index,target:f.at("label",default:none),image:f.kind==image))<acs-artwork-position>])
        f
      }
      chunk.body
      if special and found.any(m => (m.key,m.index)==(chunk.key,chunk.index) and m.image) {
        counter(figure.where(kind:image)).update(n=>calc.max(n - 1, 0))
      }
      parbreak()
    }
    let placed = ()
    for (i, paragraph) in paragraphs.enumerate() {
      {
        show figure: f => context {
          if f.has("label") { pdf.artifact([#metadata(f.label)<acs-main-position>]) }
          f
        }
        paragraph
      }
      parbreak()
      for j in range(art.len()).filter(j=>target-first.at(j)==i) {
        put(j, placed)
        placed.push(j)
      }
    }
    for j in range(art.len()).filter(j=>target-first.at(j)==none) {
      put(j, placed)
      placed.push(j)
    }
  }
  print-narrative((s("body"),s("tables"),s("figures")))
  if named and has(s("author-biographies")) {heading[Biographical Information];s("author-biographies")}
  if has(s("data-availability")) {heading[Data Availability];s("data-availability")}
  if "supporting-note" in slots {heading[Supporting Information];slots.at("supporting-note")}
  let ack=slots.at("acknowledgements",default:none)
  let ai=slots.at(if named{"ai-declaration"}else{"ai-declaration-blind"},default:none)
  if (named and has(ack)) or has(ai){
    heading[Acknowledgments]
    if named and has(ack){ack}
    if has(ai){
      if named and has(ack){parbreak()}
      ai
    }
  }
  if named and "funding" in slots {heading[Funding];slots.at("funding")}
  if part == "main" and (
    slots.at("supplementary-information", default: none) not in (none, [], [ ]) or
    slots.at("supporting-information", default: none) not in (none, [], [ ])
  ) {
    block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supporting Information is supplied separately.]))
  }
  if part=="preview" and "supplementary-information" in slots {heading[Supporting information];slots.at("supplementary-information")}
  if slots.bibliography!=none and slots.bibliography!=[] {
    heading[References]
    render-bib(slots.bibliography,size:10pt,leading:13pt,entry-spacing:13pt)
  }else if has(s("bib_manual")){heading[References];{set par(leading:13pt,spacing:13pt,first-line-indent:0pt);s("bib_manual")}}
  if "appendix" in slots {heading[Appendix];slots.appendix}
  if part=="preview" and "supporting-information" in slots {pagebreak(weak:true);heading[Supporting Information];slots.at("supporting-information")}
  if named and part=="preview" and (has(s("cover-letter")) or has(s("word-count-statement"))) {
    pagebreak(weak:true)
    heading[Cover letter]
    if has(s("cover-letter")) {s("cover-letter");parbreak()}
    if has(s("word-count-statement")) {heading[Word count statement];s("word-count-statement")}
  } else if named and part=="main" and (has(s("cover-letter")) or has(s("word-count-statement"))) {
    block(width:100%,above:6pt,below:6pt,text(style:"italic",[The cover letter and word count statement are supplied separately.]))
  }
  if part=="main" and has(s("toc-graphic")){block(width:100%,text(style:"italic",[TOC artwork is supplied separately.]))}
  if part=="preview" and "toc-graphic" in slots {
    pagebreak(weak:true)
    set text(font:latin-sans,size:10pt)
    block(width:100%,below:8pt,[For Table of Contents Only])
    show figure: it=>it.body
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    let w=3.25in
    let h0=1.75in
    context {
      let m=block(width:w,breakable:false,slots.at("toc-graphic"))
      let h1=measure(m,width:w).height
      let k=if h1 <= h0 {100%} else {h0/h1*100%}
      let g=block(width:w,height:h0,align(center+horizon,scale(x:k,y:k,reflow:true,m)))
      g
    }
  }
  }
}
