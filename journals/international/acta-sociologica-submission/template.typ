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
  let declarations(include-data:true)=if named{
    sect("Author note","author-note")
    sect("Acknowledgements","acknowledgements")
    sect("Author Contributions","author-contributions")
    heading(numbering:none)[Statements and Declarations]
    for (lab,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")).filter(p=>include-data or p.at(1)!="data-availability"){
      heading(level:2,numbering:none,lab)
      if available(k){s(k)}
      if k=="data-availability" and has(g("preregistered_record")){block([*Preregistration:* #g("preregistered_record")])}
      parbreak()
    }
    sect("AI use disclosure","ai-declaration")
  }
  let anonymous-statements()=if not named{
    for (lab,k) in (("Ethical considerations","ethics-blind"),("Consent to participate","consent-blind"),("Consent for publication","consent-publication-blind"),("Competing interests","conflicts-blind"),("AI use disclosure","ai-declaration-blind")){sect(lab,k)}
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
  let nc=counter("submission-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<submission-endnote>).any(n=>n.value.origin==e.note.location()) and not query(<tcs-source-note>).any(m=>m.value==e.note.location()){e}}
  let endnotes()=context{
    let entries=query(<submission-endnote>).map(e=>e.value)
    if entries.len()>0 or available("notes"){
      heading(numbering:none)[Notes]
      for e in entries{block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#super(str(e.index)) #e.body])}
      if available("notes"){s("notes")}
    }
  }
  let flow()={
    s("body")
    s("tables");s("figures");appendices()
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image{
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let legend=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let descriptions=graphic-alt(original).filter(a=>has(a) and (legend==none or a.replace(regex("[[:space:]]+")," ")!=number-text(legend).replace(regex("[[:space:]]+")," "))).dedup()
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((n:n,body:original,caption:legend,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:if descriptions.len()>0{descriptions.join("; ")}else{none}))<tcs-art>])
        if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n here.]))}
      }else if not source-only{f}
    }
    if source-only{
      set figure(alt:"Source element")
      show text:none
      show raw:none
      show image:none
      show line:none
      set heading(bookmarked:false)
      show heading:none
      show table:none
      show quote:q=>q.body
      show ref:none
      set math.equation(alt:"Equation")
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<tcs-source-note>])}
      show list:none
      show enum:none
      show parbreak:none
      show pagebreak:none
      body
    }else{body}
  }
  let art(display:false)=context{
    let items=query(<tcs-art>).map(m=>m.value)
    if not display and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        figure(x.body,kind:image,caption:x.caption,numbering:if x.n==none{none}else{_=>x.n},alt:x.alt)
      }else if x.caption!=none{block(width:100%,[ #strong[Figure#if x.n!=none{[ #x.n]}.] #x.caption])}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
    sect("Additional figure legends","figure-legends")
  }
  if mode=="title"{title();ident();declarations()}
  else if mode=="cover"{if named{title();ident();sect("Cover letter","cover-letter")}}
  else if mode=="figures"{capture(flow(),source-only:true);art(display:true)}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption")}
  else{
    title();ident();abstract()
    {
      show footnote:it=>context{
        nc.step()
        context{let i=nc.get().first();[#metadata((index:i,body:it.body,origin:it.location()))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]}
      }
      flow()
    }
    if mode=="complete"{declarations(include-data:false)}
    else if named and ("acknowledgements","author-contributions","funding","conflicts","ethics","data-availability","ai-declaration","consent-participate","consent-publication").any(available){block([Author acknowledgements and declarations are supplied on the separate title page.])}
    anonymous-statements()
    if named{
      if available("data-availability") or has(g("preregistered_record")){
        heading(numbering:none)[Data availability]
        if available("data-availability"){s("data-availability")}
        if has(g("preregistered_record")){block([*Preregistration:* #g("preregistered_record")])}
      }
    }else{sect("Data availability","data-availability-blind")}
    endnotes()
    refs()
    sect("Figure legends","figure-legends")
    if mode=="complete" or g("supplement_placement",d:"separate")=="inline"{sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption");if mode=="complete" and named{sect("Cover letter","cover-letter")}}
    else{
      if available("supplement") or available("supplementary-caption"){block(width:100%,text(style:"italic",[Supplementary material is supplied separately.]))}
    }
    if mode!="complete" and named and available("cover-letter"){block(width:100%,text(style:"italic",[The cover letter is supplied separately.]))}
  }
}
