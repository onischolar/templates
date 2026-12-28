#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib


#let ieee-appendices(body) = {
  let nodes = body.fields().at("children", default: (body,))
  let major = nodes.filter(it => it.func() == heading and it.depth == 1)
  let multiple = major.len() > 1
  counter(heading).update(0)
  set heading(numbering: if multiple { "A.1" } else { none }, supplement: [Appendix])
  show heading.where(level: 1): h => context {
    let n = counter(heading).at(h.location())
    block(width: 100%, above: 9pt, below: 3pt, sticky: true, align(center, smallcaps([
      Appendix#if multiple { [ #numbering("A", n.first())] }
      #if h.body not in ([], [Appendix]) { linebreak(); h.body }
    ])))
  }
  if major.len() == 0 {
    block(width: 100%, above: 9pt, below: 3pt, sticky: true, align(center, smallcaps[Appendix]))
  }
  body
}

#let pes-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let get(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:[])
  let has(c)=c not in ("",[],none)
  let units(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!="" {u.name_en}else{u.name}).filter(u=>u!="").dedup()
  set document(title:if has(meta.title){meta.title}else{"Untitled manuscript"},author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(left:48pt,right:45.5pt,top:48pt,bottom:48pt),columns:2,numbering:"1",number-align:top+right)
  set columns(gutter:10pt)
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:.8em,bottom-edge:-.2em)
  set par(leading:2pt,spacing:2pt,justify:true,first-line-indent:(amount:10pt,all:true))
  let nums=(..args)=>{
    let n=args.pos()
    if n.len()==1{numbering("I.",n.last())}
    else if n.len()==2{numbering("A.",n.last())}
    else if n.len()==3{numbering("1)",n.last())}
    else{numbering("a)",n.last())}
  }
  set heading(numbering:nums)
  show heading:set text(size:10pt)
  show heading:set block(above:9pt,below:3pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):it=>align(center,smallcaps(it))
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top,separator:linebreak())
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,justify:false)
  show figure.caption.where(kind:table):set align(center)
  show figure.caption.where(kind:table):set block(sticky:true)
  set table(inset:(x:3pt,y:3pt))
  show table:set text(size:8pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  let front=block(width:100%,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    if has(meta.title){block(width:100%,below:12pt,align(center,text(size:24pt,meta.title)))}
    if authors.len()>0 {
      block(width:100%,below:8pt,align(center,text(size:11pt,[#authors.map(a=>a.name).join(", ",last:" and ")#if has(get("member_grade")){[, #emph(get("member_grade"))]}])))
    }
  })
  if has(meta.title) or authors.len()>0{place(top,scope:"parent",float:true,clearance:12pt,front)}
  if authors.any(a=>units(a).len()>0 or has(a.at("email",default:""))) or (named and has(get("paper_note"))) {
    footnote(numbering:n=>"*",{
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      if named and has(get("paper_note")){get("paper_note");parbreak()}
      for a in authors {
        let info=units(a)
        if info.len()>0 or has(a.at("email",default:"")) {
          [#a.name#if info.len()>0{[, #info.join("; ")]}#if has(a.at("email",default:"")){[ (#a.email)]}.]
          parbreak()
        }
      }
    })
    counter(footnote).update(0)
  }
  if has(slot("abstract")){block(above:3pt,below:5pt,text(size:9pt,weight:"bold",[#emph[Abstract]—#slot("abstract")]))}
  if meta.keywords_list.len()>0{block(below:7pt,text(size:9pt,weight:"bold",[#emph[Index Terms]—#meta.keywords_list.join(", ")]))}
  oni-run-in-headings(slots.body,levels:(3,4))
  if has(slot("appendix")){ieee-appendices(slot("appendix"))}
  for (key,label) in (("acknowledgements",[Acknowledgements]),("funding",[Funding]),("author-contributions",[Author Contributions]),("competing-interests",[Competing interests]),("data-availability",[Data availability])) {
    if (named or key=="data-availability") and has(slot(key)){heading(numbering:none,label);slot(key)}
  }
  if has(slot("bibliography")){heading(numbering:none)[References];render-bib(slot("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt)}
  if named and has(slot("biography")){heading(numbering:none)[Biography];slot("biography")}
}

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  if meta.at("journal_mode",default:"generic")=="pes" {return pes-template(meta:meta,slots:slots)}
  show: oni-academic-defaults
  let blind = meta.at("is_blind", default: false)
  let authors = if blind { () } else { meta.at("authors", default: ()) }
  let title = meta.at("title", default: "")
  let abstract = slots.at("abstract", default: meta.at("abstract", default: ""))
  set document(title: if title==""{"Untitled manuscript"}else{title}, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: (x: 0.7in, top: 0.8in, bottom: 0.85in), columns: 2, numbering: "1")
  set columns(gutter: 0.22in)
  set text(font: latin-serif, size: 10pt, lang: meta.at("lang_code", default: "en"))
  set par(justify: true, leading: 0.45em, first-line-indent: 1em)
  set heading(numbering: "I.A.1")
  show heading.where(level: 1): set align(center)
  show heading: set text(size: 10pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 8pt)
  set math.equation(numbering: "(1)")

  if title != "" or authors.len() > 0 {
    place(top + center, scope: "parent", float: true, clearance: 1.3em, block(width: 100%)[
      #set align(center)
      #set par(first-line-indent: 0pt, justify: false)
      #if title != "" { text(size: 22pt, title); v(0.7em) }
      #if blind { [Anonymous Authors] } else if authors.len() > 0 {
        grid(
          columns: calc.min(3, authors.len()), column-gutter: 2em, row-gutter: 0.9em, align: center + top,
          ..authors.map(a => [
            #text(size: 12pt)[#a.name]
            #for u in a.affiliation_list{linebreak(); emph(if u.at("name_en",default:"")!=""{u.name_en}else{u.name})}
          ]),
        )
      }
    ])
  }
  if abstract != "" { par[*Abstract*—#abstract] }
  if meta.at("keywords", default: "") != "" { par[*Index Terms*—#meta.keywords] }
  slots.at("body", default: [])
  if "appendix" in slots { ieee-appendices(slots.appendix) }
  if "acknowledgements" in slots and not blind {
    heading(numbering: none, [Acknowledgements])
    slots.acknowledgements
  }
  for (key,title) in (("funding",[Funding]),("author-contributions",[Author contributions]),("competing-interests",[Competing interests]),("data-availability",[Data availability])) {
    let value=slots.at(key,default:none)
    if (not blind or key=="data-availability") and value not in (none, [], [ ], "") {
      heading(numbering:none,title)
      value
    }
  }
  if slots.at("bibliography", default: none) != none {
    heading(numbering: none, [References])
    render-bib(slots.bibliography, size: 8pt)
  }
  if "biography" in slots and not blind {
    heading(numbering: none, [Biography])
    slots.biography
  }
}

