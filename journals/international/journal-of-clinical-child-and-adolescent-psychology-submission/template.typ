#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k,b)=if named{k}else{b}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:context pdf.artifact({
    set text(font:("Times New Roman",)+latin-serif,size:12pt)
    grid(columns:(1fr,auto),if has(g("running_head")){[#if counter(page).get().first()==1{[Running head: ]} #upper(g("running_head"))]},counter(page).display("1"))
  }))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):h=>strong([#h.body#if not number-text(h.body).ends-with("."){[.]} ])
  show heading.where(level:4):h=>strong(emph([#h.body#if not number-text(h.body).ends-with("."){[.]} ]))
  show heading.where(level:5):h=>emph([#h.body#if not number-text(h.body).ends-with("."){[.]} ])
  set math.equation(numbering:"(1)")
  set table(align:left+top,stroke:(left:none,right:none,top:.5pt,bottom:.5pt),inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show raw.where(block:true):oni-raw-block
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,x) in (("Present address",a.at("present_address",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(x){block([#lab: #x])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Contact details","contact-details");sect("Present address details","present-address")
  }
  let abs()={
    let fields=(("Objective","abstract-objective"),("Method","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusions"))
    if available("abstract") or fields.any(p=>available(p.at(1))){
      heading(numbering:none)[Abstract]
      set par(first-line-indent:0pt)
      let parts=fields.filter(p=>available(p.at(1))).map(p=>[#strong[#p.at(0):] #s(p.at(1))])
      if parts.len()>0{parts.join([ ]);parbreak()}
      if available("abstract"){s("abstract");parbreak()}
    }
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
    sect("Trial registration",safe("trial-registration","trial-registration-blind"))
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let private()=if named and (("author-note","acknowledgements","funding","author-contributions","conflicts").any(available) or g("conflict_status")=="none"){
    heading(numbering:none)[Author Note]
    for (lab,k) in (("","author-note"),("Acknowledgments","acknowledgements"),("Funding","funding"),("Author contributions","author-contributions"),("Conflicts of interest","conflicts")){
      if available(k){if has(lab){strong([#lab: ])};s(k);parbreak()}
    }
    if not available("conflicts") and g("conflict_status")=="none"{[The authors declare no competing interests.]}
  }
  let declarations()={
    sect("Ethics statement",safe("ethics","ethics-blind"))
    sect("Consent to participate",safe("consent-participate","consent-blind"))
    sect("Consent for publication",safe("consent-publication","consent-publication-blind"))
    let dk=safe("data-availability","data-availability-blind")
    let mk=safe("materials-availability","materials-availability-blind")
    let ck=safe("code-availability","code-availability-blind")
    let pk=safe("preregistration","preregistration-blind")
    let op=safe("open-practices","open-practices-blind")
    if (dk,mk,ck,pk,op).any(available){
      heading(numbering:none)[Data and materials availability]
      s(op)
      for (lab,k) in (("Data availability",dk),("Materials availability",mk),("Code availability",ck),("Preregistration",pk)){
        if available(k){strong([#lab: ]);s(k);parbreak()}
      }
    }
    let conflict=safe("conflicts","conflicts-blind")
    if not named and available(conflict){sect("Competing interests",conflict)}else if not named and g("conflict_status")=="none"{heading(numbering:none)[Competing interests];[The authors declare no competing interests.]}
    sect("AI use declaration",safe("ai-declaration","ai-declaration-blind"))
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let descriptions=graphic-alt(if p==none{f.body}else{p.body}).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        block(width:100%,above:6pt,below:6pt,align(center,[Insert #f.supplement #n here]))
      }else{f}
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>])
      block(width:100%,above:6pt,below:6pt,align(center,[The table appears after the references.]))
    }
    body
  }
  let deferred(kind,break-first:true)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if break-first or i>0{pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if kind==table and r.n!=none{
        block(width:100%,sticky:true,[#r.supplement #r.n])
        if r.title!=none{block(width:100%,below:8pt,sticky:true,emph(r.title))}
      }
      align(center,r.body)
      if kind==image and r.n!=none{block(width:100%,above:8pt,[#emph[#r.supplement #(r.n).] #r.title])}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let appendix()={
    let material=s("appendix")
    if has(material){
      let pieces=material.at("children",default:(material,))
      let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      let count=calc.max(1,cuts.len())
      for i in range(count){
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
          show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,strong([Appendix #letter#if lower(number-text(h.body)) not in ("appendix","appendix "+lower(letter)){linebreak();h.body}])))
          if cuts.len()==0{heading(level:1,[Appendix])}
          oni-run-in-headings(pieces.slice(start,end).join(),levels:(3,4,5))
        }
      }
    }
  }
  let supplement()={sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption")}
  let cover()=if named{title();ident();private();sect("Cover letter","cover-letter");sect("Suggested reviewers","suggested-reviewers");sect("Reviewers to exclude","excluded-reviewers")}
  if mode=="title"{title();ident();private()}
  else if mode=="cover"{cover()}
  else if mode=="supplement"{title();supplement();refs()}
  else{
    title()
    if named{ident();private()}
    if available("body") or available("abstract") or ("abstract-objective","abstract-methods","abstract-results","abstract-conclusions").any(available){pagebreak(weak:true)}
    abs()
    if available("body"){pagebreak(weak:true);title()}
    capture({if available("body"){oni-run-in-headings(s("body"),levels:(3,4,5))};s("tables");s("figures")})
    declarations();refs();deferred(table);deferred(image);appendix()
    if mode=="complete"{
      if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);supplement()}
      if named and ("cover-letter","suggested-reviewers","excluded-reviewers").any(available){pagebreak(weak:true);cover()}
    }else{
      if ("supplement","supplementary-caption").any(available){block([Supplementary material is supplied separately.])}
      if named and ("cover-letter","suggested-reviewers","excluded-reviewers").any(available){block([Cover letter and reviewer information are supplied separately.])}
    }
  }
}
