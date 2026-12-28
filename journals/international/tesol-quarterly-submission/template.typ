#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title","review-copy","cover","biography", "manuscript")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: title, author: authors.map(a => a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:1):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:2):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:3):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:6):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:1):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:6):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set align(left)
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): it=>strong([#it.body. ])
  show heading.where(level:5): it=>strong(emph([#it.body. ]))
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt,sticky:true)
  show figure.caption: it => context if it.kind in (table,image) {
    block(width:100%,sticky:true,{
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
      align(left,[#strong[#it.supplement#if it.numbering!=none{[ #it.counter.display(it.numbering)]}]#linebreak()#emph(it.body)])
    })
  } else {it}
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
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
    for a in authors {
      block(width:100%,sticky:true,strong(a.name))
      for field in (affiliations(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")) {
        if has(field) { block(field) }
      }
      if a.at("corresponding",default:false) { block([Corresponding author]) }
    }
    if has(g("word_count")) { block([Word count: #g("word_count")]) }
    if has(g("short_title")) { block([Short title: #g("short_title")]) }
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let notice(c)=block(width:100%,above:8pt,below:8pt,text(size:10pt,style:"italic",c))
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
  let private() = {
    section("Acknowledgments","acknowledgements")
    section("Author contributions","author-contributions")
    section("Ethical considerations","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Declaration of conflicting interest","conflicts")
    section("Funding","funding")
    section("Data availability","data-availability")
    section("AI use statement","ai-declaration")
    section("Permissions","permissions")
    section("Trial registration","trial-registration")
  }
  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    s("supplement")
    
  }

  let appendix() = {
    let material=s("appendix")
    if has(material) {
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
          set figure(numbering:n=>[#letter#n])
          set math.equation(numbering:n=>[(#letter#n)])
          show heading.where(level:1): it=>block(width:100%,above:12pt,below:15.6pt,sticky:true,align(center,[#strong[Appendix#if count>1{[ #letter]}]#linebreak()#if it.body!=[Appendix]{strong(it.body)}]))
          if cuts.len()==0 {heading(level:1,[Appendix])}
          flow(pieces.slice(start,end).join(),levels:(4,5))
        }
      }
    }
  }

  set footnote.entry(separator:none) if mode in ("figures","tables","figure-captions")
  show footnote.entry:e=>context if not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let artwork(k,legends:false)={
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
        let p=oni-parts(f)
        if p!=none and f.kind==k{
          let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
          pdf.artifact([#metadata((raw:false,body:p.body,n:n,supplement:f.supplement,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes,alt:f.at("alt",default:none)))<export-art>])
        }
      }
      show table:t=>if k==table{context{pdf.artifact([#metadata((raw:true,body:t))<export-art>])}}
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact([#s("body") #s("tables") #s("figures")])
    }
    counter(footnote).update(0)
    context for (i,x) in query(<export-art>).map(m=>m.value).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if x.raw{x.body;continue}
      if legends{
        block(width:100%,above:8pt,[#if x.n!=none{strong([#x.supplement #x.n. ])}#x.title])
      }else{
        figure(x.body,kind:k,supplement:x.supplement,numbering:if x.n==none{none}else{n=>x.n},caption:x.title,alt:x.alt)
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  if mode=="title" {first-title();if named{ident();private()}}
  else if mode=="supplement" {suppl();appendix();if available("supplement") or available("appendix"){refs()}}
  else if mode=="abstract" {abstract()}
  else if mode=="cover" {first-title(t:[Cover letter]);if named{ident();s("cover-letter")}}
  else if mode=="appendix" {appendix();if available("appendix"){refs()}}
  else if mode=="figures" {first-title(t:[Figures]);artwork(image)}
  else if mode=="tables" {first-title(t:[Tables]);artwork(table)}

  else {
    first-title()
    if named{ident()}
    abstract()
      flow(s("body"),levels:(4,5))

    if named{private()}
    refs()
    if mode=="review-copy" {
      section("Tables","tables")
      section("Figures","figures")
      appendix()
      section("Supplementary material","supplement")
    } else {
      if available("appendix"){notice([Appendix content is not included in this main export. Select Separate appendix for submission to export it.])}
      if available("supplement"){notice([Supplementary material is not included in this main export. Select Supplementary material to export it separately.])}
      if available("tables"){notice([Tables in the separate Tables section are not included in this main export. Select Separate tables to export them.])}
      if available("figures"){notice([Figures in the separate Figures section are not included in this main export. Select Separate figures to export them.])}

    }

  }
}
