#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title", "review-copy", "manuscript",)
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:title,author:authors.map(a=>a.name))
  let leading=15.6pt
  set page(paper:"a4",margin:1in,header:context{grid(columns:(1fr,auto),g("running_head"),str(counter(page).get().first()))},numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,justify:false,first-line-indent:0.5in)
  set heading(numbering:none)
  show heading.where(level:1):h=>block(width:100%,above:leading,below:leading,sticky:true,align(center,strong(h.body)))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:2).or(heading.where(level:3)):set block(width:100%,above:leading,below:leading,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:4):h=>[#strong[#h.body. ]]
  show heading.where(level:5):h=>[#strong[#emph[#h.body. ]]]
  set figure(gap:6pt)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:12pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:leading)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:leading,spacing:leading,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:leading,spacing:leading,first-line-indent:0pt)
  show quote.where(block:true):set text(size:12pt)
  show quote.where(block:true):set par(leading:leading,spacing:leading,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let section(t,k)={
    if has(s(k)){
      heading(numbering:none,t)
      s(k)
      parbreak()
    }
  }
  let front-title(t:title)=if has(t){
    block(width:100%,above:0pt,below:leading,sticky:true,align(center,strong(t)))
  }
  let authors-block()={
    set par(first-line-indent:0pt)
    for a in authors{
      let ids=aff(a)
      let names=a.name.split(" ")
      let display=if names.len()>1 and names.last()!=upper(names.last()){names.slice(0,names.len()-1).join(" ")+" "+upper(names.last())}else{a.name}
      block(width:100%,sticky:true,align(center,display))
      if ids.len()>0{block(width:100%,align(center,ids.join("; ")))}
      for field in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:"")){
        if has(field){block(width:100%,align(center,field))}
      }
    }
  }
  let statement(label,k,status:none,empty:none)={
    let value=if named{s(k)}else{s(k+"-blind")}
    if has(value){heading(numbering:none,label);value;parbreak()}
    else if status!=none and g(status,d:"unspecified")=="none"{
      heading(numbering:none,label)
      empty
      parbreak()
    }
  }
  let disclosures()={
    section("Data availability statement","data-availability")
    if (named and has(s("acknowledgements"))) or has(s("ai-declaration")) or g("ai_use_status",d:"unspecified")=="not-used"{
      heading(numbering:none)[Acknowledgements]
      if named{s("acknowledgements");parbreak()}
      if has(s("ai-declaration")){s("ai-declaration");parbreak()}
      else if g("ai_use_status",d:"unspecified")=="not-used"{[The author(s) declare(s) no use of generative AI tools.];parbreak()}
    }
    statement("Authorship contribution statement","author-contributions")
    statement("Funding disclosure statement","funding",status:"funding_status",empty:[This research did not receive any specific funding.])
    statement("Competing interests statement","conflicts",status:"conflict_status",empty:[The author(s) declare(s) no competing interests.])
    statement("Ethics statement","ethics",status:"ethics_status",empty:[Ethical approval was not required.])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,"References")
    if has(s("bibliography")){
      render-bib(s("bibliography"),size:12pt,leading:leading,entry-spacing:leading,hanging-indent:0.5in)
    }else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:"Appendix")
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context{
        let n=counter(heading).at(h.location()).first()
        block(width:100%,sticky:true,[#"Appendix" #numbering("A",n)#if h.body != [Appendix]{[. #h.body]}])
      }
    }
    let app-number(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:app-number)
    set math.equation(numbering:n=>[(#app-number(n))])
    let contents=s("appendix")
    let nodes=contents.fields().at("children",default:(contents,))
    if not nodes.any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))){
      heading[Appendix]
    }
    contents
  }
  let abstract()={
    if has(s("abstract")){
      heading(numbering:none,"Abstract")
      s("abstract")
      parbreak()
    }
    if meta.keywords_list.len()>0{
      block(width:100%,above:leading,[#strong("Keywords:") #meta.keywords_list.join(", ")])
    }
  }
  let nc=counter("jcl-note")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    nc.step()
    context{
      let n=nc.get().first()
      [#metadata((n:n,body:f.body))<jcl-note>#super(str(n))]
    }
  }
  let table-note-counter=counter("jcl-table-note")
  show figure.where(kind:table):set figure(alt:"Table with caption and notes")
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=numbering(f.numbering,counter(figure.where(kind:table)).at(f.location()).first())
    if p.title!=none{
      block(width:100%,sticky:true,align(center,[#f.supplement #n: #p.title]))
    }
    {
      table-note-counter.update(0)
      show footnote:f=>context{
        table-note-counter.step()
        context{
          let j=table-note-counter.get().first()
          [#metadata((owner:n,n:j,body:f.body))<jcl-table-note>#super(numbering("a",j))]
        }
      }
      align(center,p.body)
    }
    if p.translated!=none{block(p.translated)}
    if p.note!=none{block(p.note)}
    if p.footnotes!=none{p.footnotes}
    for t in query(<jcl-table-note>).map(v=>v.value).filter(v=>v.owner==n){
      block(width:100%,above:4pt,[#super(numbering("a",t.n)) #t.body])
    }
  }
  let notes()=context{
    let entries=query(<jcl-note>).map(x=>x.value)
    if entries.len()>0 or has(s("notes")){
      pagebreak(weak:true)
      heading(numbering:none)[Notes]
      for item in entries{block(width:100%,above:leading,[#item.n. #item.body])}
      s("notes")
    }
  }
  if mode=="title"{
    front-title()
    authors-block()
    statement("Competing interests","conflicts",status:"conflict_status",empty:[The author(s) declare none.])
    if meta.keywords_list.len()>0{v(1fr);block(width:100%,above:leading,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
  }else if mode=="supplement"{
    front-title(t:"Supplementary material")
    s("supplement")
  }else{
    front-title()
    if named{
      authors-block()
      if meta.keywords_list.len()>0{v(1fr);block([Keywords: #meta.keywords_list.join(", ")])};pagebreak(weak:true)}
    if has(s("abstract")){abstract();section("Abstract in another language","abstract-second-language");pagebreak(weak:true)}else{section("Abstract in another language","abstract-second-language")}
    oni-run-in-headings(s("body"))
    s("tables")
    s("figures")
    appendix()
    disclosures()
    refs()
    notes()
    if has(s("supplement")){
      if mode=="review-copy"{section("Supplementary material","supplement")}
      else{block(above:leading,emph("Supplementary material is supplied separately."))}
    }
  }
}
