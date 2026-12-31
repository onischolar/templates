#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,[],[ ],"")
  let part=meta.at("document_part",default:"main")
  let named=not meta.is_blind
  let authors=if named {meta.authors} else {()}
  let title=meta.title
  let corr=authors.filter(a=>a.at("corresponding",default:false))
  let c-mail=corr.filter(a=>a.at("email",default:"")!="")
  let affine(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(t=>t!="").dedup()
  let places=authors.map(affine).flatten().dedup()
  let cm=latin-serif
  let lead=3.8pt
  set document(title: if title == "" {"Untitled manuscript"} else {title},author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,footer-descent:22pt,
    footer:context align(center,text(font:cm,size:10pt,counter(page).display("1"))))
  set text(font:cm,size:10pt,lang:meta.lang_code,hyphenate:true,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:15pt,justify:true)
  set heading(numbering:none)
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
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt)
  set table(inset:(x:4pt,y:3pt),stroke:(_,y)=>(top:if y==0{0.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table: it=>block(breakable:true,stroke:(bottom:.5pt),it)
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:3pt)
  let alt-plain(c)=if c==none {""} else if c.has("text") {c.text} else if c.func() in ([ ].func(),linebreak,parbreak) {" "} else if c.has("children") {c.children.map(alt-plain).join("")} else if c.has("body") {alt-plain(c.body)} else {""}
  let alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(alt-values).flatten()+alt-values(c.at("body",default:none))}
  show: oni-figures
  show figure.where(kind:image): f=>{
    f
    let title=if f.caption==none {none} else {f.caption.body}
    let values=alt-values(f.body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
    if values.len()>0 {block(width:100%,above:4pt,align(left,[*Alt text:* #values.join("; ")]))}
  }
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  show raw: set text(font:mono-stack,size:9pt)
  show raw.where(block:true): oni-raw-block
  let toc-art(w,h0) = context {
    let img=block(width:w,breakable:false,s("toc-graphic"))
    let h1=measure(img,width:w).height
    let k=if h1<=h0 or h1==0pt {100%} else {h0/h1*100%}
    align(center+horizon,scale(x:k,y:k,reflow:true,img))
  }
  if part=="cover-letter" {
    set par(first-line-indent:0pt,justify:false)
    heading[Cover letter]
    if named {
      if title!="" {block(width:100%,below:12pt,align(center,text(size:14pt,title)))}
      if authors.len()>0 {authors.map(a=>a.name).join(", ");parbreak()}
      if places.len()>0 {places.join("; ");parbreak()}
      for a in authors {
        let mail=a.at("email",default:"")
        if mail!="" {block(width:100%,[#a.name: #link("mailto:"+mail,mail)])}
      }
      if meta.at("corresponding_postal_address",default:"")!="" {meta.corresponding_postal_address;parbreak()}
      if "cover-letter" in slots {slots.at("cover-letter")}
    }
  } else if part=="supporting" {
    set par(first-line-indent:0pt)
    heading[Supporting Information]
    if title!="" {block(width:100%,below:10pt,align(center,text(size:17.28pt,title)))}
    if named and authors.len()>0 {block(width:100%,below:12pt,align(center,authors.map(a=>a.name).join(", ")))}
    if named and places.len()>0 {block(width:100%,below:12pt,align(center,places.join("; ")))}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary-information")) {s("supplementary-information")}
    if has(s("appendix")) {s("appendix")}
    if slots.bibliography!=none and slots.bibliography!=[] {
      heading[References]
      render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:5pt)
    }else if has(slots.at("bib_manual",default:none)){heading[References];slots.at("bib_manual")}
  } else if part=="toc-graphic" {
    set page(width:3.33in,height:1.87in,margin:0pt,footer:none,header:none,numbering:none)
    show figure: f=>f.body
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    if has(s("toc-graphic")) {toc-art(3.33in,1.87in)}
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
      if meta.at("corresponding_postal_address",default:"")!="" {block(width:100%,align(center,text(size:10pt,meta.corresponding_postal_address)))}

    }
    if "abstract" in slots {
      v(16pt)
      pad(x:25pt,{
        set text(size:9pt)
        set par(first-line-indent:15pt,justify:true,leading:3.8pt,spacing:4pt)
        block(width:100%,sticky:true,align(center,strong([Abstract])))
        slots.abstract
      })
    }
  }
  if meta.keywords_list.len()>0 {heading[Keywords]; meta.keywords_list.join(", ")}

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
  let section(k,title)=if has(s(k)) {[#heading(title) #s(k)]}
  let methods=if has(s("methods")) or has(s("hazards")) or has(s("ethics-statement")) {
    heading[Methods]
    if has(s("methods")) {s("methods")}
    if has(s("hazards")) {heading(level:2)[Safety considerations];s("hazards")}
    if has(s("ethics-statement")) {heading(level:2)[Ethics];s("ethics-statement")}
  }
  print-narrative((section("introduction",[Introduction]),methods,section("results",[Results]),s("body"),section("discussion",[Discussion]),section("conclusion",[Conclusions])))
  let das=s(if named {"data-availability"} else {"data-availability-blind"})
  if has(das) {heading[Data availability];das}
  if named and has(s("author-contributions")) {heading[Author contributions];s("author-contributions")}
  let coi=s(if named {"competing-interests"} else {"competing-interests-blind"})
  if has(coi) {heading[Competing interests];coi}
  if "supporting-note" in slots {heading[Supporting Information];slots.at("supporting-note")}
  let ack=slots.at("acknowledgements",default:none)
  let ai=slots.at("ai-declaration",default:none)
  if (named and has(ack)) or has(ai){
    heading[Acknowledgments]
    if named and has(ack){ack}
    if has(ai){
      if named and has(ack){parbreak()}
      ai
    }
  }
  if named and "funding" in slots {heading[Funding];slots.at("funding")}
  if part=="main" and (has(s("appendix")) or has(s("supplementary-information"))) {
    block(width:100%,above:6pt,below:6pt,text(style:"italic",[Additional material is submitted separately as Supporting Information.]))
  }
  if slots.bibliography!=none and slots.bibliography!=[] {
    heading[References]
    render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:5pt)
  }else if has(slots.at("bib_manual",default:none)){heading[References];slots.at("bib_manual")}
  if named {
    let current=authors.filter(a=>has(a.at("present_address",default:"")))
    if current.len()>0 or has(s("author-note")) {
      heading[Author information]
      for a in current {block(width:100%,[#a.name: #a.present_address])}
      if has(s("author-note")) {s("author-note")}
    }
  }
  if part=="preview" and (has(s("appendix")) or has(s("supplementary-information"))) {
    pagebreak(weak:true)
    heading[Supporting Information]
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary-information")) {s("supplementary-information")}
    if has(s("appendix")) {s("appendix")}
  }
  if named and part=="preview" and has(s("cover-letter")) {
    pagebreak(weak:true);heading[Cover letter];s("cover-letter")
  } else if named and part=="main" and has(s("cover-letter")) {
    block(width:100%,above:6pt,below:6pt,text(style:"italic",[Cover letter is submitted separately.]))
  }
  if has(s("toc-graphic")) {
    pagebreak(weak:true)
    block(width:100%,below:8pt,[For Table of Contents Only])
    show figure: it=>it.body
    toc-art(3.33in,1.87in)
  }
  }
}
