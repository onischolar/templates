#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let selected-file=g("document_part",d:"manuscript")
  let mode=selected-file
  let end-ack=false
  let named = not meta.is_blind and mode in ("manuscript","review-copy","title","cover")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: if has(title) {title} else {"Untitled manuscript"}, author: if mode in ("title","review-copy","biography","manuscript"){authors.map(a => a.name)}else{()})
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading: set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading: set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  set figure.caption(position:top)
  show figure.caption:it=>context{
    if it.kind in (table,image){block(width:100%,sticky:true,align(left,[#strong[#it.supplement #it.counter.display(it.numbering)]#linebreak()#emph(it.body)]))}else{it}
  }
  set table(align:left+top,inset:(x:4pt,y:4pt),fill:none)
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) { block(width:100%,below:15.6pt,sticky:true,align(center,strong(t))) }
  }
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let abstract() = {
    section("Abstract","abstract")
    if meta.keywords_list.len()>0 { block([#emph[Keywords:] #meta.keywords_list.join("; ")]) }
    
  }
  let ident() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)

    if authors.len()>0 {
      block(width:100%,authors.map(a => [#a.name#if affiliations(a).len()>0 {super(affiliations(a).map(u=>numbering("a",all-aff.position(v=>v==u)+1)).join(","))}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){footnote(a.note)}]).join([, ]))
      for (i,a) in all-aff.enumerate() {block([#super(numbering("a",i+1)) #a])}
      let print-orcid=true
      for a in authors.filter(a=>has(a.at("email",default:"")) or a.at("corresponding",default:false) or (print-orcid and has(a.at("orcid",default:"")))) {
        block([#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#if has(a.at("email",default:"")){[: #a.email]}])
        if has(a.at("address",default:"")){block(a.address)}
        if print-orcid and has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      }
    }
    if has(g("correspondence_address")){block([Correspondence address: #g("correspondence_address")])}
    if has(g("word_count")) { block([Word count: #g("word_count")]) }
    if has(g("short_title")) { block([Short title: #g("short_title")]) }
    section("Contact details","contact-details")
    section("Author note","author-note")
    section("Present address details","present-address")
  }
  let ai-statement()={
    let keys=if meta.is_blind{("ai-declaration-blind",)}else{("ai-declaration","ai-declaration-blind")}
    let declarations=keys.map(s).filter(x=>x not in (none,"",[],[ ]))
    if declarations.len()>0{
      heading(numbering:none)[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process]
      declarations.first();parbreak()
    }
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if available("bibliography") {
        render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
      } else { s("bib_manual") }
    }
  }
  let flow(x,levels:()) = {
    if has(x) { if levels.len()>0 { oni-run-in-headings(x,levels:levels) } else {x} }
  }
  let private()={
    section("Acknowledgments","acknowledgements")
    section("CRediT authorship contribution statement","author-contributions")
    if available("conflicts"){section("Declaration of competing interests","conflicts")}else if g("conflict_status",d:"unspecified")=="none"{heading(numbering:none)[Declaration of competing interests];[The authors declare no competing interests.]}
    section("Funding","funding")
    section("Data sharing statement","data-availability")
  }
  let method-statements()={
    for (label,pk,bk) in (("Ethical approval","ethics","ethics-blind"),("Informed consent","consent-participate","consent-blind"),("Study registration","preregistration","preregistration-blind"),("Deviations from preregistration","registration-deviations","registration-deviations-blind")){
      let value=if named and available(pk){s(pk)}else{s(bk)}
      if has(value){block(width:100%,above:8pt,[#strong(label): #value]);parbreak()}
    }
    if named{section("Consent for publication","consent-publication")}
  }
  let body-methods()={
    let body=s("body")
    let parts=if has(body){body.at("children",default:(body,))}else{()}
    let target=parts.position(x=>x.func()==heading and lower(number-text(x.body)) in ("method","methods","materials and methods","methodology","materials & methods"))
    if target!=none{
      let depth=parts.at(target).depth
      let later=range(target+1,parts.len()).find(i=>parts.at(i).func()==heading and parts.at(i).depth<=depth)
      let stop=if later==none{parts.len()}else{later}
      flow(parts.slice(0,stop).join());method-statements();flow(parts.slice(stop).join())
    }else{
      flow(body)
      if (("ethics","consent-participate","consent-publication","preregistration","registration-deviations").any(available) and named) or ("ethics-blind","consent-blind","preregistration-blind","registration-deviations-blind").any(available){heading(numbering:none)[Methods statements];method-statements()}
    }
  }
  let appendix() = {
    let material=s("appendix")
    if not has(material) {return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let count=calc.max(1,cuts.len())
    for i in range(count) {
      pagebreak(weak:true)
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
        show heading.where(level:1): h=>block(width:100%,above:24pt,below:15.6pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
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
    s("supplement");s("supplementary")
    section("Supplementary file captions","supplementary-caption")
  }

  let collect(content,images:true,tables:false,move:false,source-only:false,tail:false)={
    show figure:f=>context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<jcbs-art>])
      if not source-only{
        if move{block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement#if n!=none{[ #n]} #if tail and f.kind==table{[appears after the references.]}else{[supplied separately.]}]))}else{f}
      }
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<jcbs-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,if tail{[Table appears after the references.]}else{[Table supplied separately.]}))}
      ])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<jcbs-source-note>])}
        pdf.artifact(content)
      }else{content}
    }else{content}
  }
  let art(kind,display:false)=context{
    let items=query(<jcbs-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not display and kind==image and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      if display{
        if kind==table or i>0{pagebreak(weak:true)}
        if kind==table and x.n==none and x.caption==none{x.body}
        else{figure(x.body,kind:kind,caption:x.caption,numbering:if x.n==none{none}else{_=>x.n},alt:x.alt)}
      }else if kind==image and x.caption!=none{block(width:100%,below:15.6pt,[#strong[Figure#if x.n!=none{[ #x.n]}.] #x.caption])}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
    if kind==image{section("Additional figure captions","figure-legends")}
  }
  let content()={s("introduction");body-methods();s("figures");s("tables")}
  let all-content()={content();appendix()}
  if mode=="title"{first-title();if named{ident();private()}}
  else if mode=="cover"{first-title(t:[Cover letter]);first-title();if named{ident();s("cover-letter")}}
  else if mode=="highlights"{first-title(t:[Highlights]);s("highlights")}
  else if mode=="registration-copy"{first-title(t:[Registration documentation]);s("registration-copy")}
  else if mode=="response"{first-title(t:[Response to reviewers]);s("response-to-reviewers")}
  else if mode=="supplement"{suppl();if available("supplement") or available("supplementary") or available("supplementary-caption"){refs()}}
  else if mode in ("figures","captions","tables"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context if not query(<jcbs-source-note>).any(m=>m.value==e.note.location()){e}
    collect(all-content(),images:mode!="tables",tables:mode=="tables",source-only:true)
    if mode=="tables"{art(table,display:true)}else{art(image,display:mode=="figures")}
  }
  else{
    first-title();if named{ident()}
    abstract()
    collect(content(),images:false,tables:true,move:true,tail:true)
    if available("data-availability-blind"){section("Data availability","data-availability-blind")}
    if named and mode=="review-copy"{private()}
    ai-statement();refs();art(table,display:true);appendix()
    section("Additional figure captions","figure-legends")
    if mode=="review-copy"{
      section("Highlights","highlights")
      section("Registration documentation","registration-copy")
      section("Response to reviewers","response-to-reviewers")
      if available("supplement") or available("supplementary") or available("supplementary-caption"){pagebreak(weak:true);suppl()}
      if named{section("Cover letter","cover-letter")}
    }else{
      if named and ("acknowledgements","funding","data-availability","conflicts","author-contributions").any(available){block(width:100%,[Author information and data sharing statement are supplied on the separate title page.])}
      for (label,key) in (([Highlights are supplied separately.],"highlights"),([Registration documentation is supplied separately.],"registration-copy"),([Response to reviewers is supplied separately.],"response-to-reviewers"),([Supplementary material is supplied separately.],"supplement"),([Supplementary material is supplied separately.],"supplementary"),([Supplementary captions are supplied with the supplementary material.],"supplementary-caption")){
        if available(key){block(width:100%,above:6pt,label)}
      }
      if named and available("cover-letter"){block(width:100%,above:6pt,[The cover letter is supplied separately.])}
    }
  }
}
