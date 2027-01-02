#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("competing-interests", "anonymous-competing-interests"), ("data-availability", "anonymous-data-availability")) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:[])
  let has(x) = x not in (none,"",[],(),[ ])
  let title = meta.at("title",default:"")
  let journal = meta.at("journal_name",default:"Energy Advances")
  let water = journal == "Environmental Science: Water Research & Technology"
  let soft = journal == "Soft Matter"
  let pccp = journal == "Physical Chemistry Chemical Physics"
  let communication = (soft or pccp) and meta.at("article_type",default:"Full paper") == "Communication"
  let justification = if (soft or (pccp and communication)) and not meta.is_blind {s("justification-statement")}else{[]}
  let part = meta.at("document_part",default:"main")
  let single = meta.at("column_layout",default:"article")=="review"
  let authors = if meta.is_blind {()} else {meta.authors}
  let units(a) = a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let addresses = authors.map(units).flatten().dedup(key:u=>u.name)
  let marks(a) = units(a).map(u=>numbering("a",addresses.position(v=>v.name==u.name)+1)).join(",")
  let contacts = authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
  if contacts.len()==0 {let a=authors.find(x=>has(x.at("email",default:"")));if a!=none{contacts=(a,)}}
  let present=authors.filter(a=>has(a.at("present_address",default:"")))
  let address-mark(i)=("†","‡","§","¶","‖").at(calc.rem(i,5)) * (calc.floor(i/5)+1)
  let reply=s(if meta.is_blind{"revision-response-blind"}else{"revision-response"})
  let cover=if meta.is_blind{[]}else{s("cover-letter")}
  set document(title:title,author:authors.map(a=>a.name))

  let section(k,label) = {
    if has(s(k)) {
      heading(level:1,numbering:none,outlined:false,label)
      s(k)
    }
  }
  let references() = {
    let manual = s("bib_manual")
    let automatic = s("bibliography")
    if has(manual) or has(automatic) or has(s("notes")) {
      heading(level:1,numbering:none,outlined:false)[Notes and references]
      if has(s("notes")) { s("notes"); parbreak() }
      if has(automatic) {
        render-bib(automatic,size:if single{11pt}else{9pt},leading:4pt,entry-spacing:4pt,hanging-indent:11pt)
      } else if has(manual) {manual}
    }
  }
  set page(paper:"us-letter",margin:(x:42.5pt,top:53pt,bottom:49pt),columns:if single{1}else{2},
    footer:context {
      let page-no = counter(page).get().first()
      set text(font:latin-sans,size:7pt)
      set par(first-line-indent:0pt)
      if calc.odd(page-no) {align(right,[#if has(journal) [#journal #h(3pt) | #h(3pt)] #page-no])}
      else {align(left,[#page-no #if has(journal) [#h(3pt) | #h(3pt) #journal]])}
    })
  set columns(gutter:18.4pt)
  set text(font:latin-serif,size:if single{12pt}else{9pt},lang:"en",top-edge:.8em,bottom-edge:0pt)
  set par(first-line-indent:(amount:9pt,all:false),leading:if single{8pt}else{5.05pt},spacing:if single{8pt}else{5.05pt},justify: not single)
  set heading(numbering:"1.1")
  show heading: set text(font:latin-sans,size:if single{12pt}else{10pt},weight:"bold")
  show heading: set par(first-line-indent:0pt,justify:false,leading:4pt)
  show heading: set block(above:if single{14pt}else{10pt},below:6pt,sticky:true)
  show heading.where(level:1): set text(size:if single{14pt}else{12pt},weight:"regular")
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): set text(style:"italic",weight:"regular",size:if single{11pt}else{9pt})
  show heading.where(level:5): set text(size:if single{10pt}else{8.5pt},weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:h(.45em))
  show figure.caption: set text(font:latin-sans,size:if single{10pt}else{8pt})
  show figure.caption: set par(first-line-indent:0pt,justify:false,leading:4pt)
  show figure.caption.where(position:top): set block(sticky:true)
  set table(inset:(x:3pt,y:3pt))
  show table: set text(font:latin-serif,size:if single{10pt}else{8pt})
  show table.cell: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let symbols = ("†","‡","§","¶","║")
  set footnote(numbering:n=>symbols.at(calc.rem(n - 1,symbols.len())) * (calc.floor((n - 1)/symbols.len()) + 1))
  show footnote.entry: set text(size:if single{9pt}else{7pt})
  show footnote.entry: set par(first-line-indent:0pt,leading:3pt)
  show footnote.entry:e=>context{if not query(<rsc-abstract-inline-note>).any(m=>m.value==e.note.location()){e}}
  set math.equation(numbering:"(1)")

  let front = block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    if has(journal) {text(font:latin-sans,weight:"bold",size:23.8pt,journal);v(5pt)}
    let article-type=meta.at("article_type",default:"Article")
    if has(article-type) {
      block(width:100%,fill:rgb("8fa0b0"),inset:(x:12pt,y:9pt),text(font:latin-sans,fill:white,size:11pt,upper(article-type)))
    } else {v(9pt)}
    pad(left:if single{0pt}else{145.5pt},{
      block(width:100%,sticky:authors.len()>0,below:12pt,text(font:latin-sans,weight:"bold",size:if single{18pt}else{14.3pt},title))
      if authors.len()>0 {
        text(font:latin-sans,size:if single{12pt}else{10pt},authors.map(a=>[
          #a.name#if has(marks(a)) {super(marks(a))}#if a in contacts{super("*")}#if a in present{super(address-mark(present.position(x=>x==a)))}
        ]).join([, ],last:[ and ]))
      }
      if has(s("abstract")) {
        show footnote: f => context{pdf.artifact([#metadata(f.location())<rsc-abstract-inline-note>]);[(#f.body)]}
        v(14pt)
        s("abstract")
      }
      if meta.keywords_list.len()>0 {block(width:100%,above:5pt,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    })
    v(12pt)
  })
  let main() = {
    if single {front} else {
      context {
        if measure(front,width:527pt).height < 460pt {
          place(top,scope:"parent",float:true,clearance:0pt,front)
        } else {set page(columns:1);front}
      }
    }
    if addresses.len()>0 or contacts.len()>0 or present.len()>0 {
      let address-block=block(width:if single{100%}else{254pt},{
        set text(size:if single{10pt}else{7pt},style:"italic")
        set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
        line(length:100%,stroke:.3pt)
        for (i,u) in addresses.enumerate(){[#super(numbering("a",i+1)) #u.name];parbreak()}
        for a in contacts {[#super("*") #a.name; E-mail: #link("mailto:"+a.email,a.email)];parbreak()}
        for (i,a) in present.enumerate(){[#super(address-mark(i)) Present address (#a.name): #a.present_address];parbreak()}
      })
      if single {address-block} else {place(bottom+left,scope:"parent",float:true,clearance:8pt,address-block)}
    }
    if water {heading(level:1,numbering:none,outlined:false)[Water Impact Statement];s("water-impact-statement")}
    else if has(s("water-impact-statement")){section("water-impact-statement",[Additional statement])}
    if communication {
      set heading(numbering:none)
      show heading: h=>text(font:latin-serif,size:if single{12pt}else{9pt},weight:"regular")[#h.body. ]
      oni-run-in-headings(s("body"),levels:(1,2,3,4,5,6))
    }else if soft or pccp {
      set heading(numbering:none)
      s("body")
    }else{s("body")}
    s("tables");s("figures")
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1): h => {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        h
      }
      let appendix-number(n)=[#numbering("A",counter(heading).get().first()).#n]
      set figure(numbering:appendix-number)
      set math.equation(numbering:n=>[(#appendix-number(n))])
      s("appendix")
    }
    if not meta.is_blind {section("author-contributions",[Author contributions])}
    heading(level:1,numbering:none,outlined:false)[Conflicts of interest];s("competing-interests")
    heading(level:1,numbering:none,outlined:false)[Data availability];s("data-availability")
    let ai=s(if meta.is_blind{"ai-declaration-blind"}else{"ai-declaration"})
    if not meta.is_blind and (has(s("acknowledgements")) or has(s("funding")) or has(ai)){
      heading(level:1,numbering:none,outlined:false)[Acknowledgements]
      s("acknowledgements")
      if has(s("funding")){block([*Funding:* #s("funding")])}
      if has(ai){block([*AI declaration:* #ai])}
    }else if meta.is_blind and has(ai){heading(level:1,numbering:none,outlined:false)[AI declaration];ai}
    references()
  }
  
  if part=="main" or part=="preview" {main()}
  if part == "main" {
    if has(s("supplementary-information")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supplementary information is supplied separately.]))
    }
    if has(s("toc-graphic")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [The table of contents graphic is supplied separately.]))
    }
    if has(s("toc-text")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [The table of contents text is supplied separately.]))
    }
  }
  if part=="main" {
    if has(cover){[The cover letter is supplied separately.];parbreak()}
    if has(reply){[The response to reviewers is supplied separately.];parbreak()}
    if has(justification){[The submission justification is supplied separately.];parbreak()}
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary-information"))) {
    if part=="preview" {pagebreak(weak:true)}
    set page(columns:1)
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
    heading(numbering:none)[Supplementary Information]
    if has(title) {block(width:100%,text(size:14pt,weight:"bold",title))}
    if authors.len()>0 {block(width:100%,authors.map(a=>a.name).join(", "))}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    s("supplementary-information")
    if part=="supplement" and has(s("supplementary-information")) {
      if has(s("bibliography")) {
        heading(numbering: none)[References]
        render-bib(s("bibliography"), size: 11pt, leading: 4pt, entry-spacing: 4pt, hanging-indent: 11pt)
      } else if has(s("bib_manual")) {
        heading(numbering: none)[References]
        s("bib_manual")
      }
    }
  }
  if part=="toc-graphic" {
    set page(width:8cm,height:4cm,margin:0pt,header:none,footer:none,numbering:none,columns:1)
    show figure: f=>f.body
    set image(width:8cm,height:4cm,fit:"contain")
    align(center+horizon,s("toc-graphic"))
  } else if part=="preview" and has(s("toc-graphic")) {
    pagebreak(weak:true)
    set page(columns:1)
    section("toc-graphic",[Table of contents graphic])
  }
  if part=="toc-text" or (part=="preview" and has(s("toc-text"))) {
    if part=="preview" {pagebreak(weak:true)}
    set page(columns:1)
    section("toc-text",[Table of contents text])
  }
  if part=="cover" or (part=="preview" and has(cover)){
    if part=="preview"{pagebreak(weak:true)}
    set page(columns:1);set text(size:12pt);set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    if has(cover){heading(numbering:none)[Cover letter];cover}
  }
  if part=="justification" or (part=="preview" and has(justification)){
    if part=="preview"{pagebreak(weak:true)}
    set page(columns:1);set text(size:12pt);set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    if has(justification){heading(numbering:none)[Submission justification];justification}
  }
  if part=="revision-response" or (part=="preview" and has(reply)){
    if part=="preview"{pagebreak(weak:true)}
    set page(columns:1);set text(size:12pt);set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    if has(reply){heading(numbering:none)[Response to reviewers];reply}
  }
}
