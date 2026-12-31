#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  show: oni-figures
  let mode = meta.at("document_mode", default: "review-copy")
  let is-main = mode == "manuscript"
  let neurology = meta.at("journal_profile", default: "standard") == "neurology"
  let americas = meta.at("journal_profile", default: "standard") == "regional-americas"
  let microbe = meta.at("journal_profile", default: "standard") == "microbe"
  let infectious = meta.at("journal_profile", default: "standard") == "infectious-diseases"
  let specialty = meta.at("journal_profile", default: "standard") in ("gastroenterology-hepatology","oncology","rheumatology","haematology","hiv","psychiatry-300","diabetes-endocrinology","respiratory-medicine")
  let regional = meta.at("journal_profile", default: "standard") in ("regional-europe","regional-western-pacific","regional-southeast-asia")
  let new-profile = specialty or regional
  let has-slot(k) = slots.at(k,default:none) not in (none,[],[ ],"")
  let body-nodes=slots.at("body",default:[]).at("children",default:(slots.at("body",default:[]),))
  let method-present=has-slot("methods") or has-slot("choice-primary-measure") or has-slot("lived-experience-methods") or body-nodes.any(e=>e.func()==heading and e.depth==1 and e.body in ([Methods],[Materials and Methods],[Materials and methods]))
  let role-in-ack = americas or regional or (specialty and not method-present)
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let n(u) = str(units.position(x => x == u) + 1)
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  let m(k) = meta.at(k, default: "")
  let degrees = m("author_degrees").split(";")
  let addresses = m("author_addresses").split(";")
  let lines = (("summary-background", "Background"), ("summary-methods", "Methods"),
    ("summary-findings", "Findings"), ("summary-interpretation", "Interpretation"), ("summary-funding", "Funding"))
  let evidence = (("context-before", "Evidence before this study"), ("context-added", "Added value of this study"),
    ("context-implications", "Implications of all the available evidence"))
  let section(k, title, level:1) = {
    if k in slots { let intro-content=slots.at(k)
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if intro-titled{for it in intro-nodes{
      if it.func()==heading and it.depth==1{{set heading(outlined:false);it}}else{it}
    }}else{heading(level:level,outlined: false, title);intro-content} }
  }
  let body-part()={
    let keys=("introduction","methods","results","discussion")
    let labels=([Introduction],[Methods],[Results],[Discussion])
    let body=slots.at("body",default:[])
    let nodes=body.at("children",default:(body,))
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (e.body==l or (l==[Methods] and e.body in ([Materials and Methods],[Materials and methods])) or (l==[Results] and e.body in ([Results and Discussion],[Results and discussion])))))
    let done=()
    let active=none
    let extras=(("choice-primary-measure",[Choice of primary measure]),("lived-experience-methods",[Lived experience involvement]),("lived-experience-limitations",[Limitations]))
    let positions=extras.map(((k,label))=>nodes.position(e=>e.func()==heading and e.depth==2 and e.body==label))
    let extra(i)=if has-slot(extras.at(i).first()) and positions.at(i)==none{section(extras.at(i).first(),extras.at(i).last(),level:2)}
    let role()={
      extra(0);extra(1)
      if not role-in-ack{section("role-of-funding",[Role of the funding source],level:2)}
    }
    let emit(i)={
      if i==1 and not has-slot(keys.at(i)) and (has-slot("choice-primary-measure") or has-slot("lived-experience-methods")){heading(outlined:false)[Methods]}
      if i==3 and not has-slot(keys.at(i)) and has-slot("lived-experience-limitations"){heading(outlined:false)[Discussion]}
      section(keys.at(i),labels.at(i))
      if i==1{role()}
      if i==3{extra(2)}
    }
    for (n,e) in nodes.enumerate(){
      if n in idx{
        let i=idx.position(v=>v==n)
        if active==1{role()}
        if active==3{extra(2)}
        for j in range(i){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
        e
        slots.at(keys.at(i),default:[])
        if i==2 and e.body in ([Results and Discussion],[Results and discussion]) and idx.at(3)==none{slots.at("discussion",default:[]);done.push(3)}
        active=i
        done.push(i)
      }else{
        if new-profile and e.func()==heading and e.depth==1{
          if active==1{role();active=none}
          if active==3 or (active==2 and idx.at(3)==none and 3 in done){extra(2);active=none}
        }
        e
        if n in positions{slots.at(extras.at(positions.position(v=>v==n)).first(),default:[])}
      }
    }
    if active==1{role()}
    if active==3{extra(2)}
    if active==2 and idx.at(3)==none and 3 in done{extra(2)}
    for i in range(keys.len()){if i not in done{emit(i)}}
  }
  let collect-art(doc,only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p==none{if not only{f};return}
      pdf.artifact([#metadata((number:p.number,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<lancet-art>])
      if not only{block(width:100%,align(center,[#p.number — artwork supplied separately.]))}
    }
    if only{
      set heading(bookmarked:false,outlined:false) if new-profile
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,table,figure.where(kind:table)):none
      show footnote: _=>[]
      pdf.artifact(doc)
    }else{doc}
  }
  let replay-art(legends:false)=context for (i,p) in query(<lancet-art>).map(x=>x.value).enumerate(){
    if i>0 and not legends{pagebreak(weak:true)}
    if not legends{align(center,p.body)}
    block(width:100%,[#strong(p.number) #p.title])
    if p.translated!=none{block(p.translated)}
    if p.note!=none{block(p.note)}
    p.footnotes
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "GB", hyphenate: false, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 5.5pt, spacing: 8pt)
  set heading(numbering: none)
  show heading: set block(sticky: true, above: 10pt, below: 4pt)
  show heading: set text(size: 12pt, weight: "bold")
  show footnote: f => [ (#f.body)]
  set footnote.entry(separator: [], clearance: 0pt, gap: 0pt)
  show footnote.entry: _ => []
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [: ])
  show figure.caption: set align(left)
  show figure.caption: set text(size: 10.5pt)
  set table(inset: (x: 3pt, y: 3pt))
  show table: set text(size: 10pt)
  set math.equation(numbering: "(1)")
  show regex("[!-~]{61,}"): s => s.text.clusters().chunks(10).map(x => x.join("")).join(sym.zws)
  if mode=="cover-letter"{if not meta.is_blind{slots.at("cover-letter",default:[])}}
  else if mode=="figures-file"{collect-art({body-part();slots.at("figures",default:[])},only:true);replay-art()}
  else if mode == "supplement" {
    set text(font: ("Times New Roman",) + latin-serif, size: 10pt)
    set par(leading: 3.5pt, spacing: 4pt)
    show heading: set text(size: 10pt, weight: "bold")
    show table: set text(size: if neurology or microbe or americas or regional {8pt} else {10pt})
    show figure.caption: set text(size: if neurology or microbe or americas or regional {10pt} else {10.5pt})
    if meta.title != "" { block(below: 10pt, text(size: 12pt, weight: "bold", meta.title)) }
    if slots.at("appendix", default: none) not in (none, [], [ ]) {
      outline(title: [Contents])
      slots.appendix
      if slots.at("bibliography", default: none) not in (none, [], [ ], "") {
        heading(numbering: none)[References]
        render-bib(slots.bibliography, size: 10pt, leading: 3.5pt, entry-spacing: 4pt)
      }
    }
  } else {
  if meta.title != "" { block(below: 14pt, text(size: 16pt, weight: "bold", meta.title)) }
  if authors.len() > 0 {
    block(below: 10pt, authors.enumerate().map(((i, a)) => {
      let degree = degrees.at(i, default: "")
      let mark = affiliations(a).map(n)
      [#a.name#if degree != "" [ #degree]#if mark.len() > 0 { super(mark.join(",")) }]
    }).join(", ", last: ", and "))
    for u in units {
      let addr = addresses.at(units.position(x => x == u), default: "")
      block(below: 5pt)[#super(n(u))#u#if addr != "" [; #addr]]
    }
    if new-profile{
      for a in authors{
        let addr=a.at("address",default:"")
        if addr not in ("",none) and not addresses.contains(addr) and a not in contacts{block([#a.name — Address: #addr])}
        if a.at("present_address",default:"") not in ("",none){block([#a.name — Present address: #a.present_address])}
        if a.at("orcid",default:"") not in ("",none){block([#a.name — ORCID: #a.orcid])}
      }
    }
    for a in contacts {
      let email = a.at("email", default: "")
      let addr = a.at("address", default: "")
      let tel = m("correspondence_phone")
      block(above: 10pt)[
        #strong[Correspondence to:] #a.name#if addr != "" [; #addr]#if email != "" [; #link("mailto:" + email, email)]#if tel != "" [; #tel]
      ]
    }
    slots.at("correspondence", default: [])
  }
  else if not meta.is_blind {
    let tel = m("correspondence_phone")
    if tel not in (none, "") { block(above:10pt)[#strong[Correspondence to:] #tel] }
    slots.at("correspondence", default: [])
  }
  if (meta.title != "" or authors.len() > 0 or (not meta.is_blind and (m("correspondence_phone") not in (none, "") or slots.at("correspondence", default: []) != []))) and ("abstract" in slots or lines.any(((k, title)) => k in slots) or slots.body != []) { pagebreak(weak: true) }
  if "abstract" in slots or lines.any(((k, title)) => k in slots) or has-slot("summary-lived-experience") {
    heading(outlined: false)[Summary]
    slots.at("abstract",default:[])
    if lines.any(((k, title)) => k in slots) or has-slot("summary-lived-experience") {
      for (k, title) in lines {
        if k in slots or (k=="summary-methods" and has-slot("summary-lived-experience")) {
          block(above:5pt)[#strong(title) #slots.at(k,default:[]) #if k=="summary-methods"{slots.at("summary-lived-experience",default:[])}]
        }
      }
    }
  }
  if meta.keywords_list.len()>0{block(below:6pt)[*Keywords:* #meta.keywords_list.join("; ")]}
  if evidence.any(((k, title)) => k in slots) or "research-in-context" in slots {
    block(stroke: 0.55pt, inset: 9pt, above: 8pt, below: 8pt, {
      block(sticky: true, strong[Research in context])
      slots.at("research-in-context", default: [])
      for (k, title) in evidence {
        if k in slots { block(above: 6pt)[#strong(title) #slots.at(k)] }
      }
    })
  }
  if is-main{collect-art({body-part();slots.at("figures",default:[])})}
  else{body-part();section("figures",[Figures])}
  if not meta.is_blind {
    section("author-contributions", [Contributors])
    section("competing-interests", [Declaration of interests])
  } else {section("competing-interests-blind",[Declaration of interests])}
  section("data-availability", [Data sharing])
  if not meta.is_blind {
    if infectious or microbe or americas or new-profile {
      let ack-parts = ("acknowledgements", "funding", "ai-declaration") + if role-in-ack {("role-of-funding",)} else {()}
      if ack-parts.any(k => slots.at(k, default: []) != []) {
        heading(outlined: false)[Acknowledgments]
        for k in ack-parts {
          let value = slots.at(k, default: [])
          if value != [] { block(value) }
        }
      }
    } else {
      section("acknowledgements", [Acknowledgments])
      section("funding", [Funding])
      section("ai-declaration",[Declaration of generative AI and AI-assisted technologies])
    }
  } else if has-slot("ai-declaration-blind") {
    section("ai-declaration-blind",[Acknowledgments])
  }
  if slots.bibliography not in (none,[],[ ]) {
    heading(outlined: false)[References]
    render-bib(slots.bibliography, size: 11pt, leading: 4pt, entry-spacing: 5pt)
  }
  if is-main{context if query(<lancet-art>).len()>0{heading(outlined:false)[Figure legends];replay-art(legends:true);slots.at("figure-legends",default:[])}else{section("figure-legends",[Figure legends])}}
  else{section("figure-legends",[Figure legends])}
  section("tables", [Tables])
  if is-main {
    if slots.at("appendix", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Appendix: Submit this separately.", "附录需另交。", "附錄須另行提交。")))
    }
  }
  if not is-main { section("appendix", [Appendix]);if not meta.is_blind{section("cover-letter",[Covering letter])} }
  }
}
