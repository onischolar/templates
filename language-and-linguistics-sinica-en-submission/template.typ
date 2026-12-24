#import "/__oni__/prelude.typ": latin-serif, zh-serif
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in ("",none,(),[])
  let blind=get("is_blind")==true
  let mode=get("paper_part",d:"proof")
  let masked=blind or mode!="proof"
  let authors=if masked {()}else{get("authors",d:())}
  let nm(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let units=authors.map(a=>a.at("affiliation_list",default:())).flatten().filter(u=>has(u.name))
  let ids=units.map(u=>u.name).dedup()
  let address(k)={
    let preferred=units.find(u=>u.name==k and has(u.at("name_en",default:"")))
    if preferred==none{k}else{preferred.name_en}
  }
  let fontset=(..latin-serif.slice(0,2),..zh-serif).dedup()
  let pitch=12.1pt
  set document(title:meta.title,author:authors.map(nm))
  set page(width:155mm,height:240mm,margin:(top:35mm,bottom:30mm,x:20.1mm),header:none,footer-descent:9.6mm,
    footer:context{
      let n=counter(page).get().first()
      align(if calc.even(n){left}else{right},text(font:fontset,size:8pt,top-edge:8pt,bottom-edge:0pt,str(n)))
    })
  set text(font:fontset,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"en")
  set par(justify:true,leading:pitch - 10.5pt,spacing:pitch - 10.5pt,first-line-indent:21pt)
  set heading(numbering:"1.1")
  show heading: h=>block(width:100%,above:pitch,below:pitch,sticky:true,{
    set par(justify:false,first-line-indent:0pt)
    let size=(12.5pt,12pt,11pt,10.5pt,10.5pt).at(calc.min(h.level,5)-1)
    set text(size:size,top-edge:size)
    let num=if h.numbering!=none {context {counter(heading).display()+if h.level==1 {[.]}else{[]}}}else{[]}
    let already=h.body.has("text") and h.body.text.match(regex("^[0-9]+(\\.[0-9]+)*\\.?\\s"))!=none
    if h.numbering!=none and not already {
      grid(columns:(if h.level==1 {18pt}else{36pt},1fr),column-gutter:0pt,strong(num),if h.level < 6 {strong(h.body)}else{h.body})
    } else if h.level < 6 {strong(h.body)} else {h.body}
  })
  set table(stroke:(left:none,right:none,top:.45pt,bottom:.45pt),inset:(x:4pt,y:2.7pt))
  show table.cell: set text(size:10.5pt)
  set figure(gap:5pt)
  show figure: set block(above:12.1pt,below:12.1pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:[. #h(4pt)])
  show figure.caption: set text(size:10.5pt)
  show figure.caption: set par(justify:false,first-line-indent:0pt)
  show figure.caption.where(kind:table): set align(left)
  show figure.caption.where(kind:image): set align(left)
  show figure.caption: c=>block(sticky:c.kind == table,width:100%,align(left,[
    #if c.numbering!=none {strong[#c.supplement #c.counter.display(c.numbering).];h(5pt)}#c.body
  ]))
  set footnote.entry(indent:0pt,gap:pitch)
  show footnote.entry: set text(size:8.5pt,top-edge:8.5pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:1.3pt,spacing:1.3pt)
  let tag(t)=block(width:100%,sticky:true,above:pitch,below:pitch,text(size:12pt,weight:"bold",t))
  block(width:100%,below:16.1pt,sticky:true,{
    set par(justify:false,first-line-indent:0pt,leading:2.1pt,spacing:2.1pt)
    text(size:14pt,weight:"bold",top-edge:14pt,meta.title)
  })
  if authors.len()>0 {
    block(width:100%,below:13.8pt,{
      set par(justify:false,first-line-indent:0pt)
      text(size:12pt,authors.map(nm).join(", ",last:" and "))
    })
    if ids.len()>0 {
      block(width:100%,below:12.65pt,{
        set par(justify:false,first-line-indent:0pt)
        text(size:11pt,ids.map(address).join(" / "))
      })
    }
  }
  if "abstract" in slots or has(get("keywords_list",d:())) {
    block(width:100%,below:pitch,{
      set text(size:9.5pt,top-edge:9.5pt)
      set par(justify:false,first-line-indent:0pt,leading:1.4pt,spacing:1.4pt)
      if "abstract" in slots {slots.abstract}
      let keys=get("keywords_list",d:())
      if has(keys) {
        block(width:100%,above:10.9pt,[*Keywords:* #if keys==() {[]}else{keys.join(", ")}])
      }
    })
  }
  if mode!="abstract" {
    slots.body
    if not masked and has(get("funding_statement")) {
      tag("Funding")
      get("funding_statement")
    }
    if not masked and "acknowledgements" in slots {
      tag("Acknowledgements")
      slots.acknowledgements
    }
    if has(get("abbreviations")) {
      tag("List of abbreviations")
      get("abbreviations")
    }
    if "appendix" in slots {slots.appendix}
    if "bibliography" in slots and (slots.at("bibliography",default:none) not in (none,[],[ ])) {
      tag("References")
      slots.bibliography
    }
  }
}
