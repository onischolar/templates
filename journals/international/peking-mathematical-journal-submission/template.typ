#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let safe=("funding","conflicts","ethics","consent","consent-publication","data-availability","materials-availability","code-availability","ai-declaration","title-funding","author-contributions")
  let s(k)=slots.at(if meta.is_blind and k in safe{k+"-blind"}else{k},default:[])
  let part=g("document_part",d:"main")
  let a=if meta.is_blind{()}else{meta.authors}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let double-spaced=g("double_spacing",d:false)
  set par(leading:if double-spaced{13pt}else{5pt},spacing:if double-spaced{13pt}else{6pt},first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:5pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set text(size:9pt)
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  show footnote.entry:set text(size:9pt)
  let title()=block(width:100%,sticky:true,below:8pt,text(size:14pt,top-edge:14pt,weight:"bold",meta.title))
  let sec(k,t)=if has(s(k)){heading(level:1,numbering:none,outlined:false,t);s(k)}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:5pt,entry-spacing:5pt,hanging-indent:10pt)}else{s("bib_manual")}
  }
  let author-front(full:false)={
    if a.len()>0{
      block(width:100%,below:6pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if has(x.at("note",default:"")) or has(x.at("present_address",default:"")){footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}],numbering:_=>[])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u.name])}
      if full{
        for x in a{
          let address=x.at("address",default:"")
          if has(address) and not units(x).any(v=>address in (v.name,v.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
          if has(x.at("email",default:"")) or x.at("corresponding",default:false){block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])}
          if has(x.at("phone",default:"")){block(width:100%,[#x.name — Telephone: #x.phone])}
          if has(x.at("orcid",default:"")){block(width:100%,[#x.name — ORCID: #x.orcid])}
        }
      }
    }
  }
  let title-page()={
    title()
    if has(s("title-funding")){block(width:100%,[*Funding acknowledgment:* #s("title-funding")])}
    if not meta.is_blind{
      author-front(full:true)
      if has(g("correspondence")){block(g("correspondence"))}
      sec("contact-details",[Correspondence])
      sec("acknowledgements",[Acknowledgments])
    }
  }
  let abstract-block()={
    let fields=(("Purpose","abstract-purpose"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusion","abstract-conclusions"))
    if has(s("abstract")) or fields.any(v=>has(s(v.last()))){
      heading(level:1,numbering:none,outlined:false)[Abstract]
      s("abstract")
      for (label,key) in fields{if has(s(key)){block(width:100%,[#strong(label+":") #s(key)])}}
    }
  }
  let declarations()={
    let entries=(("funding","Funding"),("conflicts","Competing interests"),("ethics","Ethics approval"),("consent","Consent to participate"),("consent-publication","Consent for publication"),("data-availability","Data availability"),("materials-availability","Materials availability"),("code-availability","Code availability"),("author-contributions","Author contributions"))
    if entries.any(v=>has(s(v.first()))){
      heading(level:1,numbering:none,outlined:false)[Statements and Declarations]
      for (key,label) in entries {if has(s(key)){heading(level:2,numbering:none,outlined:false,label);s(key)}}
    }
  }
  let ai-statement(depth:0)={
    if has(s("ai-declaration")){
      if depth>=3{block(width:100%,[#strong[AI use statement:] #s("ai-declaration")])}
      else{heading(level:depth+1,numbering:none,outlined:false)[AI use statement];s("ai-declaration")}
    }
  }
  let body-with-ai()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth<=3 and lower(number-text(e.body)) in ("methods","method","materials and methods","methods and materials","materials & methods","methodology","research methods"))
    if method==none{nodes.join();ai-statement()}
    else{
      let depth=nodes.at(method).depth
      let next=nodes.slice(method+1).position(e=>e.func()==heading and e.depth<=depth)
      let stop=if next==none{nodes.len()}else{method+1+next}
      nodes.slice(0,stop).join();ai-statement(depth:depth);nodes.slice(stop).join()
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
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): capture-figure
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
        block(width:100%,above:6pt,text(size:9pt,[#if p.number!=none{strong(p.number)}#if p.number!=none and p.title!=none{[ ]}#if p.title!=none{p.title}]))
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
  let cover()={
    title();if not meta.is_blind{author-front(full:true);if has(g("correspondence")){block(g("correspondence"))};sec("contact-details",[Correspondence]);sec("cover-letter",[Cover letter]);sec("suggested-reviewers",[Suggested reviewers]);sec("avoided-reviewers",[Reviewers to avoid])}
  }
  if part=="title-page"{title-page();return}
  if part=="cover"{cover();return}
  if part in ("figures","captions","tables"){
    set page(numbering:none);set footnote.entry(separator:none)
    source-art(s("body"));source-art(s("figures"));source-art(s("tables"));source-art(s("appendix"))
    if part=="figures"{
      context for (i,x) in query(<export-art>).map(m=>m.value).filter(x=>x.kind==image).enumerate(){if i>0{pagebreak(weak:true)};align(center,x.body)}
    }else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{sec("figure-legends",[Figure captions])}}
    return
  }
  if part=="supplement"{title();block(width:100%)[Peking Mathematical Journal];author-front(full:true);sec("supplement",[Supplementary Information]);if has(s("supplement")){bib()};return}
  if part in ("main","complete"){
    title-page()
    counter(footnote).update(0)
    abstract-block()
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(g("msc")){block(width:100%,[#strong[Mathematics Subject Classification:] #g("msc")])}
    oni-run-in-headings(body-with-ai(),levels:(4,5));s("figures");s("tables")
    if has(s("appendix")){heading(level:1,numbering:none)[Appendix];s("appendix")}
    declarations();bib();sec("figure-legends",[Additional figure captions])
    if part=="complete" and has(s("supplement")){pagebreak(weak:true);sec("supplement",[Supplementary Information])}
    else if has(s("supplement")){block([Supplementary Information accompanies the manuscript separately.])}
    if part=="complete" and not meta.is_blind and (has(s("cover-letter")) or has(s("suggested-reviewers")) or has(s("avoided-reviewers"))){pagebreak(weak:true);cover()}
  }
}
