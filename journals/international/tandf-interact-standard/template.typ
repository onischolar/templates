#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:))={
  let large=false
  let named=not meta.is_blind
  let authors=if named {meta.authors} else {()}
  let double=meta.at("double_spacing",default:false)
  let suppl=meta.at("supplementary_manuscript",default:false)
  let art=meta.at("article_type",default:"")
  let date=if named and not suppl {meta.at("article_history",default:"")} else {""}
  let measure-width=if large {210mm - 2in} else {408pt}
  let m=(210mm - measure-width)/2
  let y=if large {1in} else {(297mm - 650pt)*0.4}
  let bottom=if large {1in} else {297mm - 650pt - y}
  let cm=latin-serif.at(4)
  let pitch=if double {21pt} else {13pt}
  let lead=pitch - 8.8pt
  let field(lbl,txt)=block(above:13pt,below:0pt,breakable:true,{
    set text(size:9pt)
    set par(leading:if double {9pt} else {2.8pt},spacing:if double {9pt} else {2.8pt},first-line-indent:0pt)
    pad(left:12pt,right:60pt,[#strong(lbl)#linebreak()#txt])
  })
  let zip(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(t=>t!="").dedup()
  let affs=authors.map(zip).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:m,top:y,bottom:bottom),
    footer-descent:20pt,footer:context {
      if counter(page).get().first()>1 {align(center,text(size:11pt,counter(page).display("1")))}
    })
  set text(font:cm,size:11pt,lang:meta.lang_code,hyphenate:true,top-edge:.8em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:if double {24pt} else if large {17pt} else {12pt})
  show regex("\S{34,}"): token=>token.text.clusters().chunks(7).map(a=>a.join("")).join(sym.zws)
  set heading(numbering:"1.1.")
  show heading: set text(size:11pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)): set par(justify:false,first-line-indent:0pt)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)): set block(above:22pt,below:12pt,sticky:true)
  show heading.where(level:2): set text(style:"italic")
  show heading.where(level:2): set block(above:20pt,below:7pt)
  show heading.where(level:3): set text(style:"italic",weight:"regular")
  show heading.where(level:3): set block(above:12pt,below:6pt)
  let inline-title(it)=context {
    let prefix=if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location())) ]}else{[]}
    let title=if it.body.func()==text and it.body.text.ends-with("."){it.body}else{[#it.body.]}
    text(style:if it.level==4{"italic"}else{"normal"},weight:if it.level==4{"bold"}else{"regular"},prefix+title)
    h(0.45em)
  }
  show heading.where(level:4):inline-title
  show heading.where(level:5):inline-title
  let parts(d)=if d.func() == [].func() {d.children} else {(d,)}

  set math.equation(numbering:"(1)")
  show ref: it=>context {
    let e=it.element
    if e!=none and e.func()==math.equation {link(e.location(),numbering(e.numbering,..counter(math.equation).at(e.location())))}
    else {it}
  }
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
  show figure.caption: set text(size:8pt)
  show figure.caption: set par(leading:3.6pt,spacing:0pt,first-line-indent:0pt,justify:false)
  show figure.caption: it=>context {
    let lbl=if it.numbering==none {[]} else {strong([#it.supplement #it.counter.display(it.numbering).])}
    let cap=[#lbl#h(7pt)#it.body]
    if it.kind==table {align(left,block(sticky:it.kind == table,width:100%,cap))}
    else {
      v(12pt)
      layout(sz=>align(if measure(box(cap)).width <= sz.width {center} else {left},cap))
    }
  }
  set table(inset:(x:4pt,y:2.5pt),stroke:(_,y)=>(top:if y==0 {.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table: set text(size:8pt)
  show table: set par(leading:2.6pt,spacing:0pt,first-line-indent:0pt)
  show table: it=>context {
    let start=here(); let c=counter("interact-notes")
    align(center,block(breakable:true,stroke:(bottom:.5pt),{
  show footnote: f=>context {c.step(); context {
        let n=numbering("a",c.get().first() - c.at(start).first())
        [#super(n)#metadata((start:start,loc:f.location(),n:n,body:f.body)) <interact-table-note>]
      }}
      it
    }))
    for a in query(<interact-table-note>).filter(a=>a.value.start==start) {align(left,text(size:8pt)[#super(a.value.n)#h(.3em)#a.value.body])}
  }
  set footnote.entry(separator:line(length:100%,stroke:0.25pt))
  let contact-number(_)=[]
  let footnum(loc)=context str(counter(footnote).at(loc).first() - query(selector(<interact-table-note>).before(loc)).len())
  show footnote: f=>context {
    let loc=f.location(); let target=query(<interact-body-note>).find(a=>a.value==loc)
    if f.numbering!=contact-number {if target==none {super(footnum(loc))} else {link(target.location(),super(footnum(loc)))}}
  }
  show footnote.entry: f=>context {
    let loc=f.note.location()
    if f.note.numbering==contact-number {pad(left:8.5pt,text(size:8pt,f.note.body))}
    else if not query(<interact-table-note>).any(a=>a.value.loc==loc) {
      set text(size:8pt); set par(first-line-indent:0pt,leading:3.6pt)
      [#metadata(loc) <interact-body-note>#link(loc,super(footnum(loc)))#h(.45em)#f.note.body]
    }
  }
  show quote.where(block:true): it=>block(above:6pt,below:6pt,inset:(x:12pt),text(size:10pt,it.body))
  show raw: set text(font:mono-stack,size:9pt)
  show raw.where(block:true): oni-raw-block
  block({
    set par(justify:false,leading:4pt,spacing:3pt,first-line-indent:0pt)
    v(if double {61pt} else {52pt})
    if art!="" {text(size:12pt,upper(art)); v(if double {25pt} else {17pt})}
    block(sticky:authors.len()>0,{set par(leading:if double {15.6pt} else {5.6pt}); text(size:13pt,weight:"bold",meta.title)})
    if authors.len()>0 {
      v(13pt)
      block(authors.map(a=>{
        let ids=zip(a).map(b=>numbering("a",affs.position(q=>q==b)+1)).join(",")
        [#a.name#if ids!="" {super(ids)}]
      }).join(", ",last:" and "))
      if affs.len()>0 {
        v(6pt)
        block(text(size:10pt,affs.enumerate().map(((i,a))=>[#super(numbering("a",i+1)) #a]).join("; ")))
      }
    }
    if date!="" {field([ARTICLE HISTORY],date)}
    if "abstract" in slots {field([ABSTRACT],slots.abstract)}
    if "abbreviations" in slots {field([Abbreviations],slots.at("abbreviations"))}
    if meta.keywords_list.len()>0 {field([KEYWORDS],meta.keywords_list.join("; "))}
    if meta.keywords_en_list.len()>0 and meta.keywords_en_list!=meta.keywords_list {field([KEYWORDS (ENGLISH)],meta.keywords_en_list.join("; "))}
    let codes=meta.at("classification_codes",default:(:))
    for k in ("MSC","JEL","PACS") {
      let v=meta.at("classification_"+lower(k),default:"")
      if v!=""{codes.insert(k,v)}
    }
    for (tag,c) in codes {field([#if upper(tag)=="MSC" {[AMS]} else {upper(tag)} CLASSIFICATION],c)}
    v(13pt)
  })
  let corr=authors.filter(a=>a.at("corresponding",default:false))
  if corr.len()>0 or (named and "author-note" in slots) {
    box(width:0pt,footnote(numbering:contact-number)[
      #if corr.len()>0 {[#strong[CONTACT] #corr.map(a=>[#a.name#if a.at("email",default:"")!="" {[. Email: #link("mailto:"+a.email,a.email)]}]).join("; ")]}
      #if "author-note" in slots {slots.at("author-note")}
    ])
    counter(footnote).update(0)
  }
  oni-run-in-headings(slots.body)
  for (lbl,k,ok) in (
    ([Acknowledgements],"acknowledgements",named),
    ([Disclosure statement],"competing-interests",true),
    ([Funding],"funding",named),
    ([Notes on contributors],"biography",named),
    ([Data availability statement],"data-availability",true),
    ([AI Use Disclosure],"ai-declaration",true),
  ) {if ok and k in slots {heading(numbering:none,lbl); slots.at(k)}}
  if slots.bibliography!=none and slots.bibliography!=[] {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:10pt,leading:if double {11.4pt} else {4pt},entry-spacing:4pt,hanging-indent:12pt)
  }
  if "supplementary-information" in slots {heading(numbering:none)[Supplementary material]; slots.at("supplementary-information")}
  if "end-floats" in slots {pagebreak(weak:true); slots.at("end-floats")}
  if "landscape" in slots {
    pagebreak(weak:true)
    context {
      let body=slots.at("landscape")
      let w=297mm - y - bottom - 2pt
      let panel=block(width:w,breakable:false,body)
      if measure(panel,width:w).height <= measure-width - 4pt { align(center,rotate(-90deg,reflow:true,panel)) }
      else {set page(flipped:true,margin:(x:20mm,y:20mm)); body}
    }
    pagebreak(weak:true)
  }
  if "appendix" in slots {
    counter(heading).update(0)
    set heading(numbering:(..c)=>if c.pos().len()==1 {[Appendix #numbering("A.",c.pos().first())]} else {numbering("A.1.",..c.pos())})
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    let a=0
    for p in parts(oni-run-in-headings(slots.appendix)) {
      if p.func()==heading and p.depth==1 {a += 1; p}
      else {let n=calc.max(a,1); set figure(numbering:i=>numbering("A1",n,i)); set math.equation(numbering:i=>[(#numbering("A1",n,i))]); p}
    }
  }
}
