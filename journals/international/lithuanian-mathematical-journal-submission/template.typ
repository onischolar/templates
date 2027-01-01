#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let mode=meta.at("document_part",default:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let journal="Lithuanian Mathematical Journal"
  let size=10.96pt
  let baseline=11.96pt
  let small=9.96pt
  let headsize=9.96pt
  let title-size=17.22pt
  let short=if has(g("running_title")){g("running_title")}else{meta.title}
  let shortnames=if named{if has(g("running_authors")){g("running_authors")}else{authors.map(a=>a.name).join(", ")}}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(left:63.89pt,right:69.90pt,top:132pt,bottom:49pt),header-ascent:24pt,footer-descent:24pt,header:context{
    set text(size:headsize,style:"italic")
    if here().page()==1{[Lithuanian Mathematical Journal — Author’s version]}else{align(center,if calc.odd(here().page()){short}else{if named and has(shortnames){shortnames}else{short}})}
  },footer:context{align(center,text(size:headsize,counter(page).display()))})
  set text(font:latin-serif,size:size,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:5mm,leading:baseline - size,spacing:baseline - size,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:size,weight:"bold")
  show heading:set block(above:baseline,below:baseline*.5,sticky:true)
  show heading.where(level:1):set text(size:11.96pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set block(above:baseline,below:baseline/2)
  show heading.where(level:2):set text(size:size)
  show heading.where(level:3):set text(size:small)
  
  show heading.where(level:3):set block(above:baseline/2,below:0pt)
  show heading.where(level:4):set block(above:baseline/2,below:0pt)
  set enum(numbering:"(1)")
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:small)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption:set align(center)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:headsize)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let section(label,v)=if has(v){block(width:100%,above:baseline,below:baseline/2,[#strong(label) #v]);parbreak()}
  let msc()=if has(g("msc_codes")){[ #emph[MSC:] #g("msc_codes")];parbreak()}
  let keys()=if meta.keywords_list.len()>0{[#emph[Keywords:] #meta.keywords_list.join(", ")];parbreak()}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:small,leading:2.5pt,entry-spacing:2.5pt)}else{s("bib_manual")}
  }
  let elems(x)=x.fields().at("children",default:(x,))
  let shared=counter("lem-shared")
  let kinds=("theorem","lemma","proposition","corollary","definition","example","remark","algorithm")
  let section-content(run,ch,appendix)={
    let num(n)=if ch==0{str(n)}else{numbering(if appendix{"A.1"}else{"1.1"},ch,n)}
    set math.equation(numbering:n=>[(#num(n))])
    show figure.where(kind:"theorem").or(..kinds.slice(1).map(k=>figure.where(kind:k))):set figure(numbering:n=>num(calc.max(1,shared.get().first())))
    set figure(numbering:num) if appendix
    oni-run-in-headings({for item in run{if item.func()==figure and item.kind in kinds{shared.step()};item}},levels:range(3,11))
  }
  let body(content,appendix:false)=context{
    let ch=counter(heading).get().first()
    let run=()
    for item in elems(content){
      if item.func()==heading and item.at("depth",default:1)==1{
        if run.len()>0{section-content(run,ch,appendix)}
        run=()
        ch+=1
        shared.update(0)
        counter(math.equation).update(0)
        for kind in ("theorem","lemma","proposition","corollary","definition","algorithm"){counter(figure.where(kind:kind)).update(0)}
        if appendix{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)}
      }
      run.push(item)
    }
    if run.len()>0{section-content(run,ch,appendix)}
  }
  let response=s(if named{"response-letter"}else{"response-letter-blind"})
  let supplement()={heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);s("supplementary");section([Supplementary captions.],s("supplementary-caption"))}
  if mode=="response"{
    set page(paper:"a4",margin:25mm,header:none)
    set text(size:12pt)
    block(width:100%,below:10pt,strong[Response to reviewers])
    block(width:100%,below:8pt,strong(meta.title))
    if named{authors.map(a=>a.name).join(", ");parbreak()}
    response
  }else if mode=="supplement"{block(strong(meta.title));if named{authors.map(a=>a.name).join(", ");parbreak()};supplement();bib()}
  else{
    v(60pt)
    align(center,{
      set par(first-line-indent:0pt,justify:false)
      block(width:100%,below:18pt,sticky:true,text(size:title-size,weight:"bold",meta.title))
      if named{
        let marked=authors.filter(x=>x.at("corresponding",default:false))
        let fallback=authors.find(x=>has(x.at("email",default:"")))
        for a in authors{
          block(width:100%,above:8pt,below:5pt,sticky:true,strong(a.name))
          let orgs=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has)
          let contact=orgs+("department","address","location").map(k=>a.at(k,default:"")).filter(has)
          if contact.len()>0{block(width:100%,text(size:small,contact.join("; ")))}
          if has(a.at("email",default:"")){block(width:100%,text(size:small,[(e-mail: #a.email)#if a in marked or (marked.len()==0 and a==fallback){[ (corresponding author)]}]))}
          if has(a.at("orcid",default:"")){block(width:100%,text(size:small,[ORCID: #a.orcid]))}
        }
        if has(g("dedicatory")){block(text(style:"italic",g("dedicatory")))}
        if present("source-note"){block(s("source-note"))}
      }else if present("source-note-blind"){block(s("source-note-blind"))}
    })
    {
      set par(first-line-indent:0pt)
      set text(size:small)
      if has(s("abstract")){block(width:100%,above:18pt,[#strong[Abstract.] #s("abstract")]);parbreak()}
      msc();keys()
    }
    counter(footnote).update(0)
    if has(s("body")){body(s("body"))}
    if has(s("appendix")){
      shared.update(0);counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context{block(width:100%,above:baseline,below:baseline/2,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))}
      let ap=s("appendix")
      body(if elems(ap).any(x=>x.func()==heading and x.at("depth",default:1)==1){ap}else{heading(depth:1)[Appendix]+ap},appendix:true)
    }
    if present("figures"){s("figures")}
    if present("tables"){s("tables")}
    section([Additional notes.],s("notes"))
    section([Figure legends.],s("figure-legends"));section([Table legends.],s("table-legends"))
    if named{section([Acknowledgment.],s("acknowledgements"));section([Author details.],s("author-details"))}
    for (label,k) in (([Funding.],"funding"),([Competing interests.],"conflicts"),([Author contributions.],"author-contributions"),([Data availability.],"data-availability"),([AI disclosure.],"ai-declaration")){section(label,s(if named{k}else{k+"-blind"}))}
    if mode=="main"{if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()};section([Supplementary captions.],s("supplementary-caption"))}
    if has(response) and mode=="main"{[The response to reviewers is supplied separately.];parbreak()}
    bib()
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supplement()}else{section([Supplementary captions.],s("supplementary-caption"))}
      if has(response){pagebreak(weak:true);heading(numbering:none)[Response to reviewers];response}
    }
  }
}
