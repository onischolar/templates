#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let local-notice(en,zh,tw)=block(width:100%,above:6pt,text(style:"italic",if meta.at("lang",default:"en-US") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.at("lang_code",default:"en")=="zh"{zh}else{en}))
  show: oni-academic-defaults
  show: oni-figures
  let mode = meta.at("submission_mode",default:"springer")
  let seq = mode == "recomb-seq"
  let aied = mode in ("aied-review","aied-final")
  let pam = mode == "pam"
  let recomb = mode in ("recomb", "recomb-seq")
  let seq-track = meta.at("recomb_seq_track", default: "proceedings")
  let title = if seq and meta.title not in (none,"") {
    let clean = if meta.title.ends-with(" [Overlay]") {meta.title.slice(0,meta.title.len() - " [Overlay]".len())}
      else if meta.title.ends-with(" [Proceedings]") {meta.title.slice(0,meta.title.len() - " [Proceedings]".len())}
      else {meta.title}
    clean + (if seq-track == "overlay" { " [Overlay]" } else { " [Proceedings]" })
  } else {meta.title}
  let cover-mode = meta.at("recomb_cover",default:"default")
  let recomb-cover = recomb and (cover-mode == "yes" or (cover-mode == "default" and seq and seq-track != "overlay"))
  let small-size = if recomb {10pt} else {9pt}
  let miccai = mode == "miccai-review"
  let etaps = mode == "etaps"
  let vmcai=mode in ("vmcai-review","vmcai-named")
  let anonymous = meta.is_blind
  let output = meta.at("document_part",default:"proof")
  let authors = if anonymous { () } else { meta.authors }
  let aff(a) = a.affiliation_list.map(u => if u.at("name_en", default: "") != "" { u.name_en } else { u.name }).filter(x => x != "").dedup()
  let units = authors.map(aff).flatten().dedup()
  let emails = authors.filter(a => a.at("email", default: "") != "")
  let author(a) = {
    let ids = aff(a).map(x => str(units.position(y => y == x) + 1))
    let mark = if a.at("corresponding", default: false) { "*" } else { "" }
    [#a.name#if (ids.len() > 0 and units.len() > 1) or mark != "" { super(ids.join(",") + mark) }#if a.at("orcid", default: "") != "" { super("[" + a.orcid + "]") }]
  }
  let letter = miccai or mode == "recomb" or meta.at("paper", default: "a4") == "us-letter"
  set document(title: if meta.title in ("",none) { "Conference manuscript" } else { title }, author: authors.map(a => a.name))
  set page(paper: if letter { "us-letter" } else { "a4" }, margin: if recomb {1in} else if letter { (left: 134.8pt, right: 131.4pt, top: 114pt, bottom: 130pt) } else { (x: 124.7pt, y: 147.4pt) }, numbering: none)
  set text(font: ("Times New Roman",) + latin-serif, size: 10pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set text(overhang:false) if recomb
  set par(first-line-indent: (amount: 11.35pt, all: false), leading: 2pt, spacing: 2pt, justify: true)
  set heading(numbering: "1.1")
  show heading: set text(size: 10pt, weight: "bold")
  show heading.where(level: 1).or(heading.where(level: 2)): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 2): set block(above: 18pt, below: 8pt, sticky: true)
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 1): set block(above: 18pt, below: 12pt, sticky: true)
  show heading.where(level: 1).or(heading.where(level: 2)): hdr => context {
    block(width: 100%, sticky: true, if hdr.numbering == none { hdr.body } else { grid(columns: (28.35pt, 1fr), numbering(hdr.numbering, ..counter(heading).at(hdr.location())), hdr.body) })
  }
  show heading.where(level: 3).or(heading.where(level: 4)).or(heading.where(level: 5)).or(heading.where(level: 6)): set heading(numbering: none)
  show heading.where(level: 3): hdr => {
    [#text(size: 10pt, weight: "bold", hdr.body) #h(3pt)]
  }
  show heading.where(level: 4).or(heading.where(level: 5)).or(heading.where(level: 6)): hdr => {
    [#text(size: 10pt, weight: "regular", style: "italic", hdr.body) #h(3pt)]
  }
  set table(align: left + top, inset: (x: 2pt, y: 3pt))
  show table.cell: set text(size: small-size)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  set figure(gap: 6pt)
  show figure: set block(above: 12pt, below: 12pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: small-size)
  show figure.caption: c => context {
    let number = if c.numbering == none { [] } else { strong[#c.supplement #c.counter.display(c.numbering).] }
    let caption = [#number #c.body]
    block(width: 100%, sticky: c.kind == table, {
      set par(leading: 2pt, spacing: 2pt, justify: true, first-line-indent: 0pt)
      if measure(caption).width <= (if recomb { if letter {468pt} else {451pt} } else {345pt}) { align(center, caption) } else { caption }
    })
  }
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: small-size)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  let recomb-appendix() = {
    if slots.at("appendix",default:none) not in (none,[],[ ]) {
      counter(heading).update(0)
      set heading(numbering:if mode=="fm"{n=>[Appendix #n]}else{"A.1"},supplement:[Appendix])
      if mode=="fm" {
        show heading.where(level:1): hdr=>context block(width:100%,sticky:true,[#numbering(hdr.numbering,..counter(heading).at(hdr.location())) #hdr.body])
        oni-run-in-headings(slots.appendix,levels:(3,4,5,6))
      }else{oni-run-in-headings(slots.appendix,levels:(3,4,5,6))}
    }
  }
  let print-refs() = {
    if slots.at("bib_manual",default:none) not in (none,[],[ ]) or slots.bibliography != none {
      heading(numbering:none)[References]
      if slots.bibliography != none {render-bib(slots.bibliography,size:small-size,leading:2pt,entry-spacing:2pt)}
      else{slots.bib_manual}
    }
  }
  if output != "supplement" {
  block(width: 100%, sticky: true, {
    set text(size: 14pt, weight: "bold")
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    align(center, title)
  })
  if miccai {
    v(18pt)
    let pid=meta.at("paper_id",default:"")
    block(width: 100%, align(center, [Paper ID: #if pid==""{"XXXX"}else{pid}]))
    v(10pt)
    block(width: 100%, {
      set text(size: small-size)
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
      if anonymous{align(center, [Anonymized Authors#linebreak()#text("email@anonymized.com")])}
      else if authors.len()>0{align(center,authors.map(a=>a.name).join(", "));if units.len()>0{linebreak();align(center,units.join(linebreak()))};if emails.len()>0{linebreak();align(center,emails.map(a=>a.email).join(", "))}}
    })
  } else if mode=="icann" and anonymous {
    v(24pt);align(center,[Anonymous submission])
  } else if authors.len() > 0 {
    v(24pt)
    block(width: 100%, {
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
      align(center, authors.map(author).join([, ], last: [ and ]))
      if units.len() > 0 {
        v(10pt)
        set text(size: small-size)
        align(center, units.enumerate().map(((i, u)) => [#if units.len() > 1 { super(str(i + 1)); h(2pt) }#u]).join(linebreak()))
      }
      if emails.len() > 0 {
        v(3pt)
        set text(size: small-size)
        align(center, emails.map(a => [#if a.at("corresponding", default: false) { super("*") }#a.email]).join([; ]))
      }
    })
  }
  for a in authors {let details=("address","present_address","note").map(k=>a.at(k,default:"")).filter(v=>v not in ("",none));if details.len()>0{align(center,text(size:small-size,[#a.name: #details.join("; ")]))}}
  if miccai or "abstract" in slots or meta.keywords.len() > 0 {
    v(26pt)
    pad(x: 28.35pt, {
      set text(size: small-size)
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: true)
      if miccai or "abstract" in slots { [*Abstract.* #slots.at("abstract",default:[])] }
      if miccai or meta.keywords.len() > 0 {
        v(11pt)
        [*Keywords:* #if letter { meta.keywords.replace(", ", " · ") } else { meta.keywords }]
      }
    })
    v(10pt)
  }
  let run-in(body) = {
    let separated = {
      let parts = body.at("children", default: (body,))
      for (i, part) in parts.enumerate() {
        if part.func() == heading and part.at("depth", default: part.at("level", default: 1)) in (3, 4, 5, 6) {
          v(10pt, weak: true)
          let next = parts.slice(i + 1).find(x => x.func() not in (parbreak, [ ].func(), (context none).func()))
          if next != none and next.func() == heading {
            block(width: 100%, sticky: true, part)
          } else { part }
        } else { part }
      }
    }
    oni-run-in-headings(separated, levels: (3, 4, 5, 6))
  }
  if recomb-cover {pagebreak(weak:true)}
  run-in(slots.body)
  if miccai and slots.at("data-use-declaration",default:[])!=[] {
    heading(numbering:none)[Data Use Declaration]
    slots.data-use-declaration
  }
  if not miccai and slots.at("data-use-declaration",default:none) not in (none,[],[ ],"") {
    local-notice("Data Use Declaration belongs to the MICCAI review format. Select “MICCAI 2027 review” to export it.","数据使用声明用于 MICCAI 审稿，请选择“MICCAI 2027 匿名稿”导出。","資料使用聲明用於 MICCAI 審稿，請選擇「MICCAI 2027 匿名稿」匯出。")
  }
  let general-appendix() = {
  if "appendix" in slots {
    if mode=="dimva" and meta.is_blind{pagebreak(weak:true)}
    let chapters = slots.appendix.at("children", default: (slots.appendix,)).filter(x => x.func() == heading and x.at("depth", default: x.at("level", default: 1)) == 1)
    if chapters.len() > 1 {
      counter(heading).update(0)
      set heading(numbering: if mode in ("ecir-review","iswc-review","icann") {n=>[Appendix #numbering("A",n)]} else {n => [Appendix #n]})
      show heading.where(level: 1): hdr => context {
        block(width: 100%, sticky: true, [#numbering(hdr.numbering, ..counter(heading).at(hdr.location())) #hdr.body])
      }
      show heading.where(level: 2): set heading(numbering: none)
      run-in(slots.appendix)
    } else {
      heading(numbering: none)[Appendix]
      set heading(numbering: none)
      show heading.where(level: 1): set text(size: 10pt)
      run-in(slots.appendix)
    }
  }
  }
  if (mode=="eswc") {general-appendix()}
  if mode=="eswc" {block(width:100%,above:9pt,[#emph[Supplemental Material Statement:] #slots.at("supplemental-statement",default:[])])}
  let pam-ai=if pam{(slots.at(if meta.is_blind {"ai-disclosure-blind"} else {"ai-disclosure"},default:[]),if meta.is_blind {[]} else {slots.at("ai-use",default:[])}).filter(c=>c not in (none,[],[ ])).join(parbreak())}else{[]}
  let compact-statement(content) = {
    v(9pt)
    block(width:100%,{
      set text(size:small-size)
      set par(first-line-indent:0pt, leading:2pt, spacing:2pt)
      content
    })
  }
  if ("acknowledgements" in slots and not anonymous) or pam-ai not in (none,[],[ ]) {
    compact-statement(if not pam {[*Acknowledgments.* #slots.acknowledgements]}else{[*Acknowledgments.* #if not anonymous {slots.at("acknowledgements",default:[])} #if pam-ai not in (none,[],[ ]){pam-ai}]})
  }
  if seq {
    heading(numbering:none)[AI Disclosure]
    slots.at(if meta.is_blind {"ai-disclosure-blind"} else {"ai-disclosure"},default:[])
  }
  if "disclosure" in slots and not anonymous {
    compact-statement([*Disclosure of Interests.* #slots.disclosure])
  }
  for (key,label) in (("supplemental-statement",[Supplemental Material Statement]),("data-availability",if mode=="dimva"{[Artifact Availability]}else{[Data Availability]}),("ai-disclosure",if mode=="iswc-review"{[Declaration of use of Generative AI]}else{[AI Declaration]})) {
    let value = slots.at(if meta.is_blind and key in ("data-availability","ai-disclosure"){key+"-blind"}else{key},default:none)
    if (not etaps or key!="data-availability") and (mode!="eswc" or key!="supplemental-statement") and (not (seq or pam or mode in ("icwe","fm","eswc","dlt","ki")) or key!="ai-disclosure") and value not in (none,[],[ ]) {
      heading(numbering:none,label)
      value
    }
  }
  if (vmcai or (mode=="iswc-review") or (mode=="dimva" and meta.is_blind)) and (slots.bibliography != none or slots.at("bib_manual",default:none) not in (none,[],[ ])) {
    if mode=="dimva"{pagebreak(weak:true)}
    print-refs()
  }
  if not recomb and not pam and not (mode=="eswc") and not aied and not (mode in ("fm","icann") and output=="main") {general-appendix()}
  if aied and slots.at("appendix",default:none) not in (none,[],[ ]){local-notice("AIED does not accept appendices. Select Supplement for a checking copy, then include any essential content within the paper itself.","AIED 不接受附录。请选择补充材料核对附录，将必要内容写入论文正文。","AIED 不接受附錄。請選擇補充資料核對附錄，將必要內容寫入論文正文。")}
  if not pam and slots.at(if meta.is_blind{"ethics-considerations-blind"}else{"ethics-considerations"},default:[])!=[]{heading(numbering:none)[Ethics Considerations];slots.at(if meta.is_blind{"ethics-considerations-blind"}else{"ethics-considerations"})}
  if etaps and (not anonymous or slots.at(if meta.is_blind{"data-availability-blind"}else{"data-availability"},default:none) not in (none,[],[ ])) {
    v(9pt)
    block(width:100%,{
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      [*Data Availability Statement.* #slots.at(if meta.is_blind{"data-availability-blind"}else{"data-availability"},default:[])]
    })
  }
  if mode in ("dlt","ki") or (mode in ("icwe","fm","eswc") and slots.at(if meta.is_blind {"ai-disclosure-blind"} else {"ai-disclosure"},default:none) not in (none,[],[ ])) {
    heading(numbering:none,if mode=="ki"{[AI declaration]}else if mode=="eswc"{[Use of Generative AI]}else{[Declaration of use of Generative AI]})
    slots.at(if meta.is_blind {"ai-disclosure-blind"} else {"ai-disclosure"},default:[])
  }
  if not vmcai and mode!="iswc-review" and not (mode=="dimva" and meta.is_blind) {
    print-refs()
  }
  if pam {
    heading(numbering:none)[Ethics];slots.at(if meta.is_blind{"ethics-considerations-blind"}else{"ethics-considerations"},default:[])
    general-appendix()
  }
  if recomb and output=="proof" {recomb-appendix()}
  if (recomb or mode in ("fm","icann")) and output=="main" and slots.at("appendix",default:none) not in (none,[],[ ]) {
    if mode=="fm"{local-notice("Review-only appendix is excluded from this proceedings paper. Select Complete proof if it belongs within the final page limit, or Supplement to export it.","评审附录未印在终稿。若篇幅允许保留，请选完整核对稿，或补充材料另行导出。","審稿附錄未印在終稿。若篇幅允許保留，請選完整核對稿，或另行匯出補充材料。")}else{block(width:100%,above:6pt,text(style:"italic")[Appendix not included in the main paper. Select Supplement for the separate appendix or Complete proof to inspect it.])}
  }
  }
  if (output=="main" or (aied and output=="proof")) and slots.at("supplementary",default:none) not in (none,[],[ ]) { if aied{local-notice("AIED only accepts links to anonymized repositories or preregistrations. Select Supplement to inspect your content; submit a link, not an additional file.","AIED 只接受匿名资料库或预注册链接。请选择补充材料核对内容，提交链接而非附加文件。","AIED 只接受匿名資料庫或預註冊連結。請選擇補充資料核對內容，提交連結而非附加檔案。")}else if mode=="fm"{local-notice("Review-only appendix is excluded from this proceedings paper. Select Complete proof for review or Supplement to export it.","超出正式篇幅的评审附录不印在终稿。请选择完整核对稿用于评审，或补充材料另行导出。","超出正式篇幅的審稿附錄不印在終稿。請選完整核對稿供審閱，或另行匯出補充材料。")}else{block(width:100%,above:6pt,text(style:"italic")[Supplementary material is supplied separately.])} }
  if output == "supplement" or (not aied and output == "proof" and slots.at("supplementary",default:[]) not in (none,[])) {
    if output=="proof" {pagebreak(weak:true)}
    if (recomb or mode in ("fm","icann") or aied) and output=="supplement" {
      block(width:100%,sticky:true,align(center,text(size:14pt,weight:"bold",title)))
      recomb-appendix()
    }
    if not (recomb or mode in ("fm","icann")) or slots.at("supplementary",default:none) not in (none,[],[ ]) {
      heading(numbering:none)[Supplementary material]
      slots.at("supplementary",default:[])
    }
    if output=="supplement" {print-refs()}
  }
}