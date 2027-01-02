#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let safe=("funding","conflicts","ethics","consent","data-availability","permission","registration","ai-declaration")
  let s(k)=slots.at(if meta.is_blind and k in safe{k+"-blind"}else{k},default:[])
  let part=g("document_part",d:"main")
  let article=g("submission_type",d:"original")
  let a=if meta.is_blind{()}else{meta.authors}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:5pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set text(size:11pt)
  show table:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  show footnote.entry:set text(size:9pt)
  let title()=block(width:100%,sticky:true,below:8pt,text(size:16pt,weight:"bold",meta.title))
  let sec(k,t)=if has(s(k)){heading(level:1,numbering:none,outlined:false,t);s(k)}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:5pt,entry-spacing:5pt,hanging-indent:10pt)}else{s("bib_manual")}
  }
  let author-front(full:false)={
    if a.len()>0{
      block(width:100%,below:6pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if has(x.at("note",default:"")) or has(x.at("present_address",default:"")){footnote([#x.name: #x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}],numbering:"a")}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u.name])}
      if full{
        for x in a{
          let address=x.at("address",default:"")
          if has(address) and not units(x).any(v=>address in (v.name,v.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
          if has(x.at("email",default:"")) or x.at("corresponding",default:false){block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])}
          if has(x.at("orcid",default:"")){block(width:100%,[#x.name — ORCID: #x.orcid])}
        }
      }
    }
  }
  let acknowledgments()={
    if has(s("acknowledgements")) or has(s("funding")){
      heading(level:1,numbering:none,outlined:false)[Acknowledgments]
      s("acknowledgements")
      if has(s("funding")){block(width:100%,[*Funding:* #s("funding")])}
    }
  }
  let declarations()={
    let entries=(("conflicts","Conflict of interest"),("ethics","Ethics approval"),("consent","Consent"),("data-availability","Data availability"),("permission","Permission to reproduce material"),("registration","Registration"),("author-contributions","Author contributions"),("ai-declaration","AI use disclosure"))
    if article=="original" or entries.any(v=>has(s(v.first()))){
      heading(level:1,numbering:none,outlined:false)[Declarations]
      for (key,label) in entries {if has(s(key)) or (key=="data-availability" and article=="original"){heading(level:2,numbering:none,outlined:false,label);s(key)}}
    }
  }
  let title-page()={
    title()
    if has(g("running_title")){block(width:100%,[*Running title:* #g("running_title")])}
    if not meta.is_blind {
      author-front(full:true)
      if has(g("correspondence")){block(g("correspondence"))}
      sec("contact-details",[Correspondence])
      if has(g("ciwem_memberships")){block(width:100%,[*CIWEM membership grades:* #g("ciwem_memberships")])}
      sec("author-note",[Author notes])
      sec("present-addresses",[Present addresses])
      acknowledgments()
    }
  }
  let capture-figure(f)=context {
    let p=oni-parts(f)
    if p==none{p=(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}
    if p!=none {
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
    }
  }
  let body-capture(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p==none{p=(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      block(width:100%,if f.kind==image{[#f.supplement #n is supplied separately.]}else{[#f.supplement #n is listed after the references.]})
    }
    show image:i=>{
      pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:[]))<export-art>])
      block(width:100%)[Figure artwork is supplied separately.]
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    content
  }
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): capture-figure
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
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
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{
      p.body
      if p.number!=none or p.title!=none{
        block(width:100%,above:6pt,text(size:11pt,[#if p.number!=none{strong(p.number)}#if p.number!=none and p.title!=none{[ ]}#if p.title!=none{p.title}]))
      }
      if p.translated!=none{block(width:100%,p.translated)}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
      p.footnotes
    }
  })
  let separate-art(kind, legends:false, main-captions:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if main-captions and (items.len()>0 or has(s("figure-legends"))){heading(numbering:none)[Figure captions]}
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n]) #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
    if main-captions{s("figure-legends")}
  }
  let front()={
    if article!="letter" or part=="complete"{sec("abstract",[Abstract])}
    else if has(s("abstract")){block([Letters to the Editor have no abstract; the abstract is retained in the complete manuscript.])}
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let manuscript()={
    front()
    s("body")
    s("figures")
    s("tables")
  }
  let appendix()=if has(s("appendix")){heading(level:1,numbering:none,outlined:false)[Appendix];s("appendix")}
  if part=="title-page"{title-page();return}
  if part=="ga-text"{s("toc-text");return}
  if part=="ga-image"{s("toc-graphic");return}
  if part in ("figures","captions","tables"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(manuscript())
    if part=="figures"{separate-art(image)}else if part=="tables"{separate-art(table)}else{separate-art(image,legends:true);sec("figure-legends",[Additional figure captions])}
    return
  }
  if part=="appendix"{title();appendix();if has(s("appendix")){bib()};return}
  if part=="supplement"{title();sec("supplement",[Supporting information]);if has(s("supplement")){bib()};return}
  if part=="complete"{
    title-page()
    pagebreak(weak:true)
    title()
    author-front()
    manuscript()
    appendix()
    declarations()
    bib()
    sec("figure-legends",[Additional figure captions])
    sec("supplement",[Supporting information])
    sec("toc-text",[Graphical abstract text])
    sec("toc-graphic",[Graphical abstract artwork])
  }else{
    title()
    author-front()
    body-capture(manuscript())
    if not meta.is_blind and (has(s("acknowledgements")) or has(s("funding"))){block([Acknowledgments and funding are supplied on the title page.])}
    declarations()
    bib()
    separate-art(table)
    separate-art(image,legends:true,main-captions:true)
    if has(s("appendix")){block([Appendix is supplied separately.])}
    if has(s("supplement")){block([Supporting information is supplied separately.])}
    if has(s("toc-text")) or has(s("toc-graphic")){block([Graphical abstract text and artwork are supplied separately.])}
  }
}
