#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let blind=meta.is_blind
  let accept=not blind and meta.at("icml_accepted",default:false)
  let authors=if blind {()} else {meta.authors}
  let short=if blind {meta.title} else {meta.at("running_head",default:meta.title)}
  let width=486pt
  let x=55.44pt
  let bodytop=72pt
  let paper-title=meta.title
  let serif=latin-serif
  let addresses(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(v=>v!="").dedup()
  let aff=authors.map(addresses).flatten().dedup()
  let eq(a)=a.at("equal_contribution",default:false)
  let emails=authors.filter(a=>a.at("corresponding",default:false) and a.at("email",default:"")!="")
  let paper-date=meta.at("preprint_date",default:"")
  let volume=meta.at("pmlr_volume",default:"")
  let note-number(_)=[] 
  let citation-color=rgb("#001473")
  let row(n)="0"*calc.max(0,3 - str(n).len())+str(n)
  let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
  set document(title:paper-title,author:authors.map(a=>a.name),keywords:keys)
  let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties. The ICML manuscript style has no printed keyword list.] }) }
  set columns(gutter:18pt)
  set page(paper:"us-letter",columns:2,margin:(left:x,right:612pt - x - width,top:bodytop,bottom:72pt),
    header-ascent:18pt,
    header:context {
      if counter(page).get().first()>1 {
        set text(font:serif,size:9pt,weight:"bold",top-edge:.8em,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:1pt,spacing:0pt)
        let value=if short==none or short=="" {paper-title} else {short}
        align(center,if measure(box(value)).width<=width {value} else {[Title Suppressed Due to Excessive Size]})
        v(3.5pt);line(length:100%,stroke:1pt)
      }
    },
    footer-descent:21pt,footer:context align(center,text(size:10pt,counter(page).display("1"))),
    foreground:if blind {context {
      let i=counter(page).get().first() - 1
      set text(font:serif,size:10pt,fill:rgb("#b3b3b3"),top-edge:.8em,bottom-edge:0pt)
      for j in range(55) {
        place(top+left,dx:20.55pt,dy:68.7pt+j*12pt,box(width:20pt,align(right,row(i*55+j))))
      }
    }} else {none})
  set text(font:serif,size:10pt,lang:meta.lang_code,top-edge:.8em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:0pt,justify:true,leading:3pt,spacing:6pt)
  show regex("\\S{37,}"): t=>t.text.clusters().chunks(7).map(c=>c.join("")).join(sym.zws)
  show link: set text(fill:citation-color)
  set heading(numbering:"1.1.")
  show heading: set text(size:11pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:18pt,below:10.8pt,sticky:true)
  show heading.where(level:2): set text(size:10pt)
  show heading.where(level:2): set block(above:14.4pt,below:.13in)
  show heading.where(level:3): set text(size:10pt,weight:"bold")
  show heading.where(level:3): smallcaps
  show heading.where(level:3): set block(above:13pt,below:7.2pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size:10pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set heading(numbering:none)
  set math.equation(numbering:"(1)")
  show ref: it=>context {
    let e=it.element
    if e!=none and e.func()==math.equation {link(e.location(),numbering(e.numbering,..counter(math.equation).at(e.location())))}
    else {it}
  }
  set table(inset:(x:3.5pt,y:2.5pt),stroke:(_,y)=>(top:if y==0 {.5pt},bottom:if y==0 {.5pt}))
  show table: it=>align(center,block(breakable:true,stroke:(bottom:.5pt),it))
  show table: set text(size:9pt)
  show table: set par(first-line-indent:0pt,leading:2.8pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:9pt)
  show figure.caption: set par(first-line-indent:0pt,leading:2.8pt,justify:false)
  show figure.caption: it=>context {
    let cap=if it.numbering==none {it.body}else{[#emph[#it.supplement #it.counter.display(it.numbering).] #it.body]}
    layout(sz=>align(if measure(box(cap)).width<=sz.width {center} else {left},cap))
  }
  show footnote: f=>context {if f.numbering!=note-number {f}}
  show footnote.entry: f=>context {
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:2.8pt,spacing:3pt,justify:false)
    if f.note.numbering==note-number {f.note.body} else {f}
  }
  set footnote.entry(separator:line(length:57pt,stroke:.45pt),clearance:8pt,gap:4pt)
  show raw: set text(font:mono-stack,size:8pt)
  show raw.where(block:true): oni-raw-block
  let author(a)={
    let k=addresses(a).map(p=>str(aff.position(x=>x==p)+1)).join(",")
    [#strong(a.name)#if eq(a) {super("*")}#if k!="" {super(k)}]
  }
  let front={
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    line(length:100%,stroke:1pt);v(13.4pt)
    align(center,block(sticky:true,{
      set text(size:14.4pt,weight:"bold")
      set par(leading:6.4pt,first-line-indent:0pt)
      paper-title
    }))
    v(14.8pt);line(length:100%,stroke:1pt);v(20pt)
    if blind {align(center,[#strong[Anonymous Authors]#super("1")])}
    else if authors.len()>0 {align(center,authors.map(author).join([, ]))}
    v(24pt)
  }
  context {
    if measure(front,width:width).height>510pt {set page(columns:1);front}
    else {place(top+left,scope:"parent",float:true,clearance:0pt,block(width:100%,front))}
  }
  let notice={
    if blind {
      [#super("1")Anonymous Institution, Anonymous City, Anonymous Region, Anonymous Country. Correspondence to: Anonymous Author #"<anon.email@domain.com>".]
      parbreak();v(9pt)
      [Preliminary work. Under review by the International Conference on Machine Learning (ICML). Do not distribute.]
    } else if authors.len()>0 {emph([Preprint.#if paper-date!=none and paper-date!="" {[ #paper-date.]}])}
  }
  let note-content={
    if authors.any(eq) {[#super("*")Equal contribution. ]}
    for (i,t) in aff.enumerate() {[#super(str(i+1))#t. ]}
    if emails.len()>0 {[Correspondence to: #emails.map(a=>[#a.name #" <"#link("mailto:"+a.email,a.email)#">"]).join([, ]).]}
    if authors.len()>0 and (aff.len()>0 or emails.len()>0) {parbreak();v(9pt)}
    if accept { // The proceedings number is not inferred from older camera-ready macros.
      [#emph[Proceedings of the 44#super("th") International Conference on Machine Learning], Rio de Janeiro, Brazil.#if volume!=none and volume!="" {[ PMLR #volume, 2027.]} Copyright 2027 by the author(s).]
    } else {notice}
  }
  if blind or accept or authors.len()>0 {
    block(height:0pt,above:0pt,below:0pt,footnote(numbering:note-number,note-content))
    counter(footnote).update(0)
  }
  if "abstract" in slots {
    align(center,block(sticky:true,text(size:12pt,weight:"bold")[Abstract]))
    block(inset:(x:20pt),{set par(leading:3pt,first-line-indent:0pt,spacing:4pt);slots.abstract})
    v(22pt)
  }
  keyword-note
  let conflict=slots.at("competing-interests",default:none)
  let text-body=slots.body
  if accept and conflict!=none {
    let ns=if text-body.func()==[].func() {text-body.children} else {(text-body,)}
    let leave=false; let done=false
    for t in ns {
      if t.func()==heading and t.depth==1 {
        if leave and not done {block([#strong[Conflict of Interest Disclosure.] #conflict]);done=true}
        leave=true
      }
      t
    }
    if not done {block([#strong[Conflict of Interest Disclosure.] #conflict])}
  } else {text-body}
  let sec(l,k,private:false)=if k in slots and (not private or not blind) {heading(numbering:none,l);slots.at(k)}
  sec([Acknowledgements],"acknowledgements",private:true)
  let ai=slots.at("ai-declaration",default:none)
  if ai not in (none,[],[ ]){heading(numbering:none)[AI Disclosure Statement];ai}
  sec([Impact Statement],"impact-statement")
  if slots.bibliography!=none {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:9pt,leading:3.3pt,entry-spacing:5pt,hanging-indent:10pt)
  }
  if "appendix" in slots {
    pagebreak(weak:true)
    set page(columns:if meta.at("icml_two_column_appendix",default:false) {2} else {1})
    counter(heading).update(0);set heading(numbering:"A.1.")
    slots.appendix
  }
}
