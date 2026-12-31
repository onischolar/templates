#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(v) = v not in (none,[],[ ],"")
  let review = g("paper_stage",d:"review") == "review"
  let blind = meta.is_blind
  let mode = g("document_part",d:"main")
  let supplement = mode == "supplement"
  let authors = if blind { () } else { meta.authors }
  let body-font = ("Linux Libertine O",) + latin-serif
  let title-font = ("Linux Biolinum O",) + latin-sans
  let title = meta.title
  let running = context if here().page()>1 {
    set text(font:body-font,size:8pt)
    grid(columns:(1fr,1fr),align:(left,right),column-gutter:24pt,
      if calc.odd(here().page()){title}else{g("meeting_line")},
      if calc.odd(here().page()){g("meeting_line")}else if blind{[]}else{authors.map(a=>a.name).join(", ")})
  }
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:54pt,top:82pt,bottom:74pt),columns:2,header:if supplement{none}else{running},header-ascent:15pt,numbering:"1",number-align:bottom+center)
  set columns(gutter:24pt)
  set text(font:body-font,size:9pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(justify:true,first-line-indent:10pt,leading:2pt,spacing:2pt)
  set heading(numbering:"1.1")
  show heading: set text(font:body-font,size:11pt,weight:"bold")
  show heading: set block(above:8pt,below:4pt,sticky:true)
  show heading.where(level:1): it => block(width:100%,sticky:true,{
    if it.numbering!=none { [#counter(heading).display(it.numbering) #h(6pt)] }
    upper(it.body)
  })
  show heading.where(level:3): set text(size:9pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)): set text(size:9pt)
  set figure(gap:4pt)
  set figure.caption(separator:[: ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:9pt,weight:"bold")
  show figure.caption: set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top): set block(sticky:true,below:4pt)
  set table(inset:3pt,align:left+top)
  show table.cell: set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let section(k,title) = if has(s(k)) {
    heading(numbering:none,title)
    s(k)
  }
  let front() = {
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    align(center,text(font:title-font,size:17.2pt,weight:"bold",title))
    if not supplement {
      v(11pt)
      if blind {
        align(center,text(size:12pt,if has(g("submission_id")){[Submission Id #g("submission_id")]}else{[Submission Id]}))
        v(5pt)
        align(center,text(size:10pt)[XYZ, XYZ, XYZ])
      } else {
        for row in authors.chunks(3) {
          grid(columns:row.map(a=>1fr),column-gutter:11pt,..row.map(a=>align(center,{
            text(size:12pt,a.name)
            let u = a.at("affiliation_list",default:()).map(x=>x.name).filter(has).join("; ")
            if has(u) {linebreak();u}
            if has(a.at("location",default:"")) {linebreak();a.location}
            if has(a.at("email",default:"")) {linebreak();link("mailto:"+a.email,a.email)}
          })))
        }
      }
    }
  }
  place(top+left,scope:"parent",float:true,clearance:8pt,block(width:100%,front()))
  set par.line(numbering:if review and not supplement and g("review_lines",d:true) {n=>text(size:6pt,fill:red,str(n))}else{none},number-clearance:15pt,numbering-scope:"document")
  show selector(table).or(figure.caption).or(footnote.entry): set par.line(numbering:none)
  let appendix() = if has(s("appendix")) {
    set heading(numbering:"A.1",supplement:[Appendix])
    counter(heading).update(0)
    s("appendix")
  }
  let refs() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none)[References]
    if has(s("bibliography")) { render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt,hanging-indent:14pt) }
    else { s("bib_manual") }
  }
  if supplement {
    section("supplementary",[Supplementary material])
    refs()
  } else {
    section("abstract",[Abstract])
    if has(g("ccs_concepts")) {heading(numbering:none)[CCS Concepts];g("ccs_concepts")}
    if meta.keywords_list.len()>0 {heading(numbering:none)[Keywords];meta.keywords_list.join(", ")}
    if blind and review {
      heading(numbering:none)[ACM Reference Format:]
      set text(size:8pt)
      [#if has(g("submission_id")){[Submission Id #g("submission_id"). ]}#title.#if has(g("meeting_line")){[ #g("meeting_line").]}]
    } else if not blind and has(g("reference_format")) {heading(numbering:none)[ACM Reference Format:];g("reference_format")}
    if has(g("copyright_notice")) and not blind {
      place(bottom+left,scope:"column",float:true,clearance:4pt,block(width:100%,{
        set text(size:7pt)
        set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
        line(length:36pt,stroke:.4pt)
        g("copyright_notice")
      }))
    }
    s("body")
    section("ai-use",[AI Use])
    if not blind {section("acknowledgements",[Acknowledgments])}
    refs()
    if blind and has(g("anonymous_repository")) {
      [Supplementary material: #link(g("anonymous_repository"),g("anonymous_repository"))]
    }
    if not blind and has(g("repository")) {
      [Supplementary material: #link(g("repository"),g("repository"))]
    }
    appendix()
    if has(s("supplementary")) {
      if mode=="complete" {section("supplementary",[Supplementary material])}
      else {block(width:100%,above:6pt)[Supplementary material is not part of the proceedings. Select Separate supplementary material to export it for OpenReview or your repository.]}
    }
  }
}
