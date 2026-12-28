#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, "", [], [ ])
  let selected-file=g("document_part",d:"manuscript")
  let mode=selected-file
  let named = not meta.is_blind and mode in ("title","review-copy","cover","accepted","manuscript")
  let authors = if named { g("authors",d:()) } else { () }
  let title = g("title")
  let aff(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else {u.at("name",default:"")}).filter(has).dedup()
  let units = authors.map(aff).flatten().dedup()
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:8.7pt,spacing:12pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:3): set text(weight:"regular",style:"italic")
  show heading.where(level:4): set text(weight:"regular",style:"italic")
  show heading: set par(first-line-indent:0pt,leading:8.7pt,spacing:12pt)
  show heading: set block(width:100%,above:20pt,below:8.7pt,sticky:true)
  show figure.caption: set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure(gap:8pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true): oni-raw-block
  let section(t,k) = {
    if has(s(k)) {
      heading(numbering:none,t)
      s(k)
      parbreak()
    }
  }
  let front-title(t:title) = if has(t) {block(width:100%,above:0pt,below:8.7pt,sticky:true,align(left,strong(t)))}
  let authors-block() = {
    set par(first-line-indent:0pt)
    for a in authors {
      let ids = aff(a).map(u=>str(units.position(v=>v==u)+1))
      block(width:100%,sticky:true,[#a.name#if ids.len()>0 {super(ids.join(","))}])
      if a.at("corresponding",default:false) {block([Corresponding author])}
      for field in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:"")) {
        if has(field) {block(field)}
      }
    }
    for (i,u) in units.enumerate() {block([#super(str(i+1)) #u])}
  }
  let keywords() = {
    if meta.keywords_list.len()>0 {block(width:100%,above:8.7pt,[Keywords: #emph(meta.keywords_list.sorted(key:x=>lower(x)).join(", "))])}
  }
  let abstract-block() = {
    section("Abstract","abstract")
    keywords()
  }
  let private() = {
    section("Acknowledgements","acknowledgements")
    section("Author contributions","author-contributions")
    section("Author note","author-note")
    if ("ethics","consent-participate","consent-publication","conflicts","funding","data-availability","ai-declaration").any(k=>has(s(k))) {
      heading(numbering:none)[Statements and Declarations]
      let dec(t,k) = if has(s(k)) {heading(level:2,numbering:none,t);s(k);parbreak()}
      dec("Ethical considerations","ethics")
      dec("Consent to participate","consent-participate")
      dec("Consent for publication","consent-publication")
      dec("Declaration of conflicting interest","conflicts")
      dec("Funding","funding")
      dec("Data availability","data-availability")
      dec("AI use statement","ai-declaration")
    }
  }
  let public() = {

  }
  let refs() = if has(s("bibliography")) or has(s("bib_manual")) {
    
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}
    else {s("bib_manual")}
  }
  let appendix() = if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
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
    let contents=s("appendix")
    let nodes=contents.fields().at("children",default:(contents,))
    if not nodes.any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))) {
      heading[Appendix]
    }
    contents
  }
  let note-counter=counter("aag-note")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context {
    note-counter.step()
    context {
      let n=note-counter.get().first()
      [#metadata((n:n,body:f.body))<aag-note>#link(label("aag-"+str(n)),super(str(n)))]
    }
  }
  let notes()=context {
    let entries=query(<aag-note>).map(v=>v.value)
    if entries.len()>0 or has(s("endnotes")){
      heading(numbering:none)[Endnotes]
      for e in entries{block(width:100%,[#metadata(none)#label("aag-"+str(e.n))#super(str(e.n)) #e.body])}
      if has(s("endnotes")){s("endnotes")}
    }
  }
  let record-bare(t,export:false)=context {
    pdf.artifact([#metadata((kind:table,n:t.location(),supplement:[Table],body:t,title:none,translated:none,note:none,raw:true))<display-record>])
    if not export{pdf.artifact(block(width:100%,[Uncaptioned table — add a caption before submission. The original is in the Tables export.]))}
  }
  let record(f,k,export:false) = context {
    let p=oni-parts(f)
    if p!=none and f.kind==k {
      let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
      let number=numbering(f.numbering,n)
      [#metadata((kind:f.kind,n:number,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note))<display-record>]
      if not export {
        block(width:100%,above:6pt,below:6pt,align(left,[INSERT #f.supplement #number#if p.title!=none{[: #p.title]} — select #if f.kind==table{[Tables]}else{[Figures]} under Export file for the separate file.]))
      }
    }
  }
  let displays(k)={
    {
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
      show text:_=>[]
      show heading:_=>[]
      show math.equation:_=>[]
      show footnote:_=>[]
      show footnote.entry:_=>[]
      show ref:_=>[]
      show figure.where(kind:image):set figure(alt:"Separate illustration")
      show figure.where(kind:table):set figure(alt:"Separate table")
      show figure.where(kind:image).or(figure.where(kind:table)):f=>record(f,k,export:true)
      show table:t=>if k==table{record-bare(t,export:true)}else{[]}
      s("body")
      if k==image{s("figures")}else{s("tables")}
      appendix()
    }
    context {
      let all=query(<display-record>).map(v=>v.value)
      let selection=calc.max(0,int(calc.floor(g("display_index",d:0))))
      let items=if selection==0{all}else{all.slice(calc.min(selection - 1,all.len()),calc.min(selection,all.len()))}
      for (i,x) in items.enumerate(){
        if i>0 {pagebreak(weak:true)}
        let caption=if x.title!=none{block(width:100%,sticky:k==table,[#x.supplement #x.n. #x.title])}
        if k==table{caption}
        x.body
        if k==image{caption}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
      }
      if selection==0 {
        show figure.where(kind:image):set figure(alt:"Illustration already included above")
        show figure.where(kind:table):set figure(alt:"Table already included above")
        show figure.where(kind:image).or(figure.where(kind:table)):_=>[]
        show table:_=>[]
        if k==image {s("figures")}else{s("tables")}
      }
    }
  }
  let legends()=context {
    let all=query(<display-record>).map(x=>x.value).filter(x=>x.kind==image)
    if all.len()>0 or has(s("figure-legends")){
      heading(numbering:none)[Figure captions]
      for v in all{
        if v.title!=none{block([#v.supplement #v.n. #v.title])}
        if v.translated!=none{block(v.translated)}
        if v.note!=none{block(v.note)}
      }
      if has(s("figure-legends")){s("figure-legends")}
    }
  }
  let notice(k,t) = if has(s(k)) {
    block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  }
  if mode=="title" {
    set par(spacing:8pt,leading:6pt)
    show heading: set block(above:12pt,below:6pt)
    front-title()
    if named {authors-block()}
    if has(g("word_count")) {block([Word count: #g("word_count")])}
    if named {private()}
  }
  else if mode=="figures" {front-title(t:[Figures]);displays(image)}
  else if mode=="tables" {front-title(t:[Tables]);displays(table)}
  else if mode=="cover" {front-title(t:[Cover letter]);front-title();if named {authors-block();s("cover-letter")}}
  else if mode=="supplement" {front-title(t:[Supplementary material]);front-title();s("supplement");refs()}

  else {
    front-title()
    if named {authors-block()}
    if has(g("word_count")) {block([Word count: #g("word_count")])}
    abstract-block()
    {
      show figure.where(kind:image):set figure(alt:"Illustration submitted separately") if mode=="accepted"
      show figure.where(kind:table):set figure(alt:"Table submitted separately") if mode=="accepted"
      show figure.where(kind:image).or(figure.where(kind:table)):f=>if mode=="accepted"{record(f,f.kind)}else{f}
      show table:t=>if mode=="accepted"{record-bare(t)}else{t}
      s("body")
      if mode!="accepted"{section("Figures","figures");section("Tables","tables")}
      else{notice("figures",[Figures are submitted separately. Select Figures under Export file.]);notice("tables",[Tables are submitted separately. Select Tables under Export file.])}
    }
    if named {private()}
    public()
    notes()
    refs()
    if named{section("Author biography","biography")}
    {
      show figure.where(kind:image):set figure(alt:"Illustration submitted separately") if mode=="accepted"
      show figure.where(kind:table):set figure(alt:"Table submitted separately") if mode=="accepted"
      show figure.where(kind:image).or(figure.where(kind:table)):f=>if mode=="accepted"{record(f,f.kind)}else{f}
      show table:t=>if mode=="accepted"{record-bare(t)}else{t}
      // Collect before displaying the appendix so the captions section precedes it.
      if mode=="accepted"{legends()}else{section("Figure captions","figure-legends")}
      appendix()
    }

    if mode=="review-copy" {
      section("Supplementary material","supplement")
      if named {section("Cover letter","cover-letter")}

    } else {
      notice("supplement",[Supplementary material is submitted separately. Select Supplementary material under Export file to export it.])
      notice("cover-letter",[The cover letter is a separate file. Select Cover letter under Export file to export it.])

    }
  }
}
