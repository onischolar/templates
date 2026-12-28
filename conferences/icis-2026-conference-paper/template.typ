#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
  let blind = meta.is_blind
  let authors = if blind { () } else { meta.authors.filter(a => a.name != "") }
  let identity(a, k) = a.at(k, default: "")
  let title-short = meta.at("short_title", default: "")
  let submission = meta.at("submission_type", default: "Completed Research Paper")
  let anonymous-types = ("Completed Research Paper", "Short Paper", "Teaching Case", "Full Paper", "Emergent Research Forum Paper")
  let conference = meta.at("conference",default:"icis-2026")
  let stage = meta.at("submission_stage",default:"camera-ready")
  let custom-footer = meta.at("conference_footer",default:"")
  let footer-text = if custom-footer!="" {text(custom-footer)} else if conference=="custom" {[]} else if conference=="pacis-2027" {
    [Pacific-Asia Conference on Information Systems, Auckland 2027]
  } else if conference=="amcis-2026" {
    [Thirty-second Americas Conference on Information Systems, Reno, 2026]
  } else {
    [Forty-Seventh International Conference on Information Systems, Lisbon, Portugal 2026]
  }
  let lead = 3.4pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set text(font: ("Georgia",)+latin-serif, size: 10pt, lang: meta.lang_code, top-edge: 0.8em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: 0pt, leading: lead, spacing: lead + 6pt)
  set page(paper: "us-letter", margin: 1in, header-ascent: 27pt, footer-descent: 27pt,
    header: if title-short != "" { align(right, text(size: 9pt, style: "italic", title-short)) } else { none },
    footer: context {
      set text(size: 9pt, style: "italic")
      set par(first-line-indent: 0pt)
      grid(columns: (1fr, auto, 1fr), [], footer-text,
        align(right, text(weight: "bold", style: "normal", counter(page).display("1"))))
    })

  if stage=="online-abstract" {
    set page(header:none,footer:none)
    if slots.at("abstract",default:none) not in (none,[],[ ]) {slots.abstract}
    if meta.keywords_list.len()>0 {parbreak();[Keywords: #meta.keywords_list.join(", ")]}
    return
  }
  {
    set par(justify: false, first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
    align(center, {
      block(sticky: true, below: 8pt, text(size: 20pt, weight: "bold", meta.title))
      if submission in anonymous-types { block(below: 12pt, text(size: 10pt, submission)) }
    })
  }

  if authors.len() > 0 {
    let units = ()
    for a in authors {
      let aff = a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.at("name",default:"")}}).filter(x=>x!="").dedup().join("\n")
      let address = identity(a, "address")
      let last = units.at(-1, default: none)
      if last != none and aff not in (none, "") and aff == last.aff and address == last.address {
        let idx = units.len() - 1
        units.at(idx).names.push(a.name)
        let mail = identity(a, "email")
        if mail != "" and mail not in units.at(idx).emails { units.at(idx).emails.push(mail) }
      } else {
        let mail = identity(a, "email")
        units.push((aff: aff, address: address, names: (a.name,), emails: if mail == "" { () } else { (mail,) }))
      }
    }
    let cell(u) = align(center, block(width: 100%, {
      set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
      set text(size: 13pt)
      for n in u.names { block(text(weight: "bold", n)) }
      if u.aff not in (none, "") { block(u.aff) }
      if u.address != "" { block(u.address) }
      for e in u.emails { block(e) }
    }))
    for pair in units.chunks(2) {
      block(width: 100%, breakable: false, below: 9pt,
        if pair.len() == 1 { align(center, block(width: 68%, cell(pair.first()))) }
        else { grid(columns: (1fr, 1fr), column-gutter: 12pt, ..pair.map(cell)) })
    }
  }
  if stage=="camera-ready" and ("abstract" in slots or meta.keywords_list.len() > 0) {
    if "abstract" in slots {
      block(width: 100%, below: 10pt, above: 10pt, sticky: true, align(center, text(size: 13pt, weight: "bold")[Abstract]))
      pad(x: 0.5in, block(width: 100%, {
        set text(size: 10pt, style: "italic")
        set par(first-line-indent: 0pt, justify: true, leading: lead, spacing: lead + 10pt)
        slots.abstract
      }))
    }
    if meta.keywords_list.len() > 0 {
      pad(x: 0.5in, block(above: 10pt, width: 100%, {
        set text(size: 10pt)
        set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: lead)
        [#strong[Keywords:] #meta.keywords_list.join(", ")]
      }))
    }
  }

  if stage=="initial" and (slots.at("abstract",default:none) not in (none,[],[ ]) or meta.keywords_list.len()>0) {
    block(width:100%,above:6pt,below:6pt,text(style:"italic",if meta.lang_code=="zh" {
      if meta.at("lang",default:"") in ("zh-TW","zh-HK","zh-Hant") {[初次投稿的摘要與關鍵詞須在 PCS 另填。選擇「線上摘要及關鍵詞」可查看及匯出。]}else{[初次投稿的摘要与关键词须在 PCS 另填。选择「在线摘要及关键词」可查看及导出。]}
    }else{[The abstract and keywords are submitted in PCS rather than in the initial paper. Choose Online abstract and keywords to view or export them.]}))
  }

  set heading(numbering: none)
  show heading: set text(size: 10pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
  show heading: set block(above: 10pt, below: 10pt)
  show heading.where(level: 1): set text(size: 13pt)
  show heading.where(level: 2): set text(size: 11pt, style: "italic")
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: table): it => {
    set figure.caption(position: bottom)
    it
  }
  set figure.caption(separator: [. ])
  show figure.caption: set align(center)
  show figure.caption: set text(size: 10pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: lead)
  show table: set text(size: 10pt)
  show footnote.entry: set text(size: 9pt)

  if "introduction" in slots { let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if not intro-titled{heading[Introduction]}; slots.introduction }
  slots.body
  if "conclusion" in slots { 
    let section-content = slots.conclusion
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading[Conclusion] }; section-content
  }
  if not blind and ("acknowledgements" in slots or "funding" in slots) {
    heading[Acknowledgements]
    if "acknowledgements" in slots { slots.acknowledgements }
    if "funding" in slots { slots.funding }
  }
  if slots.at("bibliography",default:none) not in (none,[]) or slots.at("bib_manual",default:none) not in (none,[]) {
    heading[References]
    if slots.at("bibliography",default:none) not in (none,[]) {render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:lead,hanging-indent:18pt)}
    else {slots.bib_manual}
  }
  if "appendix" in slots {
    counter(heading).update(0)
    let doc=slots.appendix
    let nodes=doc.at("children",default:(doc,))
    let has-head=nodes.any(n=>n.func()==heading and n.depth==1)
    set heading(numbering:(..n)=>numbering("A.1",..n),supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,above:10pt,below:10pt,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first())#if h.body!=[] and h.body!=[Appendix]{[: #h.body]}]))
    if not has-head {heading(level:1)[Appendix]}
    doc
  }
}
