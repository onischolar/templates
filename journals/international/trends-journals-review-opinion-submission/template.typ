#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("funding","ai-declaration","competing-interests") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")))
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let part=g("document_part",d:"main")
  let line-enabled=g("line_numbers",d:true) and part in ("main","preview")
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center)
  set par.line(numbering:if line-enabled{"1"}else{none},numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set text(font:latin-serif,hyphenate:false,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:20pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"normal")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt)
  set table(stroke:(x:none,y:1pt),inset:(x:4pt,y:4pt))
  let source-art(content, main:false, tables:true) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if f.kind==table and not tables{f;return}
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if main{block(width:100%,above:6pt,below:6pt,if n==none{[An item is supplied separately.]}else if f.kind==table{[#f.supplement #n is supplied separately.]}else{[#f.supplement #n is supplied as a separate file.]})}
      }
    }
    show image:i=>{pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:[]))<export-art>]);if main{block(above:6pt,below:6pt,[An unnumbered figure is supplied separately.])}}
    show table:t=>if not tables{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>#if main{block(above:6pt,below:6pt,[An unnumbered table is supplied separately.])}])}
    if main{content}else{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let sym(n)=numbering("a",n)
  let table-body(body,after:[])=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=sym(counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    after
    context {
      let notes=query(selector(<export-table-note>).after(start).before(here()))
      for m in notes{
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
      if notes.len()>0{counter(footnote).update(n=>calc.max(0,n - notes.len()))}
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if not p.above{v(6pt,weak:true);p.captions}else{[]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{table-body(oni-figure-layout(p))}
  })
  let separate-art(kind, legends:false, items: none)=context {
    let items=if items==none{query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)}else{items}
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      let captions={if caption!=none{block(width:100%,above:6pt,caption)};if x.translated!=none{block(x.translated)}}
      if not legends and kind==table{
        if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
        if x.translated!=none{block(width:100%,below:4pt,x.translated)}
        table-body(x.body)
      }else if legends{
        captions
        if x.note!=none{block(x.note)}
      }else{
        table-body(align(center,x.body))
      }
      if kind==table and x.note!=none{block(x.note)}
      if kind==table or legends{x.footnotes}
    }
  }
  let title()=block(width:100%,above:6pt,below:12pt,align(center,{set par(justify:false);text(weight:"bold",size:12pt,meta.title)}))
  let identities()=if not meta.is_blind {
    if a.len()>0{
      block(width:100%,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("equal_contribution",default:false){super("#")}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote(x.note)}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u.name])}
      if a.any(x=>x.at("equal_contribution",default:false)){block([#text("#") These authors contributed equally.])}
      for x in a{
        if x.at("corresponding",default:false) and has(x.at("email",default:"")){block([#text("*")Correspondence: #link("mailto:"+x.email,x.email) (#x.name).])}
        if has(x.at("address",default:"")) and not units(x).any(u=>x.address in (u.name,u.at("name_en",default:""))){block([#x.name: #x.address])}
        if has(x.at("present_address",default:"")){block([Present address (#x.name): #x.present_address])}
        if has(x.at("orcid",default:"")){block([#x.name: #x.orcid])}
      }
    }
    if has(g("correspondence")){block(g("correspondence"))}
    sec("author-note",[Author notes])
    sec("social-media",[Author profiles])
  }
  let front()={
    title();identities()
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(s("abstract")){heading(numbering:none)[Abstract];if part=="main" and not g("review_inline_figures",d:false){source-art(s("abstract"),main:true,tables:false)}else{s("abstract")}}
  }
  let box-contents()={
    if has(s("text-boxes")){
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      set figure(numbering:"I")
      sec("text-boxes",[Text boxes])
    }
    sec("clinicians-corner",if has(g("clinicians_corner_number")){[Box #g("clinicians_corner_number"). Clinician’s Corner]}else{[Clinician’s Corner]})
    sec("glossary",[Glossary])
  }
  let manuscript-body()={
    s("body")
    s("tables");s("figures")
    sec("appendix",[Appendix])
    box-contents()
  }
  let supplementary()={
    heading(numbering:none,if g("supplement_heading",d:"information")=="material"{[Supplementary Material]}else{[Supplemental Information]})
    title();identities()
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    sec("supplementary",[Supplemental material])
    sec("supporting-information",[Supporting information])
    sec("supplement-references",[Supplemental references])
    if part=="supplement"{bib([References],12pt,15.6pt)}
  }
  if part=="title-page"{front();return}
  if part=="cover"{if not meta.is_blind{title();identities();sec("cover-letter",[Cover letter])};return}
  if part=="supplement"{supplementary();return}
  if part=="highlights"{sec("highlights",[Highlights]);return}
  if part=="questions"{sec("outstanding-questions",[Outstanding Questions]);return}
  if part=="figures"{
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(s("abstract"))
    source-art(manuscript-body())
    separate-art(image)
    return
  }
  front()
  if has(s("body")) or has(s("tables")) or has(s("figures")){pagebreak(weak:true)}
  let inline=part=="preview" or g("review_inline_figures",d:false)
  if inline{manuscript-body()}else{source-art({manuscript-body()},main:true,tables:false)}
  if not meta.is_blind{sec("acknowledgements",[Acknowledgments]);sec("author-contributions",[Author contributions])}
  sec("funding",[Funding])
  sec("resources",[Resources])
  if has(s("competing-interests")){sec("competing-interests",[Declaration of interests])}
  else if g("conflict_status")=="none"{heading(numbering:none)[Declaration of interests];[The authors declare no competing interests.]}
  sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the writing process])
  if not inline and (has(s("supplementary")) or has(s("supporting-information"))){block([Supplemental information is supplied separately.])}
  bib([References],12pt,15.6pt)
  if not inline{
    context {
      let images=query(<export-art>).map(m=>m.value).filter(x=>x.kind==image)
      if images.len()>0 or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure Legends];separate-art(image,legends:true,items:images);s("figure-legends")}
    }
  }else{sec("figure-legends",[Figure Legends])}
  if part=="preview"{
    sec("highlights",[Highlights]);sec("outstanding-questions",[Outstanding Questions])
    if has(s("supplementary")) or has(s("supporting-information")){pagebreak(weak:true);supplementary()}
    if not meta.is_blind{sec("cover-letter",[Cover letter])}
  }else{
    if has(s("highlights")){block([Highlights are supplied separately.])}
    if has(s("outstanding-questions")){block([Outstanding Questions are supplied separately.])}
    if not meta.is_blind and has(s("cover-letter")){block([The cover letter is supplied separately.])}
  }
}
