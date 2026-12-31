#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let article=g("article_type",d:"research")
  let letter=article=="letter"
  let named=not meta.is_blind
  let authors=if named{meta.at("authors",default:())}else{()}
  set document(title:g("title"),author:if mode=="manuscript" or mode=="complete" or mode=="title"{authors.map(a=>a.name)}else{()})
  set page(paper:"us-letter",margin:1in,header:context{grid(columns:(1fr,auto),column-gutter:12pt,g("running_title"),str(counter(page).get().first()))})
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:0.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:20pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(center)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Figure])
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  set footnote(numbering:"1")
  show footnote:f=>if f.numbering!="1"{f}else{
    counter("jadd-note-number").step()
    context{let n=counter("jadd-note-number").get().first();[#super(str(n))#metadata((n:n,body:f.body))<jadd-footnote>]}
  }
  show footnote.entry:e=>context{if e.note.numbering!="1" and not query(<jadd-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let notes()=context{
    let ns=query(<jadd-footnote>)
    if ns.len()>0 or available("endnotes"){
      pagebreak(weak:true)
      heading(numbering:none)[Footnotes]
      for e in ns{block(width:100%,above:6pt,[#super(str(e.value.n)) #e.value.body])}
      s("endnotes")
    }
  }
  let table-body(body)=context{
    let owner=here()
    let tc=counter("jadd-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<jadd-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<jadd-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,[#super(e.mark) #e.body])
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let title-block(t:g("title"))=if has(t){block(width:100%,below:10pt,sticky:true,align(center,text(size:12pt,weight:"bold",t)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let author-details(metadata-only:false)={
    if authors.len()>0{
      for a in authors{
        block(width:100%,sticky:true,strong(a.name))
        let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
        let aff=(units+(a.at("department",default:""),a.at("location",default:""))).filter(has).dedup()
        if aff.len()>0{block(aff.join(", "))}
      }
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      for a in authors{
        if a in selected or (selected.len()==0 and a==fallback){block([Corresponding author: #a.name])}
        for (lab,key) in (("E-mail","email"),("ORCID","orcid"),("Address","address"),("Present address","present_address"),("Author note","note")){
          let x=a.at(key,default:"")
          if has(x) and (not metadata-only or (key=="email" and (a in selected or (selected.len()==0 and a==fallback)))){block([#lab: #x])}
        }
      }
    }
    if not metadata-only and has(g("correspondence_address")){block([Correspondence address: #g("correspondence_address")])}
    if not metadata-only and has(g("telephone")){block([Correspondence telephone: #g("telephone")])}
    if not metadata-only{sect("Group authorship","group-authorship")}
  }
  let declarations()=if named{
    heading(numbering:none)[Statements and Declarations]
    let decl(t,k,required:false)=if required or available(k){heading(level:2,numbering:none,t);s(k);parbreak()}
    decl("Acknowledgments","acknowledgements")
    heading(level:2,numbering:none)[Funding]
    s("funding")
    heading(level:2,numbering:none)[Competing interests]
    s("conflicts")
    decl("Vested Interest in Intervention Evaluation","vested-interest")
    decl("Ethics approval","ethics",required:article in ("research","special-issue","brief") and available("body"))
    decl("Consent to participate","consent-participate",required:article in ("research","special-issue","brief") and available("body"))
    decl("Consent for publication","consent-publication")
    decl("Author contributions","author-contributions")
    decl("Data availability","data-availability")
    decl("Use of generative AI","ai-declaration")
    decl("Author note","author-note")
    decl("Contact details","contact-details")
  }
  let abstract-parts=(("Purpose","abstract-purpose"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusion","abstract-conclusion"))
  let has-abstract=available("abstract") or abstract-parts.any(v=>available(v.last())) or has(g("trial_registration"))
  let abstract()={
    if has-abstract or (not letter and available("body")){
      heading(numbering:none)[Abstract]
      if available("abstract"){s("abstract");parbreak()}
      for (label,key) in abstract-parts{
        block(width:100%,[#strong(label) #if available(key){s(key)}])
      }
      if has(g("trial_registration")){block([#strong[Trial registration:] #g("trial_registration")])}
    }
    if meta.keywords_list.len()>0{block(width:100%,above:15.6pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1em)}
    else{s("bib_manual")}
  }
  let appendix()={
    let content=s("appendix")
    if not has(content){return}
    let bits=if content.has("children"){content.children}else{(content,)}
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    if cuts.len()==0{heading(numbering:none)[Appendix A];content}
    else{
      for i in range(cuts.len()){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let stop=cuts.at(i+1,default:bits.len())
        {
          set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:20pt,below:15.6pt,sticky:true,strong([Appendix #letter. #h.body]))
          bits.slice(start,stop).join()
        }
      }
    }
  }
  let supplement()={
    title-block(t:[Supplementary information])
    title-block()
    block(width:100%,above:4pt,align(center,[Journal of Autism and Developmental Disorders]))
    if named{author-details(metadata-only:true)}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement")
    sect("Supplementary file captions","supplementary-caption")
  }
  let deferred-mark(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<jadd-deferred>])
    block(width:100%,align(center,[#text("[")Insert #f.supplement #n here#text("]")]))
  }
  let deferred(body)={
    show figure.where(kind:image):deferred-mark
    show figure.where(kind:table):deferred-mark
    body
  }
  let end-material()=context{
    let entries=query(<jadd-deferred>).map(m=>m.value)
    let images=entries.filter(x=>x.kind==image)
    if images.len()>0 or available("figure-legends"){
      pagebreak(weak:true)
      heading(numbering:none)[Figure Captions]
      for x in images{
        block(width:100%,align(left,[#emph[Figure #x.n.] #if x.title!=none{x.title}]))
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
      }
      s("figure-legends")
    }
    for x in images{
      pagebreak(weak:true)
      block(width:100%,sticky:true,[Figure #x.n top])
      align(center,x.body)
      x.footnotes
    }
    for x in entries.filter(x=>x.kind==table){
      pagebreak(weak:true)
      block(width:100%,below:6pt,sticky:true,align(left,[#strong[#x.supplement #x.n]#if x.title!=none{linebreak();emph(x.title)}]))
      table-body(x.body)
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let corresponding-email()=if named{
    let a=authors.find(a=>a.at("corresponding",default:false))
    if a==none{a=authors.find(a=>has(a.at("email",default:"")))}
    if a!=none and has(a.at("email",default:"")){block([Corresponding author email: #a.email])}
  }
  if mode=="title"{
    title-block()
    if named{author-details();declarations()}
    if not letter and (has-abstract or available("body")){pagebreak(weak:true);abstract();corresponding-email()}
  }
  else if mode=="abstract"{title-block();abstract()}
  else if mode=="supplement"{supplement();refs()}
  else{
    if named{
      title-block()
      if authors.len()>0 or ("acknowledgements","funding","conflicts","ethics","consent-participate","consent-publication","author-contributions","vested-interest","author-note","contact-details").any(available){
        author-details()
        declarations()
        if available("body") or has-abstract{pagebreak(weak:true)}
      }
    }else if not letter{title-block()}
    if not letter{
      abstract()
      if available("body"){pagebreak(weak:true);title-block()}
    }else{
      if has-abstract and mode=="complete"{abstract();pagebreak(weak:true)}
      block(height:5*27.6pt,above:0pt,below:0pt,align(center,strong[Letter to the Editor]))
    }
    deferred({
      show heading.where(level:1):h=>if h.body==[Introduction]{none}else{h}
      oni-run-in-headings(s("body"),levels:(4,5))
      s("tables")
      s("figures")
    })
    if letter and has-abstract and mode!="complete"{block([An abstract is not part of the Letter to the Editor format.])}
    if not named{
      sect("Data availability","data-availability-blind")
      sect("Competing interests","conflicts-blind")
      sect("Use of generative AI","ai-declaration-blind")
    }
    if available("bibliography") or available("bib_manual"){pagebreak(weak:true);refs()}
    if available("appendix"){pagebreak(weak:true);deferred(appendix())}
    notes()
    end-material()
    if mode=="complete"{
      if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);supplement()}
    }else{
      if available("supplement") or available("supplementary-caption"){block([Supplementary information accompanies the manuscript separately.])}
    }
  }
}
