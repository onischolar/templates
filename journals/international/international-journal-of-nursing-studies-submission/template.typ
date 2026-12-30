#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default: "review-copy")
  let is-main = mode == "manuscript"
  let named = not meta.is_blind
  let author-list = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en", default: "") != "" { u.name_en } else { u.at("name", default: "") }
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = author-list.map(units).flatten().dedup()
  let degrees = str(get("author_degrees", default: "")).split(";")
  let aff-mark(n) = numbering("a",n)
  let part(k,title)=if has(k){
      let item = slot(k)
      let children = item.fields().at("children", default: (item,))
      if not children.any(el => el.func() == heading and el.fields().at("depth", default: 0) == 1) {
        heading(numbering:none,title)
      }
      item
      parbreak()
  }
  let field(k,title)={
    let val=get(k,default:"")
    if val not in ("",none,[]){[#strong(title) #val];parbreak()}
  }
  let title-parts = (("funding", "Funding"), ("competing-interests", "Conflict of interest"), ("acknowledgements", "Acknowledgements"), ("author-contributions", "Author contributions"),)
  let abstract-parts = (("abstract-background", "Background"), ("abstract-objectives", "Objectives"), ("abstract-design", "Design"), ("abstract-setting", "Setting"), ("abstract-participants", "Participants"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"),)
  set document(title: if meta.title == "" { "Untitled manuscript" } else { meta.title }, author: author-list.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 18.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 22.6pt, below: 15.6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level: 4).or(heading.where(level: 6)): set text(weight: "regular")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 18pt, below: 18pt)
  set table(align: left + top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 16pt, below: 16pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set footnote.entry(clearance: 18pt, gap: 5pt)
  show footnote.entry:e=>context if not query(<ijnsa-main-inline-note>).any(x=>x.value.loc==e.note.location()) and not query(<ijnsa-source-note>).any(x=>x.value==e.note.location()){e}
  let print-title(details: true) = {
    if meta.title != "" {
      block(width: 100%, below: 12pt, sticky: details and author-list.len() > 0,
        text(size: 14pt, weight: "bold", meta.title))
    }
    if details and author-list.len() > 0 {
      block(width: 100%, below: 12pt, {
        for (i,a) in author-list.enumerate() {
          if i > 0 { [, ] }
          a.name
          let degree = degrees.at(i, default: "")
          if degree != "" { [, #degree] }
          let marks = units(a).map(u => aff-mark(all-units.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
          if a.at("present_address", default: "") not in ("",none) { footnote([Present address: #a.present_address]) }
        }
      })
      field("group_name", [Collaborative author group:])
      for (i,u) in all-units.enumerate() { [#super(aff-mark(i + 1)) #u]; parbreak() }
      let contacts = author-list.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 { contacts = (author-list.find(a => a.at("email", default: "") not in ("", none)),).filter(a => a != none) }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let email = a.at("email", default: "")
        if email not in ("", none) { [, #link("mailto:" + email, email)] }
        parbreak()
      }
    }
    if details and named {
      field("correspondence_address", [Correspondence address:])
      if has("correspondence") { slot("correspondence"); parbreak() }
      field("short_title", [Short title:])
      field("word_count", [Main text word count:])
      field("abstract_word_count", [Abstract word count:])
      for (k,title) in title-parts { part(k, title) };part("group-members","Collaborative group members")
    }
  }
  let print-keywords()=if meta.keywords_list.len()>0{
    [*Keywords:* #meta.keywords_list.join("; ")]
    parbreak()
  }
  let print-abstract()=if has("abstract") or abstract-parts.any(x=>has(x.first())){
      heading(numbering: none)[Abstract]
      if has("abstract") { slot("abstract"); parbreak() }
      for (k,title) in abstract-parts {
        if has(k) { [#strong(title + ":") #slot(k)]; parbreak() }
      }
  }
  let print-references()=if has("bibliography") or has("bib_manual"){
      heading(numbering: none)[References]
      if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt) }
      else { slot("bib_manual") }
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(if only {figure.where(kind:table)} else {selector(<ij-not-a-table>)}):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<ijnsa-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} is supplied separately.])}
    }
    if only{
      show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<ijnsa-art>])
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ijnsa-source-note>])}
      doc
    }else{doc}
  }
  let noted-table(t, key) = {
    let ncounter = counter("ijnsa-main-inline-note-" + key)
    {
      show footnote: f => {
        ncounter.step()
        context {
          let mark=numbering("a",ncounter.get().first())
          [#super(mark)#metadata((key: key, mark: mark, loc:f.location(), body: f.body))<ijnsa-main-inline-note>]
        }
      }
      t
    }
    context for note in query(<ijnsa-main-inline-note>).filter(x => x.value.key == key) {
      block(width: 100%, [#super(note.value.mark) #note.value.body])
    }
  }
  let table-layout(p,key)={
    p.words; block(sticky:true,p.captions)
    noted-table(p.body,key)
    if p.note!=none{block(p.note)}
    p.footnotes
  }
  let noted-doc(v, key) = if v != none {
    for (i,e) in v.at("children", default: (v,)).enumerate() {
      let segment = key + "-" + str(i)
      {
        {
          show figure.where(kind: table): f => context {
            let p = oni-parts(f)
            pdf.artifact([#metadata((segment: segment, parts: p, body: f.body))<ijnsa-main-native-table>])
          }
          show table: t => pdf.artifact([#metadata((segment: segment, parts: none, body: t))<ijnsa-main-native-table>])
          e
        }
        context for (j,item) in query(<ijnsa-main-native-table>).filter(x => x.value.segment == segment).enumerate() {
          let v = item.value
          let table-key = segment + "-" + str(j)
          if v.parts == none { noted-table(v.body, table-key) } else { table-layout(v.parts, table-key) }
        }
      }
    }
  }
  let replay(kind,graphics:false)=context for (i,p) in query(<ijnsa-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if label!=none{block(width:100%,sticky:true,label)}
    if kind==table{noted-table(p.body,"replay-"+str(i))}
    else if graphics{align(center,p.body)}
    if p.note!=none{block(p.note)}
    if p.translated!=none{block(p.translated)}
    p.footnotes
  }
  let manuscript-body(only:false)={
    let doc=slot("body")
    let body=if has("body"){doc.at("children",default:(doc,))}else{()}
    let keys=("introduction","methods","results","discussion")
    let labels=("Introduction","Methods","Results","Discussion")
    let heading-key(e)=if e.func()==heading and e.depth==1{
      let k=lower(number-text(e.body))
      if k in ("introduction","background"){0}
      else if k in ("methods","materials and methods","methodology"){1}
      else if k in ("results","results and discussion"){2}
      else if k=="discussion"{3}
    }
    let existing=body.map(heading-key).filter(x=>x!=none)
    let render-doc(x,key)=if only{x}else{noted-doc(x,key)}
    let add(i)=if has(keys.at(i)){
      heading(numbering:none,labels.at(i));render-doc(slot(keys.at(i)),"slot-"+str(i));parbreak()
    }
    if existing.len()==0{
      for i in range(3){add(i)}
      render-doc(body.join(),"body");add(3)
    }else{
      let done=()
      let cuts=range(body.len()).filter(i=>heading-key(body.at(i))!=none)
      render-doc(body.slice(0,cuts.first()).join(),"preamble")
      for (j,i) in cuts.enumerate(){
        let k=heading-key(body.at(i))
        for missing in range(k){if missing not in existing and missing not in done{add(missing);done.push(missing)}}
        body.at(i)
        if k not in done and has(keys.at(k)){render-doc(slot(keys.at(k)),"slot-"+str(k));parbreak();done.push(k)}
        if k==2 and lower(number-text(body.at(i).body))=="results and discussion" and 3 not in existing and 3 not in done and has("discussion"){render-doc(slot("discussion"),"slot-combined");parbreak();done.push(3)}
        render-doc(body.slice(i+1,cuts.at(j+1,default:body.len())).join(),"body-"+str(j))
      }
      for missing in range(keys.len()){if missing not in existing and missing not in done{add(missing)}}
    }
  }
  let collect-art()=capture({manuscript-body(only:true);slot("tables");slot("figures")},only:true)
  if mode == "figures-file" {
    collect-art();replay(image,graphics:true)
  } else if mode == "tables-file" {
    collect-art();replay(table)
  } else if mode == "supplement" {
    if meta.title != "" { block(below: 12pt, text(size: 14pt, weight: "bold", meta.title)) }
    if has("appendix") { part("appendix","Supplementary material") }
    else {
      manuscript-body()
      part("tables","Tables")
      part("figure-legends", "Figure legends")
      part("figures", "Figures")
    }
    print-references()
  } else if mode == "highlights-file" {
    part("what-is-already-known", "What is already known")
    part("what-this-paper-adds", "What this paper adds")
  } else if mode == "title-page" {
    print-title()
  } else {
    print-title(details:named)
    print-abstract()
    part("study-registration", "Study registration")
    print-keywords()
    part("tweetable-abstract", "Tweetable abstract")
    part("what-is-already-known", "What is already known"); part("what-this-paper-adds", "What this paper adds")
    if is-main{capture(manuscript-body())}else{manuscript-body()}
    part(if not meta.is_blind {"ethics-statement"} else {"anonymous-ethics-statement"}, "Ethics statement")
    part(if named {"data-availability"} else {"anonymous-data-availability"}, "Data availability")
    part(if named {"ai-disclosure"} else {"anonymous-ai-disclosure"}, "Declaration of generative AI and AI-assisted technologies in the manuscript preparation process")
    print-references()
    if is-main{
      capture({if has("tables"){heading(numbering:none,[Tables]);noted-doc(slot("tables"),"tables")};noted-doc(slot("figures"),"figures")},markers:false)
      context if query(<ijnsa-art>).any(x=>x.value.kind==image) or has("figure-legends"){heading(numbering:none,[Figure legends]);replay(image);slot("figure-legends");parbreak()}
    }else{if has("tables"){heading(numbering:none,[Tables]);noted-doc(slot("tables"),"tables")};part("figure-legends","Figure legends");part("figures","Figures")}
    if not is-main { part("appendix","Supplementary material") } else if has("appendix") {
      oni-export-notice("Appendices and supporting information are supplied separately.", "附录需另交。", "附錄須另行提交。")
    }
  }
}
