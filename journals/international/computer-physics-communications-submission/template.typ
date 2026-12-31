#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let oni-export-notice(en, zh, tw) = {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    text(style:"italic", if lang in ("zh-TW","zh-HK","zh-Hant") { tw } else if code=="zh" { zh } else { en })
  }
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("competing-interests","data-availability") {k+"-blind"} else {k}, default: [])
  let has(x) = x not in (none, "", [], (), [ ])
  let part = meta.at("document_part", default: "preview")
  let article-type = meta.at("article_type",default:"research")
  let program-summary = article-type != "research"
  let new-version = article-type in ("revised","nva")
  let authors = if meta.is_blind { () } else { meta.authors }
  let title = meta.at("title", default: "")
  set document(title:title, author:authors.map(a => a.name))

  let affiliation(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let units = authors.map(affiliation).flatten().dedup(key: u => u.name)
  let marks(a) = affiliation(a).map(u => numbering("a", units.position(v => v.name == u.name) + 1)).join(",")
  let section(k, label) = {
    if has(s(k)) {
      heading(level:1, numbering:none, outlined:false, label)
      s(k)
    }
  }
  let references() = {
    let manual = s("bib_manual")
    let automatic = s("bibliography")
    if has(manual) or has(automatic) {
      heading(level:1, numbering:none, outlined:false)[References]
      if has(automatic) {
        render-bib(automatic, size:10pt, leading:4pt, entry-spacing:4pt, hanging-indent:13pt)
      } else if has(manual) { manual }
    }
  }

  set page(paper:"a4", margin:(x:30mm,y:25mm), numbering:"1", number-align:center)
  set text(font:latin-serif, size:12pt, lang:"en", hyphenate:true)
  set par(justify:false, first-line-indent:0pt, leading:7pt, spacing:8pt)
  set heading(numbering:"1.1")
  show heading: set text(size:12pt, weight:"bold")
  show heading: set block(above:14pt, below:7pt, sticky:true)
  show heading: set par(first-line-indent:0pt, justify:false)
  show heading.where(level:2): set text(size:11pt, style:"italic")
  show heading.where(level:3): set text(size:11pt, weight:"regular", style:"italic")
  show heading.where(level:4): set text(size:10pt, weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:11pt)
  show figure.caption: set par(first-line-indent:0pt, justify:false, leading:4pt, spacing:4pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show figure.where(kind:image): set figure(supplement:[Fig.])
  set table(inset:(x:4pt,y:4pt))
  show table: set text(size:10pt)
  show table.cell: set par(first-line-indent:0pt, leading:3pt, spacing:4pt)
  set math.equation(numbering:"(1)")
  show footnote.entry: set text(size:9pt)
  show footnote.entry: set par(first-line-indent:0pt, leading:4pt)

  let field(label, key) = {
    let val = meta.at(key,default:"")
    if has(val) and val!="unset" {
      block(width:100%,above:2pt,below:2pt,[#emph(label + ":") #val])
    }
  }
  let program-slot(label,key) = {
    if has(s(key)) {block(width:100%,above:4pt,below:4pt,[#emph(label + ":") #s(key)])}
  }
  let program() = {
    heading(numbering:none,outlined:false)[#if new-version [NEW VERSION PROGRAM SUMMARY] else [PROGRAM SUMMARY]]
    field("Program title","program_title")
    block(width:100%,above:2pt,below:2pt,[#emph[CPC Library link to program files:] #if not meta.is_blind and has(meta.at("library_link",default:"")) {meta.library_link} else [(to be added by Technical Editor)]])
    if not meta.is_blind {field("Developer’s repository link","repository_link")}
    field("Licensing provisions","program_license")
    field("Programming language","program_language")
    field("Supplementary material","program_supplement")
    if new-version {
      program-slot("Journal reference of previous version","previous-version")
      field("Does the new version supersede the previous version?","supersedes")
      program-slot("Reasons for the new version","revision-reasons")
      program-slot("Summary of revisions","revision-summary")
    }
    program-slot("Nature of problem","nature-of-problem")
    program-slot("Solution method","solution-method")
    program-slot("Additional comments including restrictions and unusual features","program-comments")
    program-slot("References","program-references")
  }
  if part in ("main", "preview") {
    if has(title) { block(width:100%, below:13pt, align(center,text(size:16pt,title))) }
    if authors.len()>0 {
      block(width:100%, below:5pt, align(center,authors.map(a => {
        [#a.name#if has(marks(a)) { super(marks(a)) }#if a.at("corresponding",default:false) {super("*")}]
      }).join(", ")))
      for (i,u) in units.enumerate() {
        block(width:100%, below:3pt, align(center,text(size:10pt,style:"italic", [#super(numbering("a",i+1)) #u.name])))
      }
      let contacts = authors.filter(a => has(a.at("email",default:"")))
      if contacts.len()>0 {
        block(width:100%, text(size:10pt, contacts.map(a => [#a.name: #link("mailto:"+a.email,a.email)]).join("; ")))
      }
      if has(meta.at("correspondence",default:"")) {
        block(width:100%, text(size:10pt, meta.correspondence))
      }
      if has(meta.at("present_address",default:"")) {
        footnote([Present address: #meta.present_address])
      }
    }
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0 {
      block(width:100%, above:6pt, [#strong[Keywords:] #meta.keywords_list.join("; ")])
    }
    if program-summary {v(5pt);program();parbreak()}
    s("body")
    if not meta.is_blind {
      section("acknowledgements",[Acknowledgements])
      section("funding",[Funding])
      section("author-contributions",[CRediT authorship contribution statement])
    }
    section("competing-interests",[Declaration of competing interest])
    section("data-availability",[Data availability])
    section("ai-declaration",[Declaration of generative AI and AI-assisted technologies])
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:"A.1", supplement:[Appendix])
      show heading.where(level:1): h => {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        context {
          let n=counter(heading).at(h.location()).first()
          block(width:100%,sticky:true,[Appendix #numbering("A",n)#if h.body != [Appendix]{[. #h.body]}])
        }
      }
      let appendix-number(n)=[#numbering("A",counter(heading).get().first()).#n]
      set figure(numbering:appendix-number)
      set math.equation(numbering:n=>[(#appendix-number(n))])
      s("appendix")
    }
    references()
  }
  if part=="highlights" or (part=="preview" and has(s("highlights"))) {
    if part=="preview" {pagebreak(weak:true)}
    section("highlights",[Highlights])
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))) {
    if part=="preview" { pagebreak(weak:true) }
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    section("supplementary",[Supplementary material])
    if part=="supplement" and has(s("supplementary")){references()}
  }
  if part in ("preview","main") and article-type=="research" and ("previous-version","revision-reasons","revision-summary","nature-of-problem","solution-method","program-comments","program-references").any(k=>has(s(k))) {block(width:100%,oni-export-notice("Program summary fields are for computer-program articles. Select the applicable program article type to export them.","程序摘要栏目用于计算机程序类论文。请选择相应的程序论文类型导出。","程式摘要欄目用於電腦程式類論文。請選擇相應的程式論文類型匯出。"))}

}
