#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let notes-of(c)=if c==none{()}else if c.func()==footnote{(c.body,)}else{c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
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

  let available(k) = has(s(k))
  let selected-file=g("document_part",d:"review-copy")
  let mode=selected-file
  let named = not meta.is_blind
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: if has(title) {title} else {"Untitled manuscript"}, author: if mode in ("title","review-copy","manuscript","cover"){authors.map(a => a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let review-leading=15.6pt
  let section-gap=calc.max(6pt,review-leading)
  set par(first-line-indent:0pt,leading:review-leading,spacing:review-leading,justify:false)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:false) and mode in ("manuscript","review-copy")
  set heading(numbering:none)
  show heading: set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading: set block(width:100%,above:24pt,below:section-gap,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic",size:11pt)
  show heading.where(level:3):set text(weight:"regular",style:"italic",size:11pt)
  show heading.where(level:4):set text(weight:"regular",size:10pt)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  set table(align:left+top,inset:(x:4pt,y:4pt),fill:none)
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show raw.where(block:true): oni-raw-block
  show footnote.entry:e=>context{if not query(<bmc-cell-note-source>).any(m=>m.value==e.note.location()){e}}
  show: oni-figures.with(layout:p=>if p.kind==table{
    p.words;p.captions;table-notes(p.body,note:p.note);p.translated;p.footnotes
  }else{oni-figure-layout(p)})

  let first-title(t:title) = {
    if has(t) { block(width:100%,below:section-gap,sticky:true,align(center,strong(t))) }
  }
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let abstract() = {
    let parts=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if available("abstract") or available("abstract-objective") or parts.any(x=>available(x.first())){
      heading(numbering:none)[Abstract]
      for (k,label) in parts{
        let raw=if k=="abstract-background"{(s("abstract"),s("abstract-objective")).filter(has).join([ ])}else{none}
        if available(k) or has(raw){block(width:100%)[*#label:* #if has(raw){raw;[ ]}#s(k)]}
      }
    }
    section("Trial registration",if named{"trial-registration"}else{"trial-registration-blind"})
    section("Plain English summary","plain-english-summary")
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let ident() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    if authors.len()>0 {
      block(width:100%,authors.map(a => [#a.name#if affiliations(a).len()>0 {super(affiliations(a).map(u=>str(all-aff.position(v=>v==u)+1)).join(","))}]).join([, ]))
      for (i,a) in all-aff.enumerate() {block([#super(str(i+1)) #a])}
      for a in authors{
        for (label,key) in (([Present address],"present_address"),([Author note],"note"),([Department],"department"),([Location],"location"),([Telephone],"phone")){
          if has(a.at(key,default:"")){block([#a.name, #label: #a.at(key)])}
        }
      }
      let primary=authors.find(a=>a.at("corresponding",default:false))
      if primary==none{primary=authors.find(a=>has(a.at("email",default:"")))}
      for a in authors.filter(a=>has(a.at("email",default:"")) or a.at("corresponding",default:false) or has(a.at("orcid",default:"")) or has(a.at("address",default:""))) {
        block([#a.name#if a==primary{[ (Corresponding author)]}#if has(a.at("email",default:"")){[: #a.email]}])
        if has(a.at("address",default:"")){block(a.address)}
        if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      }
    }
    if has(g("correspondence_address")){block([Correspondence address: #g("correspondence_address")])}
    if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}
    if has(g("word_count")) { block([Word count: #g("word_count")]) }
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if available("bibliography") {
        render-bib(s("bibliography"),size:12pt,leading:review-leading,entry-spacing:review-leading,hanging-indent:.5in)
      } else { s("bib_manual") }
    }
  }
  let appendix() = {
    let material=s("appendix")
    if not has(material) {return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let count=calc.max(1,cuts.len())
    for i in range(count) {
      if i>0{pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1): h=>block(width:100%,above:24pt,below:section-gap,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0 {heading(level:1,[Appendix])}
        pieces.slice(start,end).join()
      }
    }
  }
  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    appendix()
    s("supplement")
    if available("supplementary"){parbreak();s("supplementary")}
    section("Supplementary file captions","supplementary-caption")
  }
  let capture(body)={
    show figure.where(kind:image): f=>context{
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<artwork-export>])
      }
    }
    show table:t=>none
    show figure.where(kind:table):none
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-source-note>])}
    pdf.artifact(body)
  }
  let artwork(legends:false)=context{
    for (i,x) in query(<artwork-export>).map(m=>m.value).enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      if not legends{align(center,x.body)}
      if x.n!=none or x.title!=none{block(width:100%,above:6pt,sticky:true,[#x.supplement #x.n. #if x.title!=none{x.title}])}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let figures-only(body)={
    show figure.where(kind:image):set figure(alt:"Figure supplied separately")
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      block(width:100%,breakable:true,{
        if p!=none{block(width:100%,sticky:true,p.captions);if p.note!=none{p.note};p.footnotes}
        else if f.caption!=none{block(width:100%,sticky:true,f.caption)}
        text(style:"italic",[Figure supplied as a separate artwork file.])
      })
    }
    body
  }
  let ai-slot=if named{"ai-declaration"}else{"ai-declaration-blind"}
  let body-with-ai()={
    let body=s("body")
    let pieces=if has(body) and body.has("children"){body.children}else if has(body){(body,)}else{()}
    let in-methods=false
    let emitted=false
    for part in pieces{
      if part.func()==heading and part.depth==1{
        if in-methods{section("Use of generative AI",ai-slot);emitted=true}
        in-methods=part.body in ([Methods],[Method],[Materials and methods],[Materials and Methods])
      }
      part
    }
    if in-methods or not emitted{section("Use of generative AI",ai-slot)}
  }
  let declarations()={
    let items=(("ethics","Ethics approval and consent to participate",false,"ethics-blind"),("consent-publication","Consent for publication",false,"consent-blind"),("data-availability","Availability of data and materials",false,"data-availability-blind"),("conflicts","Competing interests",true,""),("funding","Funding",true,""),("author-contributions","Authors’ contributions",true,""),("acknowledgements","Acknowledgements",true,""),("authors-information","Authors’ information",true,""))
    let na=str(g("not_applicable_declarations")).split(regex("\s*;\s*"))
    heading(numbering:none)[Declarations]
    for (k,label,private,safe) in items{
      if (named or not private) and (k!="authors-information" or available(k)){
        heading(level:2,numbering:none,label)
        if named and available(k){s(k)}else if not named and safe!="" and available(safe){s(safe)}
        else if (named or not private) and (label in na or k in na){[Not applicable]}
        parbreak()
      }
    }
  }
  if mode=="title"{first-title();if named{ident()}}
  else if mode=="cover"{first-title(t:[Cover letter]);first-title();if named{ident();s("cover-letter")}}
  else if mode=="supplement"{suppl();refs()}
  else if mode in ("figures","captions"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<hidden-source-note>).any(m=>m.value==e.note.location()){e}}
    if mode=="captions"{section("Additional figure captions","figure-legends")}
    capture({s("body");s("tables");s("figures")})
    artwork(legends:mode=="captions")
  }
  else{
    first-title()
    if named{ident()}
    abstract()
    let doc()={body-with-ai();s("tables");s("figures")}
    if mode=="manuscript"{figures-only(doc())}else{doc()}
    section("List of abbreviations","abbreviations")
    declarations()
    refs()
    section("Figure legends","figure-legends")
    if mode=="review-copy"{
      if ("appendix","supplement","supplementary","supplementary-caption").any(available){pagebreak(weak:true);suppl()}
      if named{section("Cover letter","cover-letter")}
    }else{
      if ("appendix","supplement","supplementary","supplementary-caption").any(available){block([Supplementary material is submitted separately.])}
      if named and available("cover-letter"){block([The cover letter is submitted separately.])}
    }
  }
}
