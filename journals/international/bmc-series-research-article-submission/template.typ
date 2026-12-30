#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default); let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ]); let cell-bio = get("research_format",default:"bmc")=="cell-bioscience"
  let bmc-med = get("research_format",default:"bmc")=="bmc-medicine"; let bmc-intro = get("research_format",default:"bmc")=="bmc-introduction"; let ch = get("research_format",default:"bmc")=="clinical-hypertension"
  let letter-notes = cell-bio or bmc-med or ch; let mode = get("document_mode", default: "review-copy")
  let is-main = mode == "manuscript"; let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }; let affname(u) = if u.at("name_en",default:"") != "" { u.name_en } else { u.at("name",default:"") }
  let units(a) = a.at("affiliation_list",default:()).map(affname).filter(x=>x!="").dedup(); let all-units = authors.map(units).flatten().dedup()
  let degrees = str(get("author_degrees",default:"")).split(";"); let notes-of(c)=if c==none{()}else if c.func()==footnote{(c.body,)}else{c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  let table-notes(body,note:none)={
    let notes=notes-of(body)
    {
      counter("bmc-cell-table-notes").update(0)
      show footnote:f=>{
        counter("bmc-cell-table-notes").step()
        context{[#super(numbering("a",counter("bmc-cell-table-notes").get().first()))#metadata(f.location())<bmc-cell-note-source>]}
      }
      body
    }
    if notes.len()>0 {counter(footnote).update(n=>calc.max(0,n - notes.len()))}
    if note!=none{block(above:5pt,note)}
    for (i,n) in notes.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #n])}
  }
  let part(k, title, allow:true) = {
    if allow and has(k) {
      let content = slot(k); let cs = content.fields().at("children",default:(content,))
      if not cs.any(el=>el.func()==heading and el.fields().at("depth",default:0)==1) { heading(numbering:none,title) }
      content
      parbreak()
    }
  }
  let field(k, title) = {
    let val=get(k,default:"")
    if val not in ("",none,[]) { [#strong(title) #val]; parbreak() }
  }
  let abs-parts = (("abstract-background", "Background"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"),); let has-abstract = has("abstract") or abs-parts.any(x=>has(x.first()))
  set document(title:meta.title,author:authors.map(a=>a.name)); set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif,size:12pt,lang:"en",region: "GB",top-edge:1em,bottom-edge:0pt); set par(first-line-indent: 0pt, justify:false,leading:15.6pt,spacing:18pt)
  set heading(numbering:none); show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:22pt,below:15.6pt,sticky:true); show heading.where(level:2): set text(style:"italic")
  show heading.where(level:3): set text(weight:"regular",style:"italic"); show heading.where(level:4): set text(weight:"regular")
  show heading.where(level:5): set text(weight:"regular",style:"italic"); show heading.where(level:6): set text(weight:"regular")
  set figure(numbering:"1",gap:5pt); set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top); show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left,it)); show figure: set block(above:18pt,below:18pt)
  set table(align:left+top,inset:(x:4pt,y:5pt)); show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)"); show math.equation.where(block:true): set block(above:16pt,below:16pt)
  show footnote.entry: set text(size:10pt); show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(clearance:18pt,gap:5pt); set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if get("line_numbers",default:true)
  show raw: set par.line(numbering:none); show figure: set par.line(numbering:none)
  show footnote.entry: set par.line(numbering:none)
  show footnote.entry:e=>context if mode!="figures-file" and (not letter-notes or not query(<bmc-cell-note-source>).any(m=>m.value==e.note.location())){e}
  set footnote.entry(separator:none) if mode=="figures-file"
  show: if letter-notes {oni-figures.with(layout:p=>if p.kind==table{
    p.words;p.captions
    table-notes(p.body,note:p.note)
    p.translated;p.footnotes
  }else{oni-figure-layout(p)})}else{body=>body}
  let ch-capture = ch and mode in ("manuscript","figures-file")
  let ch-replay(graphics:false)=context for (i,p) in query(<ch-art>).map(m=>m.value).enumerate(){
    if graphics {if i>0{pagebreak(weak:true)};align(center,p.body);if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}
    else {if p.n!=none{block(width:100%,[*#p.supplement #p.n.* #p.title])}else if p.title!=none{block(p.title)};if p.translated!=none{block(p.translated)};if p.note!=none{block(p.note)};p.footnotes}
  }
  let ch-image(f)=context{
    let p=oni-parts(f)
    let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<ch-art>])
    if mode=="manuscript"{block(width:100%,[#f.supplement #if n!=none{n} is supplied separately.])}
  }
  if mode=="graphical-abstract-file"{set figure(numbering:none,supplement:none);part("graphical-abstract","Graphic Abstract")}
  else if mode=="figures-file"{
    {show:oni-figures;show figure.where(kind:image):ch-image;set heading(bookmarked:false,outlined:false);show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,table):none;show footnote:none;
    for k in ("introduction","methods","results","body","discussion","conclusions","tables","figures"){if has(k){slot(k)}}}
    ch-replay(graphics:true)
  }
  else if mode == "supplement" {
    part("appendix","Supplementary material")
    if has("appendix") and has("bibliography") {
      heading(numbering: none)[References]
      render-bib(slots.bibliography, size: 12pt, leading: 15.6pt, entry-spacing: 16pt)
    }
  } else {
    {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if meta.title != "" { block(below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title)) }
      if authors.len()>0 {
        block(width:100%,below:12pt,{
          for (i,a) in authors.enumerate() {
            if i>0 { [, ] }
            a.name
            let deg=degrees.at(i,default:"")
            if deg!="" { [, #deg] }
            let marks=units(a).map(u=>str(all-units.position(q=>q==u)+1))
            if marks.len()>0 { super(marks.join(",")) }
          }
        })
        for (i,u) in all-units.enumerate() { [#super(str(i+1)) #u]; parbreak() }
        for a in authors {
          for (label,key) in (("ORCID","orcid"),("Present address","present_address"),("Department","department"),("Location","location"),("Address","address"),("Telephone","phone"),("Author note","note")){
            let value=a.at(key,default:"")
            if value not in ("",none,[],[ ]){block([#a.name, #label: #value])}
          }
        }
        let contacts=authors.filter(a=>a.at("corresponding",default:false))
        if contacts.len()==0 { let eligible=authors.filter(a=>a.at("email",default:"") not in ("",none)); contacts=if eligible.len()>0 {(eligible.first(),)}else{()} }
        for a in authors.filter(a=>a not in contacts) {
          let email=a.at("email",default:"")
          if email not in ("",none){block([#a.name, #link("mailto:"+email,email)])}
        }
        for a in contacts {
          [*Corresponding author:* #a.name]
          let email=a.at("email",default:"")
          if email not in ("",none) { [, #link("mailto:"+email,email)] }
          parbreak()
        }
      }
      if named {
        field("correspondence_address",[Correspondence address:])
        if has("correspondence") { slot("correspondence"); parbreak() }
        field("short_title",[Short title:])
        field("word_count",[Text word count:])
        field("abstract_word_count",[Abstract word count:])
      }
    }
  if has-abstract {
    {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      heading(numbering:none)[Abstract]
      if has("abstract") { slot("abstract"); parbreak() }
      if cell-bio {
        if has("abstract-background") or has("abstract-methods") {
          [#strong[Background] #slot("abstract-background") #slot("abstract-methods")];parbreak()
        }
        for (key,title) in abs-parts.slice(2) {if has(key) {[#strong(title) #slot(key)];parbreak()}}
      } else {for (key,title) in abs-parts {if has(key) { [#strong(title) #slot(key)]; parbreak() }}}
    }
  }
  if bmc-intro and has("trial-registration") {{set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt);[#strong[Trial registration] #slot("trial-registration")];parbreak()}} else if bmc-med or ch {part("trial-registration","Trial registration")}
  if meta.keywords_list.len()>0 { [*Keywords:* #meta.keywords_list.join(", ")]; parbreak() }
  if not (bmc-med or bmc-intro or ch) {part("trial-registration","Trial registration")}
  {
  show figure.where(kind:image): f=>if ch-capture{ch-image(f)}else{f}
  let ordered = (("introduction",if cell-bio or bmc-med or ch{"Background"}else{"Introduction"}),)
  ordered.push(("methods","Methods"))
  ordered += (("results","Results"),("discussion","Discussion"),("conclusions","Conclusions"))
  let keys=ordered.map(x=>x.first())
  let match-head(h)={
    if h==none{return ()}
    let label=lower(h.body.at("text",default:""))
    if label in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion")}
    let aliases=(background:"introduction","materials and methods":"methods","experimental":"methods","experimental section":"methods","methods/experimental":"methods","methodology":"methods",conclusion:"conclusions","discussion and conclusions":"discussion")
    if label in ("discussion and conclusion","discussion and conclusions"){return ("discussion","conclusions")}
    let k=aliases.at(label,default:label)
    if k in keys{(k,)}else{()}
  }
  let ai-slot=if named{"declaration-of-generative-ai"}else{"anonymous-declaration-of-generative-ai"}
  let doc=slot("body")
  let groups=()
  let group=(head:none,items:())
  for n in if has("body"){doc.at("children",default:(doc,))}else{()}{
    if n.func()==heading and n.depth==1{
      if group.head!=none or group.items.len()>0{groups.push(group)}
      group=(head:n,items:())
    }else{group.items.push(n)}
  }
  if group.head!=none or group.items.len()>0{groups.push(group)}
  let represented=groups.map(g=>match-head(g.head)).flatten()
  if represented.len()==0 {
    part("introduction",if cell-bio or bmc-med or ch{"Background"}else{"Introduction"})
    part("methods","Methods")
    if has(ai-slot){part(ai-slot,"Use of generative AI")}
    part("results","Results")
    if has("body"){doc;parbreak()}
    part("discussion","Discussion")
    part("conclusions","Conclusions")
  }else{
    let known=groups.filter(g=>match-head(g.head).len()>0).sorted(key:g=>calc.min(..match-head(g.head).map(k=>keys.position(x=>x==k))))
    let cursor=0
    let rebuilt=()
    for g in groups{
      if match-head(g.head).len()>0{rebuilt.push(known.at(cursor));cursor+=1}else{rebuilt.push(g)}
    }
    let emitted=()
    for g in rebuilt{
      let matched=match-head(g.head)
      if matched.len()>0{
        let at=calc.min(..matched.map(k=>keys.position(x=>x==k)))
        for (k,t) in ordered.slice(0,at){
          if k not in represented and k not in emitted and has(k){part(k,t);emitted.push(k)}
        }
      }
      if g.head!=none{g.head}
      for k in matched{
        if k not in emitted and has(k){slot(k);parbreak()}
      }
      g.items.join()
      if "methods" in matched and "methods" not in emitted and has(ai-slot){parbreak();[*Use of generative AI:* #slot(ai-slot)];parbreak()}
      emitted+=matched
      parbreak()
    }
    for (k,t) in ordered{if k not in emitted and has(k){part(k,t);if k=="methods" and has(ai-slot){[*Use of generative AI:* #slot(ai-slot)];parbreak()}}}
    if "methods" not in represented and not has("methods") and has(ai-slot){part(ai-slot,"Use of generative AI")}
  }
  if ch-capture{part("tables","Tables");part("figures","Figures")}
  }
  part("abbreviations","Abbreviations")
  let decls = (
    ("ethics", "Ethics approval and consent to participate", false),
    ("consent-publication", "Consent for publication", false),
    ("data-availability", "Availability of data and materials", false),
    ("competing-interests", "Competing interests", true),
    ("funding", "Funding", true),
    ("author-contributions", "Authors’ contributions", true),
    ("acknowledgements", "Acknowledgements", true),
    ("authors-information", "Authors’ information", true),
  )
  let na = str(get("not_applicable_declarations",default:"")).split(regex("\\s*;\\s*"))
  let available-decls = decls.filter(item=>{
    let (k,title,private)=item
    let statement = if named { k } else { "anonymous-" + k }
    let required = (bmc-med and (named or not private) or ch) and k!="authors-information"
    let safe-coi = (bmc-med or ch) and not named and k=="competing-interests" and has(statement)
    (not private or named or safe-coi or ch) and (required or has(statement) or k in na or title in na)
  })
  if available-decls.len()>0 {heading(numbering:none)[Declarations]}
  for (k,title,private) in available-decls {
    heading(level:2,numbering:none,title)
    let statement = if named { k } else { "anonymous-" + k }
    if has(statement) {slot(statement)} else if ch and not named and private {[Withheld for anonymous review.]} else if k in na or title in na {[Not applicable]}
    parbreak()
  }
  if has("bibliography") {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16pt)
  }
  if ch-capture{
    context if query(<ch-art>).len()>0 or has("figure-legends"){heading(numbering:none)[Figure legends];ch-replay();if has("figure-legends"){slot("figure-legends")}}
  }else{part("figure-legends","Figure legends");part("tables","Tables");part("figures","Figures")}
  if has("graphical-abstract"){if is-main{[Graphic Abstract is supplied separately.]}else{set figure(numbering:none,supplement:none);part("graphical-abstract","Graphic Abstract")}}
  if not is-main { part("appendix","Supplementary material") } else if mode == "manuscript" {
    if slots.at("appendix", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary material: Submit this separately.", "补充材料需另交。", "補充材料須另行提交。")))
    }
  }
  }
}
