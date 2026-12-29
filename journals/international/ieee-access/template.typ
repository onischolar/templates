#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let names = authors.map(a=>a.name)
  let affiliated(a)=a.at("affiliation_list",default:()).map(x=>if x.at("name_en",default:"")!=""{x.name_en}else{x.at("name",default:"")}).filter(x=>x!="")
  let affs=authors.map(affiliated).flatten().dedup()
  let blue=rgb("#00629b")
  let subgray=rgb("#58595b")
  let margins=37pt
  let width=502pt
  let front-measure=433pt
  let issued = meta.at("publication_history", default: "")
  let doi=meta.at("doi", default: "")
  let volume=meta.at("volume", default: "")
  let year=meta.at("volume_year", default: "")
  let author-head=if names.len()>0 { names.first() + if names.len()>1 {" et al."} else {""} } else {""}
  let head=if named { (if meta.at("running_head",default:"") not in (none,""){meta.running_head}else{meta.title}) } else { meta.title }
  let compact(t)={
    let cs=t.clusters().slice(0,calc.min(t.clusters().len(),110))
    let n=cs.len()
    let f(s)=text(font:latin-sans,size:7pt,s)
    let shorten(i)=cs.slice(0,i).join("") + if i==t.clusters().len() {""} else {"…"}
    while n>0 and measure(box(f(shorten(n)))).width>405pt { n -= 1 }
    f(shorten(n))
  }
  set document(title: if meta.title == "" { "Untitled manuscript" } else { meta.title }, author: names)
  set columns(gutter: 20pt)
  set page(width:8in, height:783pt, margin:(x:margins, top:65pt, bottom:52pt), columns:2,
    foreground: context {
      let n=counter(page).get().first()
      let odd=calc.odd(n)
      if n==1 {
        place(top+left, dx: 446.9pt, dy: 18pt, image("access-title-logo.jpeg",width:92pt,alt:"IEEE Access"))
      } else {
        place(top+left, dx:if odd {462pt} else {37pt}, dy:18pt, image("access-running-logo.jpeg",width:77pt,alt:"IEEE Access"))
        place(top+left, dx:if odd {37pt} else {130pt}, dy:22pt, block(width:405pt,align(if odd {left} else {right},compact(if author-head=="" {head}else{author-head+": "+head}))))
      }
      place(top+left, dx:margins, dy:if n==1 {44.7pt}else{36.5pt},line(length:width,stroke:0.5pt))
    },
    footer-descent: 13pt, footer: context {
      set text(font:latin-sans,size:6pt)
      set par(leading:3pt,spacing:0pt,first-line-indent:0pt)
      let n=counter(page).get().first()
      let v=if volume=="" and year=="" {[]} else {[VOLUME #volume#if volume!="" and year!="" {[, ]}#year]}
      grid(columns:(1fr,1fr),align:(left,right), if calc.odd(n) {v}else{str(n)}, if calc.odd(n) {str(n)}else{v})
    })
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:0.8em,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,justify:true,first-line-indent:(amount:10pt,all:false))
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1 {numbering("I.",n.first())}
    else if n.len()==2 {numbering("A.",n.last())}
    else if n.len()==3 {numbering("1)",n.last())}
    else {numbering("a)",n.last())}
  })
  show heading: set par(justify:false, first-line-indent:0pt)
  show heading: set block(above:12pt, below:3pt, sticky:true)
  show heading.where(level:1): set text(font:("Helvetica",)+latin-sans,size:9pt,weight:"bold",fill:blue)
  show heading.where(level:1): upper
  show heading.where(level:2): set text(font:("Helvetica",)+latin-sans,size:9pt,weight:"bold",style:"italic",fill:subgray)
  show heading.where(level:2): upper
  show heading.where(level:3): set text(font:("Helvetica",)+latin-sans,size:9pt,fill:subgray)
  show heading.where(level:3): smallcaps
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(font:("Helvetica",)+latin-sans,size:9pt,style:"italic")
  set math.equation(numbering:"(1)")
  show ref: it=>context {
    let el=it.element
    if el!=none and el.func()==math.equation {
      link(el.location(),numbering(el.numbering,..counter(math.equation).at(el.location())))
    } else {it}
  }
  set figure.caption(separator: [ ])
  show figure.where(kind:image): set figure(supplement:[Fig.])
  show figure.where(kind:table): set figure(supplement:[Table],numbering:"I")
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(font:("Helvetica",)+latin-sans,size:7pt,weight:"bold")
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.caption: it=>context {
    let prefix=if it.kind==table {"TABLE"} else {"FIGURE"}
    let suffix=if it.kind==table {""} else {"."}
    let mark=if it.numbering==none {[]} else {text(fill:blue)[#prefix #it.counter.display(it.numbering)#suffix]}
    if it.kind==table {
      block(sticky:true,align(center)[#mark#if mark!=[] {linebreak()}#text(font:latin-serif,size:8pt,weight:"regular",smallcaps(it.body))])
    } else { align(left)[#mark#if mark!=[] {h(0.8em)}#it.body] }
  }
  set table(inset:(x:3pt,y:2pt), stroke:(_,y)=>(top:if y==0 {0.65pt}, bottom:if y==0 {0.4pt}))
  let ieee-table(it, floating:false)=context {
    let start=here()
    let initial=counter(footnote).at(start).first()
    let notes=counter("ieee-access-table-notes")
    align(center,block(breakable:true,stroke:(bottom:0.65pt),{
      set footnote(numbering:if floating {n=>numbering("a",calc.max(1,n - initial))}else{"1"})
      show footnote: fn=>context {
        notes.step()
        context {
          let n=numbering("a",notes.get().first() - notes.at(start).first())
          [#super(n)#metadata((table:start, loc:fn.location(), marker:n, body:fn.body)) <ieee-access-table-note>]
        }
      }
      it
    }))
    if not floating {for item in query(<ieee-access-table-note>).filter(m=>m.value.table==start) {
      align(left,block(text(size:8pt)[#super(item.value.marker)#h(0.3em)#item.value.body]))
    }}
  }
  show figure.where(kind:table): f=>{
    show table: t=>ieee-table(t,floating:f.scope=="parent" and f.placement!=none)
    f
  }
  show table: set text(size:8pt)
  show table: set par(first-line-indent:0pt,leading:3pt)
  let body-note-number(loc)=context {
    let table-notes=query(selector(<ieee-access-table-note>).before(loc)).len()
    str(counter(footnote).at(loc).first() - table-notes)
  }
  show footnote: fn=>context {
    let loc=fn.location()
    let targets=query(<ieee-access-footnote-entry>).filter(entry=>entry.value==loc)
    let mark=super(body-note-number(loc))
    if targets.len()==0 {mark} else {link(targets.first().location(),mark)}
  }
  show footnote.entry: fn=>context {
    let loc=fn.note.location()
    if not query(<ieee-access-table-note>).any(m=>m.value.loc==loc) {
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:3pt)
      [#metadata(loc) <ieee-access-footnote-entry>#link(loc,super(body-note-number(loc)))#h(0.45em)#fn.note.body]
    }
  }
  show raw: set text(font:mono-stack,size:9pt)
  show raw.where(block:true): oni-raw-block
  let front={
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    let info={
      if named and issued!="" { block(text(font:latin-sans,size:7pt,issued)) }
      if named and doi!="" { block(text(size:6pt,style:"italic")[Digital Object Identifier #link("https://doi.org/"+doi,doi)]) }
    }
    context {
      let h0=measure(info,width:width).height
      info
      v(calc.max(0pt,44pt-h0))
    }
    block(sticky:names.len()>0, text(font:("Helvetica",)+latin-sans,size:22pt,weight:"bold",fill:blue,meta.title))
    if named and names.len()>0 {
      v(15pt)
      let pieces=authors.map(a=>{
        let n=affiliated(a).map(s=>str(affs.position(t=>t==s)+1)).join(",")
        let m=a.at("membership",default:"")
        [#a.name#if n!="" {super(n)}#if m!="" {[,#h(0.3em)#emph(m)]}]
      })
      block(width:front-measure,text(font:("Helvetica",)+latin-sans,size:10pt,weight:"bold",pieces.join([, ],last:[, and ])))
      for (i,a) in affs.enumerate() {
        block(width:422pt,text(size:7.5pt)[#super(str(i+1))#a])
      }
      let corr=authors.filter(a=>a.at("corresponding",default:false))
      if corr.len()>0 {
        v(3pt)
        block(width:422pt,text(size:7.5pt)[Corresponding author#if corr.len()>1 {[s]}: #corr.map(a=>{
          [#a.name#if a.at("email",default:"")!="" { [ (e-mail: #link("mailto:"+a.email,a.email))] }]
        }).join([; ]).])
      }
      if "author-note" in slots { block(text(size:8pt,slots.at("author-note"))) }
      if "funding" in slots { block(text(size:8pt,slots.at("funding"))) }
    }
    if "abstract" in slots {
      v(27pt)
      block(width:front-measure,{
        set par(justify:true,first-line-indent:0pt)
        [#text(font:latin-sans,weight:"bold",fill:blue)[ABSTRACT] #slots.abstract]
      })
    }
    if meta.keywords_list.len()>0 {
      v(if "abstract" in slots {17pt} else {10pt})
      block(width:front-measure,[#text(font:latin-sans,weight:"bold",fill:blue)[INDEX TERMS] #meta.keywords_list.sorted(key:lower).join(", ")])
    }
    v(20pt)
  }
  context {
    if measure(front,width:width).height>175mm {
      set page(columns:1)
      front
    } else {
      place(top+left,scope:"parent",float:true,clearance:5pt,block(width:100%,front))
    }
  }
  slots.body
  if "appendix" in slots {
    counter(heading).update(0)
    show heading.where(level:1): set heading(hanging-indent:0pt)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1 {[Appendix #numbering("A",n.first())#linebreak()]} else {numbering("A.",n.last())}
    })
    slots.appendix
  }
  if (named and "acknowledgements" in slots) or "ai-declaration" in slots {
    heading(numbering:none)[Acknowledgment]
    if named and "acknowledgements" in slots { slots.acknowledgements }
    if "ai-declaration" in slots { slots.at("ai-declaration") }
  }
  if slots.bibliography!=none and slots.bibliography!=[] {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:8pt,leading:3pt,entry-spacing:2pt)
  }
  if named and "biography" in slots {
    v(12pt)
    set text(size:8pt)
    set par(justify:true,leading:4pt)
    show strong: set text(font:latin-sans)
    show image: set image(width:72pt,height:90pt,fit:"cover")
    show figure.where(kind:image): it=>align(left,it.body)
    slots.at("biography")
  }
}
