#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default); let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ]); let mode = get("document_mode", default: "review-copy")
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
  set text(font: latin-serif,size:12pt,lang:"en",region: "GB",top-edge:1em,bottom-edge:0pt,hyphenate:false); set par(first-line-indent: 0pt, justify:false,leading:15.6pt,spacing:18pt)
  set heading(numbering:none); show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:22pt,below:15.6pt,sticky:true); show heading.where(level:2): set text(style:"italic")
  show heading.where(level:3): set text(weight:"regular",style:"italic"); show heading.where(level:4): set text(weight:"regular")
  show heading.where(level:5): set text(weight:"regular",style:"italic"); show heading.where(level:6): set text(weight:"regular")
  set figure(numbering:"1",gap:5pt); set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top); show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left,it)); show figure: set block(above:18pt,below:18pt)
  set table(align:left+top,inset:(x:4pt,y:5pt),stroke:0.5pt+black); show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)"); show math.equation.where(block:true): set block(above:16pt,below:16pt)
  show footnote.entry: set text(size:10pt); show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(clearance:18pt,gap:5pt); set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if get("line_numbers",default:true)
  show raw: set par.line(numbering:none); show figure: set par.line(numbering:none)
  show footnote.entry: set par.line(numbering:none)
  show footnote.entry:e=>context if mode!="figures-file" and not query(<infr-endnote>).any(m=>m.value.loc==e.note.location()) and not query(<bmc-cell-note-source>).any(m=>m.value==e.note.location()){e}
  set footnote.entry(separator:none)
  let native-endnote(f)={
    counter("infr-endnote").step()
    context{let n=numbering("a",counter("infr-endnote").get().first()); [#super(n)#metadata((mark:n,loc:f.location(),body:f.body))<infr-endnote>]}
  }
  show footnote:f=>if mode!="figures-file"{native-endnote(f)}else{none}
  show: oni-figures.with(layout:p=>if p.kind==table{
    p.words;p.captions
    table-notes(p.body,note:p.note)
    p.translated;p.footnotes
  }else{oni-figure-layout(p)} )
  let record-art(f)=context{
    let p=oni-parts(f)
    let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes,origin:f.location(),raw-number:f.numbering))<infr-art>])
    if is-main and f.kind==image{block(width:100%,[#f.supplement #if n!=none{n} is supplied separately.])}
  }
  let record-bare(t)=pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none,origin:none,raw-number:none))<infr-art>])
  let art-dest(kind,n)=label("infr-art-"+(if kind==image{"figure"}else{"table"})+"-"+str(n))
  show ref:r=>context{
    let e=r.element
    let entries=query(<infr-art>).map(x=>x.value).filter(x=>x.origin!=none and e!=none and x.origin==e.location())
    if is-main and entries.len()>0 and e.func()==figure and entries.first().n!=none{
      let item=entries.first()
      let name=if r.supplement==auto{item.supplement}else{r.supplement}
      link(art-dest(item.kind,item.n),[#if name!=none{[#name ]}#item.n])
    }else{r}
  }
  let replay(kind,graphics:false)=context for (i,p) in query(<infr-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    if p.n!=none{pdf.artifact([#metadata(none)#art-dest(kind,p.n)])}
    let cap=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if cap!=none{block(width:100%,sticky:true,cap)}
      table-notes(p.body,note:p.note)
    }else if graphics{
      align(center,p.body)
      if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}
    }else{
      if cap!=none{block(width:100%,cap)}
      if p.note!=none{block(p.note)}
    }
    if not graphics{if p.translated!=none{block(p.translated)};p.footnotes}
  }
  if mode=="graphical-abstract-file"{set figure(numbering:none,supplement:none);part("graphical-abstract","Graphic Abstract")}
  else if mode=="figures-file"{
    {show:oni-figures;show figure.where(kind:image):record-art;set heading(bookmarked:false,outlined:false);show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,table):none;show footnote:none;
    for k in ("introduction","methods","results","body","discussion","conclusions","tables","figures"){if has(k){slot(k)}}}
    replay(image,graphics:true)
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
      for (key,title) in abs-parts {if has(key) { [#strong(title) #slot(key)]; parbreak() }}
    }
  }
  if has("trial-registration"){[*Trial registration:* #slot("trial-registration")];parbreak()}
  if meta.keywords_list.len()>0 { [*Keywords:* #meta.keywords_list.join(", ")]; parbreak() }
  {
  show figure.where(kind:image).or(figure.where(kind:table)):f=>if is-main{record-art(f)}else{f}
  show table:t=>if is-main{record-bare(t)}else{t}
  let ordered = (("introduction","Background"),)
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
  let nodes=if has("body"){doc.at("children",default:(doc,))}else{()}
  let matches(n)=if n.func()==heading and n.depth==1{match-head(n)}else{()}
  let represented=nodes.map(matches).flatten()
  let emitted=()
  let emit(k,t)={
    part(k,t)
    if k=="methods" and has(ai-slot){part(ai-slot,"Use of generative AI")}
  }
  if represented.len()==0{
    for (k,t) in ordered.slice(0,3){emit(k,t)}
    if has("body"){doc;parbreak()}
    for (k,t) in ordered.slice(3){emit(k,t)}
  }else{
    for n in nodes{
      let matched=matches(n)
      if matched.len()>0{
        let at=calc.min(..matched.map(k=>keys.position(x=>x==k)))
        for (k,t) in ordered.slice(0,at){
          if k not in represented and k not in emitted and has(k){emit(k,t);emitted.push(k)}
        }
      }
      n
      for k in matched{
        if k not in emitted and has(k){slot(k);parbreak()}
        if k=="methods" and k not in emitted and has(ai-slot){part(ai-slot,"Use of generative AI")}
      }
      emitted+=matched
    }
    for (k,t) in ordered{if k not in emitted and (has(k) or k=="methods" and has(ai-slot)){emit(k,t)}}
  }
  if is-main{slot("tables");slot("figures")}
  }
  part("abbreviations","List of abbreviations")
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
  let available-decls=decls.filter(item=>item.first()!="authors-information" or named and (has("authors-information") or "authors-information" in na or "Authors’ information" in na))
  if available-decls.len()>0 {heading(numbering:none)[Declarations]}
  for (k,title,private) in available-decls {
    heading(level:2,numbering:none,title)
    let statement = if named { k } else { "anonymous-" + k }
    if has(statement) {slot(statement)} else if not named and private {[Withheld for anonymous review.]} else if k in na or title in na {[Not applicable]}
    parbreak()
  }
  context if query(<infr-endnote>).len()>0 or has("endnotes"){
    heading(numbering:none)[Endnotes]
    if has("endnotes"){slot("endnotes");parbreak()}
    let notes=query(<infr-endnote>).map(m=>m.value)
    if notes.len()>0{notes.map(e=>[#super(e.mark) #e.body]).join([; ]);parbreak()}
  }
  if has("bibliography") or has("bib_manual") {
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16pt)}else{slot("bib_manual")}
  }
  if is-main{
    context if query(<infr-art>).any(m=>m.value.kind==image) or has("figure-legends"){heading(numbering:none)[Figure legends];replay(image);if has("figure-legends"){slot("figure-legends")}}
    context if query(<infr-art>).any(m=>m.value.kind==table){heading(numbering:none)[Tables];replay(table)}
  }else{part("figure-legends","Figure legends");part("tables","Tables");part("figures","Figures")}
  if has("graphical-abstract"){if is-main{[Graphic Abstract is supplied separately.]}else{set figure(numbering:none,supplement:none);part("graphical-abstract","Graphic Abstract")}}
  if not is-main{part("appendix","Supplementary material")}
  else if has("appendix"){
    let lang=meta.at("lang",default:"en")
    let message=if lang in ("zh-TW","zh-HK","zh-Hant"){[補充材料另交。]}else if meta.at("lang_code",default:"en")=="zh"{[补充材料另交。]}else{[Supplementary material is supplied separately.]}
    block(width:100%,above:6pt,below:6pt,text(style:"italic",message))
  }
  }
}
