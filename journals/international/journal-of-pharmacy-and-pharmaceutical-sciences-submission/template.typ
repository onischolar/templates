#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","ethics-statement","funding","consent","ai-declaration","competing-interests") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let addresses=a.filter(x=>has(x.at("present_address",default:"")))
  let address-symbol(i)=("†","‡","§","¶","‖","#").at(calc.rem(i,6))*(calc.floor(i/6)+1)
  let marks(x)=units(x).map(u=>numbering("1",orgs.position(v=>v.name==u.name)+1)).join(",")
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
  let contact()=if not meta.is_blind{
    if has(g("correspondence")){block(width:100%,g("correspondence"))}
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      let names=a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in addresses{super(address-symbol(addresses.position(v=>v==x)))}]).join(", ")
      block(width:100%,below:8pt,[#names#if has(g("consortium_name")){if g("consortium_role",d:"author")=="author"{[, #g("consortium_name")]}else{[ on behalf of #g("consortium_name")]}}])
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("1",i+1)) #u.name]))}
      if a.any(x=>x.at("equal_contribution",default:false)){block([Equal contribution: #a.filter(x=>x.at("equal_contribution",default:false)).map(x=>x.name).join(", ")])}
      for x in a{if has(x.at("note",default:"")){block([#x.name: #x.note])}}
    }
    contact()
    for (i,x) in addresses.enumerate(){block([#super(address-symbol(i)) Present address — #x.name: #x.present_address])}
    if has(g("short_title")){block([Running title: #g("short_title")])}
    context {
      let items=query(<export-art>).map(x=>x.value)
      let words=g("word_count")
      block([#if has(words){[Word count: #words. ]}Figures: #items.filter(x=>x.kind==image).len(). Tables: #items.filter(x=>x.kind==table).len().])
    }
  }
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,hyphenate:false,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:1.8pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true) and g("document_part",d:"main")=="main"
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:20pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"normal")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:1.8pt,spacing:6pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:1.8pt,spacing:6pt,first-line-indent:0pt)
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:10.4pt)
  set table(stroke:(x:none,y:1pt),inset:(x:4pt,y:4pt))
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  let source-art(content, main:false, tables:true) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if f.kind==table and not tables{f;return}
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if main{block(width:100%,above:6pt,below:6pt,if n==none{[An item is supplied separately.]}else if f.kind==table{[#f.supplement #n appears at the end of the manuscript.]}else{[#f.supplement #n appears at the end of the manuscript.]})}
      }
    }
    show table:t=>if not tables{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>#if main{block(above:6pt,below:6pt,[An unnumbered table appears at the end of the manuscript.])}])}
    if main{content}else{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<jpps-inline-note>).any(m=>m.value==f.note.location()){f}}
  let sym(n)=str(n)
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
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if not p.above{v(6pt,weak:true);p.captions}else{[]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false, items: none)=context {
    let items=if items==none{query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)}else{items}
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n.]) #if x.title!=none{x.title}]}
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
  let supp()={
    set heading(numbering:none)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    sec("appendix",[Supplementary information])
    if has(s("supplementary")){s("supplementary")}
    if has(s("supplementary-information")){s("supplementary-information")}
    if not (has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-information"))){s("body");s("tables");s("figures")}
    sec("supplementary-caption",[Supplementary captions])
  }
  let part=g("document_part",d:"main")
  if part in ("figures","tables","captions"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(s("body"))
    source-art(s("tables"))
    source-art(s("figures"))
    if part=="captions"{sec("figure-legends",[Figure captions])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  let contribution()=if not meta.is_blind{sec("contribution-to-field",[Contribution to the Field])}
  if part=="contribution"{contribution();return}
  if part=="response"{if not meta.is_blind{sec("reviewer-response",[Response to reviewers])};return}
  if part=="title-page"{author-front();return}
  if part in ("preview","main"){
    author-front()
    sec("abstract",[Abstract])
    if has(s("trial-registration")){block([#strong[Clinical trial registration:] #s("trial-registration")])}
    if has(s("life-science-identifiers")){s("life-science-identifiers")}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
    let body-content()={
      set heading(numbering:"1.1")
      let pieces=s("body").at("children",default:(s("body"),))
      let at=pieces.position(h=>h.func()==heading and h.depth==1 and lower(number-text(h.body)) in ("methods","materials and methods","subjects and methods"))
      let end=if at==none{pieces.len()}else{range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)}
      let split=if end==none{pieces.len()}else{end}
      let ethics()={if has(s("ethics-statement")){heading(level:if at==none{1}else{2},numbering:none,outlined:false)[Ethics statement];s("ethics-statement")};if has(s("consent")){heading(level:if at==none{1}else{2},numbering:none,outlined:false)[Consent];s("consent")}}
      let results=false
      for (i,p) in pieces.enumerate(){
        if i==split{ethics()}
        if p.func()==heading and p.depth==1{results=lower(number-text(p.body)) in ("results","results and discussion")}
        if results{show footnote:f=>context [(#f.body)#metadata(f.location())<jpps-inline-note>];p}else{p}
      }
      if split==pieces.len(){ethics()}
    }
    source-art(body-content(),main:true)
    source-art({s("tables");s("figures")},main:true)
    sec("data-availability",[Data Availability Statement])
    sec("competing-interests",[Conflict of Interest Statement])
    if not meta.is_blind and (has(s("author-contributions")) or has(s("credit"))){heading(numbering:none)[Author Contributions];s("author-contributions");s("credit")}
    sec("funding",[Funding])
    sec("abbreviations",[Abbreviations])
    if not meta.is_blind{sec("acknowledgements",[Acknowledgments]);sec("consortium-members",if has(g("consortium_name")){g("consortium_name")}else{[Group members]})}
    sec("ai-declaration",[Generative AI Statement])
    if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-information")) or has(s("supplementary-caption")){block([Supplementary material is supplied separately.])}
    if part=="main" and not meta.is_blind and has(s("contribution-to-field")){block([The Contribution to the Field statement is supplied separately.])}
    bib([References],12pt,1.8pt)
    context {let tables=query(<export-art>).map(x=>x.value).filter(x=>x.kind==table);if tables.len()>0{pagebreak(weak:true);heading(numbering:none)[Tables];separate-art(table,items:tables)}}
    context {let images=query(<export-art>).map(x=>x.value).filter(x=>x.kind==image);if images.len()>0 or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure captions];separate-art(image,legends:true,items:images);s("figure-legends")};if images.len()>0{pagebreak(weak:true);separate-art(image,items:images)}}
  }
  if part=="supplement" or (part=="preview" and (has(s("supplementary")) or has(s("appendix")) or has(s("supplementary-information")) or has(s("supplementary-caption")))){
    if part=="preview"{pagebreak(weak:true)}
    supp()
    if part=="supplement"{bib([References],12pt,1.8pt)}
  }
  if part=="preview"{
    if not meta.is_blind and has(s("contribution-to-field")){pagebreak(weak:true);contribution()}
    if not meta.is_blind and has(s("reviewer-response")){pagebreak(weak:true);sec("reviewer-response",[Response to reviewers])}
  }
}
