#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: (none, "(Continued)", "(Continued)"), repeat-caption: true, table-align: left)
  show: oni-figures
  let m(k, default: "") = { let x = meta.at(k, default: default); if x == none { default } else { x } }
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, [], [ ], "")
  let blind = m("is_blind", default: false)
  let phd = m("degree_kind", default: "masters") == "doctoral"
  let names = if blind { "" } else { m("authors", default: ()).map(a => a.at("name", default: "")).filter(has).join(", ") }
  let title = m("title")
  let arabic-title = m("title_ar")
  let degree = m("degree")
  let college = m("college")
  let programme = m("programme")
  let date = m("submission_date")
  let supervisor = if blind { "" } else { m("supervisor") }
  let student-id = if blind { "" } else { m("student_id") }
  let lead = 15.6pt
  let arabic(body, size: 14pt, bold: false) = {
    set text(font: ("Noto Naskh Arabic",) + latin-serif, lang: "ar", dir: rtl, size: size, weight: if bold { "bold" } else { "regular" })
    body
  }
  let flip() = pagebreak(weak: true)
  let single(body) = { set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false); body }
  let centered(body, size: 12pt, bold: false) = block(width: 100%, align(center, single(text(size: size, weight: if bold { "bold" } else { "regular" }, body))))
  let heading-main(body, size: if phd {14pt} else {18pt}) = block(width: 100%, sticky: true, above: 0pt, below: lead, centered(body, size: size, bold: true))
  let logo(place: center) = align(place, image("logo.jpg", width: 47mm, alt: "Sohar University"))
  set document(title: title, author: if blind { () } else { m("authors", default: ()).map(a => a.name) })
  set text(font: ("Times New Roman",) + latin-serif, lang: "en", region: "GB", size: 12pt, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: (left: if phd {40mm} else {35mm}, right: 25mm, top: 25mm, bottom: if phd {30mm} else {25mm}), numbering: none, header: none, footer: none)
  set par(first-line-indent: 36pt, leading: lead, spacing: lead, justify: phd)
  set heading(numbering: none)
  let pretitle(t) = heading(outlined: true, numbering: none, t)
  let role = if phd { "A Thesis" } else { "A Dissertation" }
  let binding = m("cover_language", default: "english") == "arabic" and has(arabic-title)
  let cover(outer: false) = {
    logo(place: if phd and outer {center} else {right})
    v(1fr)
    if outer and binding { align(center, arabic(arabic-title, size: 16pt, bold: true)) } else { centered(upper(title), size: if phd {20pt} else {16pt}, bold: true) }
    v(1fr)
    if has(names) { centered(if outer and binding and has(m("author_ar")) { arabic(m("author_ar"), size:16pt,bold:true) } else { names }, size: 14pt, bold: true) }
    v(1fr)
    if has(degree) {
      centered([#role submitted in partial fulfilment of the requirements for the award of the degree], size: 14pt)
      centered(degree, size: 14pt, bold: true)
    }
    if has(programme) { centered(programme, size: 14pt) }
    if has(supervisor) { v(.75fr); centered([Supervisor: #supervisor], size: 14pt) }
    v(1fr)
    if has(college) { centered(college, size: 14pt, bold: true) }
    centered(if outer {[Sohar University ©]}else{[Sohar University]}, size: 14pt, bold: true)
    centered([Sultanate of Oman], size: 14pt)
    if has(date) { v(.45fr); centered(date, size: 14pt) }
  }
  cover(outer: true)
  if phd { flip(); cover() }
  let has-body = has(s("body")) or has(s("abstract")) or has(s("abstract-ar"))
  if has-body or (not blind and (has(s("declaration")) or has(s("authorization")) or has(s("dedication")) or has(s("acknowledgements")) or has(s("supervision")) or has(s("approval")) or has(supervisor))) {
    flip()
    set page(numbering: "i", number-align: if phd {center+bottom} else {right+top}, footer: if phd {context align(center, counter(page).display("i"))} else {none}, header: if phd {none} else {context align(right, counter(page).display("i"))})
    counter(page).update(if phd { 3 } else { 2 })
    let front(t, body, top:0pt, size:if phd{14pt}else{18pt}) = if has(body) {
      if top>0pt {v(top)}
      {show heading: it => heading-main(it.body, size:size); pretitle(t)}
      body
      flip()
    }
    let signed(name, label) = if has(name) {
      block(width:100%, above:3pt, below:3pt, single(grid(columns:(1fr,54mm), align:left+top, column-gutter:7pt,
        [#if label!=""{[#label: ]}#name],
        [Signature: #box(width:30mm,line(length:30mm,stroke:.4pt))],
      )))
    }
    let members(k) = m(k).split("\n").map(str.trim).filter(has)
    let supervision = {
      logo(place: right)
      if has(title) { centered(title, size: 14pt, bold: true) }
      if has(names) { centered(names, size: 14pt) }
      if has(student-id) { centered([Student ID: #student-id]) }
      if has(programme) { centered(programme) }
      if has(supervisor) { signed(supervisor, "Principal Supervisor") }
      for member in members("supervisor_details") { signed(member, "") }
      if has(s("supervision")) { s("supervision") }
    }
    let defence(with-logo:true) = {
      if with-logo {logo(place: right)}
      for member in members("defense_members") { signed(member, "") }
      if has(s("defense-committee")) { s("defense-committee") }
    }
    let approval = {
      logo(place: right)
      if has(names) { centered(names) }
      if has(title) { centered(title, size:14pt, bold: true) }
      if has(m("approval_date")) { centered([Date of approval: #m("approval_date")]) }
      signed(m("dean_pg"), "Dean of Postgraduate Studies")
      signed(m("dean_college"), "Dean of the Faculty")
      if has(s("approval")) { s("approval") }
    }
    if not blind {
      if not phd and has(s("declaration")) {block(width:100%,above:6pt,below:6pt,[The declaration is included in the doctoral thesis format. Select PhD in the degree settings.])}
      if phd {
        front([Declaration], s("declaration"))
        front([Authorization], s("authorization"))
      } else if has(supervisor) or has(s("supervision")) or has(s("approval")) or has(m("defense_members")) {
        front([Supervisory and Examination Committee], {supervision; if has(m("defense_members")) or has(s("defense-committee")) { defence(with-logo:false) }; if has(s("approval")) { s("approval") }})
      }
      if has(s("dedication")) {
        if phd {front([Dedication],centered(s("dedication"),size:16pt,bold:true))}
        else {v(1fr);{show heading: it=>heading-main(it.body,size:18pt);pretitle([Dedication])};centered(s("dedication"),size:16pt,bold:true);v(1fr);flip()}
      }
      front(if phd {[Acknowledgements]}else{[Acknowledgement]}, if has(s("acknowledgements")) {text(size:if phd{12pt}else{14pt},s("acknowledgements"))}else{none},top:if phd{0pt}else{25mm})
      if phd {
        if has(supervisor) or has(s("supervision")) or has(m("supervisor_details")) { front([Supervisory Committee], supervision) }
        if has(m("defense_members")) or has(s("defense-committee")) { front([Thesis Defence Committee], defence()) }
        if has(s("approval")) or has(m("approval_date")) or has(m("dean_pg")) or has(m("dean_college")) { front([Thesis Approval], approval) }
      }
    }
    let abstracts() = {
      if has(s("abstract-ar")) {
        if has(arabic-title) { align(center, arabic(arabic-title, size:if phd{16pt}else{18pt},bold:true)) }
        {show heading: _=>align(center,arabic([الملخص],size:if phd{16pt}else{18pt},bold:true));pretitle([Arabic Abstract])}
        if not blind and has(m("author_ar")) {align(center,arabic(m("author_ar")))}
        if not blind and not phd and has(m("supervisor_ar")) {align(center,arabic(m("supervisor_ar")))}
        {set par(first-line-indent:0pt, justify:false, leading:10pt,spacing:10pt); arabic(s("abstract-ar"))}
        if has(m("keywords_ar")) {align(right,arabic([الكلمات المفتاحية: #m("keywords_ar")]))}
        flip()
      }
      if has(s("abstract")) {
        if phd {centered(title,size:16pt,bold:true);if has(names){centered(names)}}
        {show heading: it=>heading-main(it.body,size:if phd{16pt}else{18pt});pretitle([Abstract])}
        {set par(first-line-indent:0pt,justify:false);text(size:if phd{12pt}else{14pt},s("abstract"))}
        if m("keywords_list",default:()).len()>0 { [#strong[Key Words:] #m("keywords_list",default:()).join("; ")] }
        flip()
      }
    }
    let app-flag = state("sohar-appendix", false)
    let lists() = context {
      let heads = query(heading.where(outlined:true))
      if heads.len()>0 {
        heading-main([Table of Contents])
        {set text(size:14pt); show outline.entry.where(level:1): set text(weight:"bold");outline(title:none,target:heading.where(outlined:true),depth:5,indent:16pt)}
        flip()
      }
      for (kind,label) in ((table,[List of Tables]),(image,[List of Figures])) {
        let figs=query(figure.where(kind:kind,outlined:true)).filter(f=>f.caption!=none)
        if figs.len()>0 {
          {show heading: it=>heading-main(it.body);pretitle(label)}
          if phd {
            let rows=figs.map(f=>{
              let loc=f.location()
              let n=f.counter.at(loc).first()
              let label=if app-flag.at(loc){numbering("A.1",calc.max(1,counter("sohar-appendix-index").at(loc).first()),n)}else{numbering("1.1",calc.max(1,counter("sohar-chapter").at(loc).first()),n)}
              (link(loc,label),link(loc,f.caption.body),link(loc,str(counter(page).at(loc).first())))
            })
            table(columns:(20mm,1fr,16mm),align:left+top,stroke:.5pt,inset:5pt,table.header([No.],[Title],[Page]),..rows.flatten())
          } else {set text(size:14pt);outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)}
          flip()
        }
      }
      let apps=heads.filter(h=>app-flag.at(h.location()) and h.level==1)
      if apps.len()>0 {
        {show heading: it=>heading-main(it.body);pretitle([List of Appendices])}
        for entry in apps { block(width:100%,[ #link(entry.location(),entry.body) #h(1fr) #counter(page).at(entry.location()).first() ]) }
        flip()
      }
    }
    if phd {abstracts();lists()} else {lists();abstracts()}
    front([List of Symbols and Abbreviations],s("abbreviations"))
    if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
      set page(numbering:"1",number-align:if phd{center+bottom}else{right+top},footer:if phd{context align(center,counter(page).display("1"))}else{none},header:if phd{none}else{context align(right,counter(page).display("1"))})
      counter(page).update(1)
      counter(heading).update(0)
      let current = counter("sohar-chapter")
      let numbered(kind) = n => {let chapter=current.get().first();numbering("1.1",calc.max(1,chapter),n)}
      let root(e) = e.func()==heading and e.at("depth",default:e.at("level",default:1))==1
      let seq(c) = if c.has("children") {c.children.map(seq).flatten()} else {(c,)}
      let fnum = n => numbering("1.1",calc.max(1,current.get().first()),n)
      set figure(numbering:fnum,gap:lead)
      set math.equation(numbering:n=>[(#fnum(n))])
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption: c => block(width:100%,sticky:c.kind==table,above:0pt,below:4pt,align(if c.kind==table{left}else{center},{set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false); [#c.supplement #if c.numbering!=none{numbering(c.numbering,..c.counter.get())}]; linebreak(); emph(c.body)}))
      show table.cell: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      set table(align:left+top)
      show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(above:lead,below:lead,sticky:true)
      show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      show heading.where(level:1): it=>{flip();align(center,text(size:if phd{14pt}else{12pt},weight:"bold",it.body))}
      show heading.where(level:2): it=>strong(it.body)
      show heading.where(level:3): it=>strong(emph(it.body))
      show heading.where(level:4): it=>strong[#it.body. ]
      show heading.where(level:5): it=>strong(emph([#it.body. ]))
      for e in seq(oni-run-in-headings(if has(s("body")){s("body")}else{[]})) {
        if root(e) {current.step();counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)}
        e
      }
      if has(s("bibliography")) {
        flip(); heading(numbering:none,[References]);render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:36pt)
      }
      if has(s("appendix")) {
        app-flag.update(true)
        let ix=0
        let appendix-index=counter("sohar-appendix-index")
        appendix-index.update(0)
        let set-appendix-number(n) = numbering("A.1",calc.max(1,appendix-index.get().first()),n)
        set figure(numbering:set-appendix-number)
        set math.equation(numbering:n=>[(#set-appendix-number(n))])
        let appendix-nodes=seq(oni-run-in-headings(s("appendix")))
        if not appendix-nodes.any(root) {appendix-index.step();heading(numbering:none,[Appendix A])}
        for e in appendix-nodes {
          if root(e) {
            ix+=1;appendix-index.step();counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
            let h=heading(level:1,numbering:none,[Appendix #numbering("A",ix): #e.body]);let target=e.at("label",default:none);if target==none{h}else{[#h#target]}
          } else {e}
        }
      }
    }
  }
}
