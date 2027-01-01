#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let filtered=slots
    for k in ("author-contributions","competing-interests","data-availability","funding","ai-declaration","ai-research"){filtered.insert(k,slots.at(k+"-blind",default:none))}
    filtered
  } else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:[])
  let has(x) = x not in (none,"",[],(),[ ])
  let title = meta.at("title",default:"")
  let journal = "Nanoscale Horizons"
  let part = meta.at("document_part",default:"main")
  let article-type=meta.at("article_type",default:"Full Paper")
  let single = meta.at("column_layout",default:"article")=="review"
  let authors = if meta.is_blind {()} else {meta.authors}
  let units(a) = a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let addresses = authors.map(units).flatten().dedup(key:u=>u.name)
  let marks(a) = units(a).map(u=>numbering("a",addresses.position(v=>v.name==u.name)+1)).join(",")
  let contacts = authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
  let author-notes=authors.filter(a=>has(a.at("note",default:"")) or has(a.at("present_address",default:"")))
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
  set page(paper:"a4",margin:(x:42.55pt,top:50.45pt,bottom:87.9pt),columns:if single{1}else{2},
    footer:context {
      let page-no = counter(page).get().first()
      set text(font:("Calibri",)+latin-sans,size:7pt)
      set par(first-line-indent:0pt)
      if calc.odd(page-no) {align(right,[#if has(journal) [#journal #h(3pt) | #h(3pt)] #page-no])}
      else {align(left,[#page-no #if has(journal) [#h(3pt) | #h(3pt) #journal]])}
    })
  set columns(gutter:11.35pt)
  set text(font:("Calibri",)+latin-sans,size:if single{12pt}else{9pt},lang:"en",top-edge:.8em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:if single{8pt}else{4.8pt},spacing:if single{8pt}else{4.8pt},justify: not single)
  set heading(numbering:none)
  show heading: set text(font:("Calibri",)+latin-sans,size:if single{12pt}else{9pt},weight:"bold")
  show heading: set par(first-line-indent:0pt,justify:false,leading:4pt)
  show heading: set block(above:if single{14pt}else{20pt},below:4pt,sticky:true)
  show heading.where(level:1): set text(size:if single{14pt}else{12pt},weight:"bold")
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): set text(style:"italic",weight:"regular",size:if single{11pt}else{9pt})
  show heading.where(level:5): set text(size:if single{10pt}else{8.5pt},weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:h(.45em))
  show figure.caption: set text(font:("Calibri",)+latin-sans,size:if single{10pt}else{8pt})
  show figure.caption: set par(first-line-indent:0pt,justify:false,leading:4pt)
  show figure.caption.where(position:top): set block(sticky:true)
  set table(inset:(x:3pt,y:3pt))
  show table: set text(font:("Calibri",)+latin-sans,size:if single{10pt}else{8pt})
  show table.cell: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let symbols = ("†","‡","§","¶","║")
  let symbol-number(n)=symbols.at(calc.rem(n - 1,symbols.len())) * (calc.floor((n - 1)/symbols.len()) + 1)
  let note-mark(a)=symbol-number(author-notes.position(v=>v==a)+1)
  set footnote(numbering:symbol-number)
  show footnote.entry: set text(size:if single{9pt}else{7pt})
  show footnote.entry: set par(first-line-indent:0pt,leading:3pt)
  set math.equation(numbering:"(1)")

  let front = block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    if has(journal) {text(font:("Calibri",)+latin-sans,weight:"bold",size:23.8pt,journal);v(5pt)}
    if has(article-type) {
      block(width:100%,fill:rgb("8fa0b0"),inset:(x:12pt,y:9pt),text(font:("Calibri",)+latin-sans,fill:white,size:11pt,upper(article-type)))
    } else {v(9pt)}
    pad(left:if single{0pt}else{110.6pt},{
      block(width:100%,sticky:authors.len()>0,below:12pt,text(font:("Calibri",)+latin-sans,weight:"bold",size:if single{18pt}else{14.5pt},title))
      if authors.len()>0 {
        text(font:("Calibri",)+latin-sans,size:if single{12pt}else{10pt},authors.map(a=>[
          #a.name#if has(marks(a)) {super(marks(a))}#if a.at("corresponding",default:false){super("*")}#if a in author-notes {super(note-mark(a))}
        ]).join([, ],last:[ and ]))
      }
      if has(s("abstract")) {
        show footnote: f => [(#f.body)]
        v(14pt)
        set text(size:if single{11pt}else if article-type=="Communication"{9pt}else{8pt})
        s("abstract")
      }
      if meta.keywords_list.len()>0 {block(width:100%,above:5pt,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    })
    v(12pt)
  })
  let main() = {
    if single {front} else {
      context {
        if measure(front,width:510.2pt).height < 460pt {
          place(top,scope:"parent",float:true,clearance:0pt,front)
        } else {set page(columns:1);front}
      }
    }
    if addresses.len()>0 or contacts.len()>0 or author-notes.len()>0 {
      let address-block=block(width:if single{100%}else{249.4pt},{
        set text(size:if single{10pt}else{7pt},style:"italic")
        set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
        line(length:100%,stroke:.3pt)
        for (i,u) in addresses.enumerate(){[#super(numbering("a",i+1)) #u.name];parbreak()}
        for a in contacts {[#super("*") #a.name; E-mail: #link("mailto:"+a.email,a.email)];parbreak()}
        for a in author-notes {[#super(note-mark(a)) #a.name: #a.at("note",default:"")#if has(a.at("present_address",default:"")){[ Present address: #a.present_address]}];parbreak()}
      })
      if single {address-block} else {place(bottom+left,scope:"parent",float:true,clearance:8pt,address-block)}
    }
    counter(footnote).update(author-notes.len())
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","experimental","experimental section","materials and methods","experimental methods","methodology"))
    let ai-method()=if has(s("ai-research")){heading(level:2,numbering:none,[Use of AI in research]);s("ai-research")}
    if method!=none and has(s("ai-research")){
      let next=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1)
      let stop=if next==none{nodes.len()}else{method+1+next}
      nodes.slice(0,stop).join();ai-method();nodes.slice(stop).join()
    }else{nodes.join();if has(s("ai-research")){heading(numbering:none,[Methods]);ai-method()}}
    if has(s("appendix")) {
      let ap=s("appendix")
      let pieces=if ap.has("children"){ap.children}else{(ap,)}
      let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,starts.len())){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{starts.at(i)}
        let stop=starts.at(i+1,default:pieces.len())
        counter(heading).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:20pt,below:4pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
          show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          if starts.len()==0{heading(level:1,[Appendix])}
          pieces.slice(start,stop).join()
        }
      }
    }
    section("author-contributions",[Author contributions])
    if has(s("competing-interests")) or not meta.is_blind {heading(numbering:none,[Conflicts of interest]);s("competing-interests")}
    if has(s("data-availability")) or not meta.is_blind {heading(numbering:none,[Data availability]);s("data-availability")}
    if (not meta.is_blind and has(s("acknowledgements"))) or has(s("funding")) or has(s("ai-declaration")){
      heading(numbering:none,[Acknowledgements])
      if not meta.is_blind and has(s("acknowledgements")){s("acknowledgements")}
      if has(s("funding")){parbreak();s("funding")}
      if has(s("ai-declaration")){parbreak();s("ai-declaration")}
    }
    references()
  }
  
  if part=="main" or part=="preview" {main()}
  if part == "main" {
    if has(s("research-breakthrough")){block([The Research Breakthrough Statement is supplied separately.])}
    if not meta.is_blind and has(s("cover-letter")){block([The cover letter is supplied separately.])}
    if not meta.is_blind and has(s("reviewer-response")){block([The response to reviewers is supplied separately.])}
    if has(s("supplementary-information")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supplementary information is supplied separately.]))
    }
    if has(s("toc-graphic")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [The table of contents graphic is supplied separately with the revision.]))
    }
    if has(s("toc-text")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [The table of contents text is supplied separately with the revision.]))
    }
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
  if part=="breakthrough" or (part=="preview" and has(s("research-breakthrough"))){
    if part=="preview"{pagebreak(weak:true)}
    set page(columns:1);set text(size:12pt);set par(justify:false,leading:7pt)
    section("research-breakthrough",[Research Breakthrough Statement])
  }
  if not meta.is_blind and (part in ("cover-letter","response") or (part=="preview" and (has(s("cover-letter")) or has(s("reviewer-response"))))){
    if part=="preview"{pagebreak(weak:true)}
    set page(columns:1);set text(size:12pt);set par(justify:false,leading:7pt)
    if part in ("cover-letter","preview") and has(s("cover-letter")){section("cover-letter",[Cover letter])}
    if part in ("response","preview") and has(s("reviewer-response")){section("reviewer-response",[Response to reviewers])}
  }
}
