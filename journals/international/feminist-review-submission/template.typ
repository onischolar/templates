#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:false),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set align(left)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show: oni-figures
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,sticky:true,below:15.6pt,align(center,strong(meta.title)))}
  let ident()=if named{
    set par(first-line-indent:0pt,justify:false)
    for a in people{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (label,v) in (("Department",a.at("department",default:"")),("Location",a.at("location",default:"")),("Postal address",a.at("address",default:"")),("Present address",a.at("present_address",default:"")),("Phone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Author note",a.at("note",default:""))){if has(v){block([#label: #v])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Contact details","contact-details")
    sect("Present address details","present-address")

  }
  let abstract()={
    if available("abstract") or available(if named{"trial-registration"}else{"trial-registration-blind"}){heading(numbering:none)[Abstract];s("abstract");if available(if named{"trial-registration"}else{"trial-registration-blind"}){block([*Trial registration:* #s(if named{"trial-registration"}else{"trial-registration-blind"})])};parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.join(", ")])}

  }
  let declarations()=if named{
    sect("Author note","author-note")
    sect("Author biographies","biography")
    sect("Acknowledgements","acknowledgements")
    heading(numbering:none)[Author Contributions]
    if available("author-contributions"){s("author-contributions")}
    heading(numbering:none)[Statements and Declarations]
    for (lab,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")){
      heading(level:2,numbering:none,lab)
      if available(k){s(k)}
      parbreak()
    }
    sect("AI use disclosure","ai-declaration")
  }
  let anonymous-statements()=if not named{
    for (lab,k) in (("Ethical considerations","ethics-blind"),("Consent to participate","consent-blind"),("Consent for publication","consent-publication-blind"),("Competing interests","conflicts-blind"),("Data availability","data-availability-blind"),("AI use disclosure","ai-declaration-blind")){sect(lab,k)}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1.27cm)}else{s("bib_manual")}
  }
  let appendices()=if available("appendix"){
    let material=s("appendix")
    let parts=material.at("children",default:(material,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:parts.len())
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation,heading){counter(c).update(0)}
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        if cuts.len()==0{heading([])}
        parts.slice(start,stop).join()
      }
    }
  }
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(gap:15.6pt,clearance:12pt)
  show footnote.entry:e=>if mode!="figures"{e}
  let flow()={s("body");s("tables");s("figures");appendices()}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body, source-only:false, tables:true, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let descriptions=graphic-alt(if p==none{f.body}else{p.body}).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{
          if f.kind==image and mode=="complete" or f.kind==table and true{f}
          else if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert Table #n here — table supplied separately.\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n here — figure supplied separately.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>if true and not source-only{t}else{pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here — table supplied separately.\]]))}
      ])}
      if source-only{
        set heading(bookmarked:false)
        show footnote.entry:none
        show selector(text).or(raw,line,heading,ref,math.equation,list,enum,parbreak,pagebreak):none
        show quote:q=>q.body
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind,break-first:true)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if break-first or i>0{pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if r.n!=none{
        block(width:100%,above:0pt,below:15.6pt,sticky:true,strong([#r.supplement #r.n]))
        if r.title!=none{block(width:100%,below:15.6pt,sticky:true,emph(r.title))}
      }
      if r.kind==table{align(center,r.body)}else{align(center,r.body)}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }

  let captions()=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==image)
    if rows.len()>0{
      pagebreak(weak:true)
      heading(numbering:none)[Figure captions]
      for r in rows{
        block(width:100%,above:15.6pt,below:8pt,[#strong[#r.supplement #r.n] #if r.title!=none{r.title}])
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
      }
    }
  }

  if mode=="title"{title();ident();declarations()}
  else if mode=="cover"{title();sect("Cover letter",if named{"cover-letter"}else{"cover-letter-blind"})}
  else if mode=="figures"{capture(flow(),source-only:true,tables:false,images:true);deferred(image,break-first:false)}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption")}
  else{
    title();ident();abstract()
    if mode=="complete"{flow()}else{capture(flow(),tables:false)}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if has(g("manuscript_date")){block([Date: #g("manuscript_date")])}
    if mode=="complete"{declarations()}
    else if named and ("acknowledgements","author-contributions","funding","conflicts","ethics","data-availability","ai-declaration","consent-participate","consent-publication").any(available){block([Author declarations are supplied on the separate title page.])}
    anonymous-statements()
    sect("Notes","notes")
    refs()
    if mode!="complete"{captions()}
    sect("Figure legends","figure-legends")
    if mode=="complete"{sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption");sect("Cover letter",if named{"cover-letter"}else{"cover-letter-blind"})}
    else if available("supplement") or available("supplementary-caption"){block([Supplementary material is supplied separately.])}
  }
}
