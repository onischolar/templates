#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let part=meta.at("document_part",default:"preview")
  let named=not meta.is_blind
  let authors=if named {meta.authors} else {()}
  let title=meta.title
  let corr=authors.filter(a=>a.at("corresponding",default:false))
  let c-mail=corr.filter(a=>a.at("email",default:"")!="")
  let affine(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(t=>t!="").dedup()
  let places=authors.map(affine).flatten().dedup()
  let cm=latin-serif.at(4)
  let lead=if meta.at("double_spacing",default:false) {12pt} else {4pt}
  set document(title: if title == "" {"Untitled manuscript"} else {title},author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,footer-descent:22pt,
    footer:context align(center,text(font:cm,size:10pt,counter(page).display("1"))))
  set text(font:cm,size:10pt,lang:meta.lang_code,hyphenate:true,top-edge:.8em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:15pt,justify:true)
  show regex("\\S{35,}"): t=>t.text.clusters().chunks(7).map(x=>x.join("")).join(sym.zws)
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
  show ref: it=>context {
    let e=it.element
    if e!=none and e.func()==math.equation {link(e.location(),numbering(e.numbering,..counter(math.equation).at(e.location())))}
    else {it}
  }
  set figure.caption(separator:[: ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:table):f=>{
   let t=if f.body.func()==table{f.body}else if f.body.func()==[].func(){f.body.children.find(x=>x.func()==table)}else{none}
   if f.placement!=none or (t!=none and t.children.len()<=1+t.columns.len()*3){f}else{
     block(width:100%,breakable:true,{
       if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
       show block:set block(breakable:true)
       f.body
     })
   }
 }
  show figure.caption: set text(size:10pt)
  show figure.caption: set par(first-line-indent:0pt,justify:false,leading:4pt)
  show figure.caption: it=>context {
    let prefix=if it.numbering==none {[]} else {[#it.supplement #it.counter.display(it.numbering): ]}
    let row=[#prefix#it.body]
    let one=measure(box(row)).width < 468pt
    align(if one {center} else {left},block(width:100%,sticky:it.kind==table,row))
  }
  set table(inset:(x:4pt,y:3pt),stroke:(_,y)=>(top:if y==0 {0.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table: set text(size:9pt)
  show table: set par(first-line-indent:0pt,leading:4pt,spacing:3pt)
  show table: it=>context {
    let origin=here(); let c=counter("acs-table-notes")
    align(center,block(breakable:true,stroke:(bottom:.5pt),{
      show footnote: f=>context {c.step(); context {
        let n=numbering("a",c.get().first() - c.at(origin).first())
        [#super(emph(n))#metadata((table:origin,loc:f.location(),symbol:n,body:f.body)) <acs-table-note>]
      }}
      it
    }))
    for r in query(<acs-table-note>).filter(a=>a.value.table==origin) {align(center,text(size:9pt)[#super(emph(r.value.symbol))#h(.3em)#r.value.body])}
  }
  let bnum(loc)=context str(counter(footnote).at(loc).first() - query(selector(<acs-table-note>).before(loc)).len())
  show footnote: f=>context {
    let loc=f.location(); let target=query(<acs-body-note>).find(a=>a.value==loc)
    if target==none {super(bnum(loc))} else {link(target.location(),super(bnum(loc)))}
  }
  show footnote.entry: f=>context {
    let loc=f.note.location()
    if not query(<acs-table-note>).any(r=>r.value.loc==loc) {
      set text(size:8pt); set par(first-line-indent:0pt,leading:3pt)
      [#metadata(loc) <acs-body-note>#link(loc,super(bnum(loc)))#h(.45em)#f.note.body]
    }
  }
  show raw: set text(font:mono-stack,size:9pt)
  show raw.where(block:true): oni-raw-block
  if part=="supporting" {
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
      render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:5pt)
    }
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
  print-narrative((s("body"),))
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
  for (key, label, filled) in (("funding", [Funding], "funding" in slots), ("author-contributions", [Author Contributions], has(s("author-contributions")))) {
    if named and filled {heading(label); s(key)}
  }
  if part == "main" and (
    slots.at("supplementary-information", default: none) not in (none, [], [ ]) or
    slots.at("supporting-information", default: none) not in (none, [], [ ])
  ) {
    block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supporting Information: Not included in this submission — export Document output → Supporting information.]))
  }
  if part=="preview" and "supplementary-information" in slots {heading[Supporting information];slots.at("supplementary-information")}
  if slots.bibliography!=none and slots.bibliography!=[] {
    heading[References]
    render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:5pt)
  }
  if "appendix" in slots {heading[Appendix];slots.appendix}
  if part=="preview" and "supporting-information" in slots {pagebreak(weak:true);heading[Supporting Information];slots.at("supporting-information")}
  if "toc-graphic" in slots {
    pagebreak(weak:true)
    set text(font:latin-sans,size:10pt)
    block(width:100%,below:8pt,[For Table of Contents Only])
    show figure: it=>it.body
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    let w=calc.clamp(meta.at("toc_width_in",default:3.25),0.3,6.4)*1in
    let h0=calc.clamp(meta.at("toc_height_in",default:1.75),0.3,8)*1in
    context {
      let m=block(width:w,breakable:false,slots.at("toc-graphic"))
      let h1=measure(m,width:w).height
      let k=if h1 <= h0 {100%} else {h0/h1*100%}
      let g=block(width:w,height:h0,align(center+horizon,scale(x:k,y:k,reflow:true,m)))
      if meta.at("toc_guides",default:false) {grid(columns:(.05in,w,.05in),rect(width:.05in,height:h0,fill:black),g,rect(width:.05in,height:h0,fill:black))}
      else {g}
    }
  }
  }
}
