#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let brief=g("article_type",d:"review")!="review"
  let named=not meta.is_blind
  let authors=if named{meta.at("authors",default:())}else{()}
  let title=g("title")
  set document(title:title,author:if mode=="manuscript" or mode=="complete" or mode=="title"{authors.map(a=>a.name)}else{()})
  set page(paper:"us-letter",margin:1in,header:context{grid(columns:(1fr,auto),column-gutter:12pt,g("running_title"),str(counter(page).get().first()))})
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:0.5in,all:true),leading:13pt,spacing:13pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:20pt,below:13pt,sticky:true)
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
  show table.cell:set par(leading:13pt,spacing:13pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:13pt,spacing:13pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  set footnote(numbering:"1")
  show footnote:f=>if f.numbering!="1"{f}else{
    counter("rjad-note-number").step()
    context{let n=counter("rjad-note-number").get().first();[#super(str(n))#metadata((n:n,body:f.body))<rjad-footnote>]}
  }
  show footnote.entry:e=>context{if e.note.numbering!="1" and not query(<rjad-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let notes()=context{
    let ns=query(<rjad-footnote>)
    if ns.len()>0 or available("endnotes"){
      pagebreak(weak:true)
      heading(numbering:none)[Footnotes]
      for e in ns{block(width:100%,above:6pt,[#super(str(e.value.n)) #e.value.body])}
      s("endnotes")
    }
  }
  let table-body(body)=context{
    let owner=here()
    let tc=counter("rjad-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<rjad-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<rjad-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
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
  let title-block(t:title)=if has(t){block(width:100%,below:10pt,sticky:true,align(center,text(size:10pt,weight:"bold",t)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let author-details()={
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
          if has(x){block([#lab: #x])}
        }
      }
    }
    if has(g("correspondence_address")){block([Correspondence address: #g("correspondence_address")])}
    if has(g("telephone")){block([Correspondence telephone: #g("telephone")])}
    sect("Group authorship","group-authorship")
  }
  let author-note()=if named and (authors.len()>0 or ("author-note","author-affiliation-changes","acknowledgements","funding","special-circumstances","contact-details","conflicts","author-contributions").any(available)){
    heading(numbering:none)[Author Note]
    for a in authors{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      let aff=(units+(a.at("department",default:""),a.at("location",default:""))).filter(has).dedup()
      [#a.name#if aff.len()>0{[, #aff.join(", ")]}. ]
    }
    parbreak()
    for a in authors{if has(a.at("present_address",default:"")){[#a.name is now at #a.present_address. ];parbreak()}}
    s("author-affiliation-changes")
    parbreak()
    ("acknowledgements","funding","special-circumstances","author-note","conflicts","author-contributions").map(s).filter(has).join([ ])
    parbreak()
    let a=authors.find(a=>a.at("corresponding",default:false))
    if a==none{a=authors.find(a=>has(a.at("email",default:"")))}
    if a!=none or has(g("correspondence_address")) or has(g("telephone")){
      if a!=none{[Correspondence concerning this article should be addressed to #a.name. ]}else{[Correspondence: ]}
      let address=if has(g("correspondence_address")){g("correspondence_address")}else if a!=none{a.at("address",default:"")}else{""}
      if has(address){[ #address]}
      if has(g("telephone")){[ Telephone: #g("telephone")]}
      if a!=none and has(a.at("email",default:"")){[ Email: #a.email]}
    }
    s("contact-details")
  }
  let abstract()={
    if available("abstract"){
      heading(numbering:none)[Abstract]
      set par(first-line-indent:0pt)
      s("abstract")
      parbreak()
    }
    if meta.keywords_list.len()>0{block(width:100%,above:13pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:13pt,entry-spacing:13pt,hanging-indent:1em)}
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
          show heading.where(level:1):h=>block(width:100%,above:20pt,below:13pt,sticky:true,strong([Appendix #letter. #h.body]))
          bits.slice(start,stop).join()
        }
      }
    }
  }
  let supplement()={
    title-block(t:[Supplementary information])
    title-block()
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
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<rjad-deferred>])
    block(width:100%,align(center,text(style:"italic",[Insert #f.supplement #n here.])))
  }
  let deferred(body)={
    show figure.where(kind:image):deferred-mark
    show figure.where(kind:table):deferred-mark
    body
  }
  let end-material()=context{
    let entries=query(<rjad-deferred>).map(m=>m.value)
    let images=entries.filter(x=>x.kind==image)
    if images.len()>0 or available("figure-legends"){
      pagebreak(weak:true)
      heading(numbering:none)[Figure captions]
      for x in images{
        block(width:100%,[#strong[#x.supplement #x.n]#if x.title!=none{linebreak();emph(x.title)}])
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
      }
      s("figure-legends")
    }
    for x in images{
      pagebreak(weak:true)
      block(width:100%,sticky:true,[#strong[#x.supplement #x.n]])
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
    if named{author-details()}
    if available("abstract"){pagebreak(weak:true);abstract();corresponding-email()}
  }
  else if mode=="author-note"{author-note()}
  else if mode=="abstract"{title-block();abstract();refs()}
  else if mode=="supplement"{supplement();refs()}
  else{
    title-block()
    if named and authors.len()>0{author-details();if available("body") or available("abstract"){pagebreak(weak:true)}}
    abstract()
    if available("abstract") and available("body"){pagebreak(weak:true);title-block()}
    deferred({
      show heading.where(level:1):h=>if h.body==[Introduction]{none}else{h}
      oni-run-in-headings(s("body"),levels:(4,5))
      s("tables")
      s("figures")
    })
    if named{
      sect("Ethics approval","ethics")
      sect("Consent to participate","consent-participate")
      sect("Consent for publication","consent-publication")
      sect("Data availability","data-availability")
      sect("Use of generative AI","ai-declaration")
    }else{
      sect("Data availability","data-availability-blind")
      sect("Competing interests","conflicts-blind")
      sect("Use of generative AI","ai-declaration-blind")
    }
    if available("bibliography") or available("bib_manual"){pagebreak(weak:true);refs()}
    if available("appendix"){pagebreak(weak:true);deferred(appendix())}
    notes()
    end-material()
    if named and (authors.len()>0 or ("author-note","author-affiliation-changes","acknowledgements","funding","special-circumstances","contact-details","conflicts","author-contributions").any(available)){pagebreak(weak:true);author-note()}
    if mode=="complete"{
      if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);supplement()}
    }else{
      if available("supplement") or available("supplementary-caption"){
        block(if brief{[Supplementary material is not accepted for Brief Reports.]}else{[Supplementary information accompanies the manuscript separately.]})
      }
    }
  }
}
