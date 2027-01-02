#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let safe=("acknowledgements","funding","ethics","consent","conflicts","author-contributions","data-availability","ai-declaration","trial-registration","permission")
  let s(k)=slots.at(if meta.is_blind and k in safe{k+"-blind"}else{k},default:[])
  let part=g("document_part",d:"complete")
  let kind=g("article_type",d:"research")
  let a=if meta.is_blind{()}else{meta.authors}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let correspondents=a.filter(x=>x.at("corresponding",default:false))
  let fallback=if correspondents.len()==0{a.find(x=>has(x.at("email",default:"")))}
  let is-corresponding(x)=x in correspondents or (fallback!=none and x==fallback)
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:6pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set text(size:10pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(inset:(x:4pt,y:4pt),align:left+top,fill:none)
  show footnote.entry:set text(size:10pt)
  let title()=block(width:100%,sticky:true,below:8pt,{
    set text(size:12pt,weight:"bold",top-edge:12pt,bottom-edge:0pt)
    set par(leading:5.5pt,spacing:5.5pt,first-line-indent:0pt,justify:false)
    meta.title
  })
  let sec(k,t)=if has(s(k)){heading(level:1,numbering:none,outlined:false,t);s(k);parbreak()}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:5pt,hanging-indent:10pt)}else{s("bib_manual")}
  }
  let author-front(full:false)={
    if a.len()>0{
      block(width:100%,below:6pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if is-corresponding(x){super("*")}#if has(x.at("note",default:"")) or has(x.at("present_address",default:"")){footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]} ],numbering:"1")}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u.name])}
      if full{
        for x in a{
          let address=x.at("address",default:"")
          if has(address) and not units(x).any(v=>address in (v.name,v.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
          if has(x.at("email",default:"")) or is-corresponding(x){block(width:100%,[#if is-corresponding(x){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])}
          if has(x.at("orcid",default:"")){block(width:100%,[#x.name — ORCID: #x.orcid])}
        }
      }
    }
  }
  let title-page()={
    if has(g("running_title")){block([Running title: #g("running_title")])}
    title()
    if not meta.is_blind{
      author-front(full:true)
      if has(g("correspondence_address")){block([Correspondence address: #g("correspondence_address")])}
      if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}
    }
  }
  let declarations()={
    sec("author-contributions",[Author contributions])
    sec("acknowledgements",[Acknowledgements])
    sec("funding",[Funding information])
    sec("data-availability",[Data availability])
    sec("conflicts",[Conflict of interest])
    sec("ethics",[Ethics approval])
    sec("consent",[Consent])
    sec("ai-declaration",[AI declaration])
    sec("permission",[Permission])
    sec("trial-registration",[Registration])
  }
  let abstract-figure()=if has(s("graphical-abstract")){
    heading(numbering:none)[Abstract Figure]
    show figure.where(kind:image):set figure(numbering:none)
    s("graphical-abstract")
    parbreak()
  }
  let popular-summary()=sec("popular-science-summary",[Popular Science Summary])
  let cover()={
    title()
    if not meta.is_blind{sec("cover-letter",[Cover letter])}
    sec("conflicts",[Conflict of interest])
  }
  let capture-figure(f)=context {
    let p=oni-parts(f)
    if p==none{p=(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}
    if p!=none {
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
    }
  }
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): capture-figure
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body,after:[])=context {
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
    after
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures
  let separate-art(kind, legends:false, main-captions:false, originals-only:false)=context {
    set footnote.entry(separator:none)
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if main-captions and (items.len()>0 or has(s("figure-legends"))){heading(numbering:none)[Figure captions]}
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n]) #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if not legends {
        if kind==table {
          if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
          table-body(x.body)
        }else{align(center,x.body)}
      }
      if not originals-only{
        if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        x.footnotes
      }
    }
    if main-captions{s("figure-legends")}
  }
  let render-appendix()=if has(s("appendix")){
    let ap=s("appendix")
    let pieces=if ap.has("children"){ap.children}else{(ap,)}
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{starts.at(i)}
      let stop=starts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #letter.]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1,numbering:none)[Appendix #letter]}
        pieces.slice(start,stop).join()
      }
    }
  }
  if part=="title-page"{title-page();return}
  if part=="cover"{cover();return}
  if part=="declarations"{title();declarations();return}
  if part=="abstract-figure"{title();abstract-figure();return}
  if part=="popular-summary"{title();popular-summary();return}
  if part=="response"{title();if not meta.is_blind{sec("revision-response",[Response to reviewers])};return}
  if part in ("figures","captions","tables"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(s("body"));source-art(s("figures"));source-art(s("tables"));source-art(render-appendix())
    if part=="figures"{separate-art(image,originals-only:true)}
    else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{sec("figure-legends",[Additional figure captions])}}
    return
  }
  if part=="supplement"{
    title();render-appendix();sec("supplement",[Supplementary material]);if has(s("supplement")) or has(s("appendix")){bib()};return
  }
  if part=="revision" and not meta.is_blind and has(s("revision-response")){sec("revision-response",[Response to reviewers]);pagebreak(weak:true)}
  title-page()
  abstract-figure();popular-summary()
  let keys=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
  if has(s("abstract")) or keys.any(x=>has(s(x.first()))){
    heading(numbering:none)[Abstract]
    if kind in ("research","short","technical-note"){
      if has(s("abstract")){s("abstract");parbreak()}
      for (key,label) in keys{if has(s(key)){block([#strong(label): #s(key)])}}
    }else{(s("abstract"),..keys.map(k=>s(k.first()))).filter(has).join([ ])}
    parbreak()
  }
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.sorted(key:lower).join("; ")])}
  {
    set par.line(numbering:"1",number-align:left,number-margin:left,numbering-scope:"document")
    show figure:set par.line(numbering:none)
    show table:set par.line(numbering:none)
    show footnote.entry:set par.line(numbering:none)
    s("body");s("tables");s("figures")
    if part=="complete" and ("acknowledgements","author-contributions","funding","data-availability","conflicts","ethics","consent","permission","ai-declaration","trial-registration").any(k=>has(s(k))){
      heading(numbering:none)[Declarations for submission system]
      declarations()
    }
    else if ("acknowledgements","author-contributions","funding","data-availability","conflicts","ethics","consent","permission","ai-declaration","trial-registration").any(k=>has(s(k))){block([Author declarations and acknowledgements are provided through the online submission system.])}
    bib()
    if part=="complete"{render-appendix();sec("supplement",[Supplementary material])}
    else if has(s("appendix")) or has(s("supplement")){block([Appendices and supplementary material are supplied as separate files.])}
    sec("figure-legends",[Additional figure captions])
  }
  if not meta.is_blind and has(s("cover-letter")){
    if part=="complete"{pagebreak(weak:true);cover()}
    else{block([The cover letter is supplied separately.])}
  }
  if part!="revision" and not meta.is_blind and has(s("revision-response")){
    if part=="complete"{pagebreak(weak:true);sec("revision-response",[Response to reviewers])}
    else{block([The response to reviewers accompanies the revised manuscript.])}
  }
}
