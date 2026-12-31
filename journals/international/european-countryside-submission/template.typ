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
  set par(first-line-indent:(amount:.5in,all:false),leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:none)
  show heading:set align(left)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:8.7pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set math.equation(numbering:"(1)",number-align:right)
  show: oni-figures
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,sticky:true,below:8.7pt,strong(meta.title))}
  let byline()=if named and people.len()>0{block(people.map(a=>a.name).join(", "))}
  let ident()=if named{
    heading(numbering:none)[Author information]
    set par(first-line-indent:0pt,justify:false)
    for a in people{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (label,v) in (("Academic title",a.at("academic_title",default:"")),("Degree",a.at("degree",default:"")),("Department",a.at("department",default:"")),("Location",a.at("location",default:"")),("Postal address",a.at("address",default:"")),("Present address",a.at("present_address",default:"")),("Phone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Author note",a.at("note",default:""))){if has(v){block([#label: #v])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Contact details","contact-details")
    sect("Author notes","author-note")
    sect("Author academic and scientific titles","author-degrees")
    sect("Present address details","present-address")

  }
  let abstract()={
    if available("abstract") or available(if named{"trial-registration"}else{"trial-registration-blind"}){heading(numbering:none)[Abstract];s("abstract");if available(if named{"trial-registration"}else{"trial-registration-blind"}){block([*Trial registration:* #s(if named{"trial-registration"}else{"trial-registration-blind"})])};parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.join(", ")])}
    sect(if has(g("abstract_language")){[Abstract (#g("abstract_language"))]}else{[Additional language abstract]},"translated-abstract")
    heading(numbering:none)[Highlights]
    if available("highlights"){s("highlights")}

  }
  let anonymous-statements()=if not named{
    for (lab,k) in (("Ethical considerations","ethics-blind"),("Consent to participate","consent-blind"),("Consent for publication","consent-publication-blind"),("Competing interests","conflicts-blind"),("Data availability","data-availability-blind"),("Funding","funding-blind")){sect(lab,k)}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[Academic References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:1.27cm)}else{s("bib_manual")}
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
  show footnote.entry:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set footnote.entry(gap:8.7pt,clearance:12pt)

  let flow()={s("body");s("tables");s("figures");appendices()}

  if mode=="references"{title();refs();sect("Other Sources","other-sources");return}
  if mode=="supplement"{title();sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption");return}
  title();byline();abstract()
  flow()
  if available("notes"){block([#footnote(s("notes"))])}

  if named{
    sect("Biographical note","biography")

    sect("Author contributions","author-contributions")

    sect("Competing interests","conflicts")
    sect("Data availability","data-availability")
    sect("Ethical considerations","ethics")
    sect("Consent to participate","consent-participate")
    sect("Consent for publication","consent-publication")

  }else{anonymous-statements()}
  heading(numbering:none)[Acknowledgements]
  if named{s("acknowledgements");if available("funding"){parbreak();s("funding")}}
  block(strong[AI declaration])
  if available(if named{"ai-declaration"}else{"ai-declaration-blind"}){s(if named{"ai-declaration"}else{"ai-declaration-blind"})}
  refs()
  sect("Other Sources","other-sources")
  ident()
  sect("Figure legends","figure-legends")
  if mode=="complete"{sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption")}
  else if available("supplement") or available("supplementary-caption"){block([Supplementary material is supplied separately.])}
}
