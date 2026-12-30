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
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,x) in (("Present address",a.at("present_address",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(x){block([#lab: #x])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Additional author information","author-information")
    sect("Contact details","contact-details")
    sect("Present address details","present-address")
    sect("Author biographies","author-biography")
  }
  let abstract()={
    let reg=if named{"trial-registration"}else{"trial-registration-blind"}
    let parts=(("Background",("abstract-background","abstract-objective","abstract-objectives")),("Methods",("abstract-method","abstract-methods")),("Results",("abstract-results",)),("Conclusions",("abstract-conclusion","abstract-conclusions")))
    if available("abstract") or parts.any(p=>p.at(1).any(available)){
      heading(numbering:none)[Abstract]
      if available("abstract"){s("abstract");parbreak()}
      for (h,ks) in parts{if ks.any(available){block([#strong(h): #ks.filter(available).map(s).join([ ])])}}
      if available(reg){block([*Trial registration:* #s(reg)])}
    }else{sect("Trial registration",reg)}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.3in)}else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let bits=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:bits.len())
      {
        for c in (heading,figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        if cuts.len()==0{heading([])}
        bits.slice(start,stop).join()
      }
    }
  }


  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show:oni-figures
  let supplemental()=if available("supplement"){
    heading(numbering:none)[Supplementary material]
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    s("supplement")
    if available("supplementary-caption"){sect("Supplementary captions","supplementary-caption")}
  }else{sect("Supplementary captions","supplementary-caption")}
  let ai=if named{("ai-methods","ai-declaration")}else{("ai-methods-blind","ai-declaration-blind")}
  let ai-content()=for k in ai{if available(k){block([*AI use disclosure:* #s(k)])}}
  let main-body()={
    let sequence=(("introduction","Background"),("methods","Methods"),("results","Results"),("discussion","Discussion"),("conclusions","Conclusions"))
    let keys=sequence.map(p=>p.first())
    let b=s("body")
    let bits=if available("body"){b.at("children",default:(b,))}else{()}
    let groups=()
    let group=(head:none,items:())
    for n in bits{
      if n.func()==heading and n.depth==1{if group.head!=none or group.items.len()>0{groups.push(group)};group=(head:n,items:())}else{group.items.push(n)}
    }
    if group.head!=none or group.items.len()>0{groups.push(group)}
    let match-h(h)=if h==none{()}else{
      let k=lower(number-text(h.body))
      if k in ("results and discussion","results & discussion"){("results","discussion")}
      else if k in ("discussion and conclusions","discussion and conclusion"){("discussion","conclusions")}
      else{let k=(background:"introduction",method:"methods","materials and methods":"methods",methodology:"methods",conclusion:"conclusions").at(k,default:k);if k in keys{(k,)}else{()}}
    }
    let represented=groups.map(x=>match-h(x.head)).flatten()
    let emitted=()
    for group in groups{
      let match=match-h(group.head)
      if match.len()>0{let at=keys.position(k=>k==match.first());for (key,h) in sequence.slice(0,at){if key not in represented and key not in emitted{sect(h,key);if key=="methods" and ai.any(available){if not available(key){heading(numbering:none)[Methods]};ai-content()};emitted.push(key)}}}
      if group.head!=none{group.head}
      for key in match{if key not in emitted and available(key){s(key);parbreak()}}
      group.items.join()
      if "methods" in match and "methods" not in emitted{ai-content()}
      emitted+=match
      parbreak()
    }
    for (key,h) in sequence{if key not in emitted{sect(h,key);if key=="methods" and ai.any(available){if not available(key){heading(numbering:none)[Methods]};ai-content()}}}
    s("tables");s("figures");sect("Additional figure captions","figure-legends")
  }
  let decls()={
    let na=g("not_applicable_declarations").split(regex("[[:space:]]*;[[:space:]]*"))
    let fields=(
      ("Ethics approval and consent to participate",if named{"ethics"}else{"ethics-blind"}),
      ("Consent for publication",if named{"consent-publication"}else{"consent-publication-blind"}),
      ("Availability of data and materials",if named{"data-availability"}else{"data-availability-blind"}),
      ("Competing interests",if named{"conflicts"}else{"conflicts-blind"}),
      ("Funding",if named{"funding"}else{"funding-blind"}),
      ("Authors’ contributions",if named{"author-contributions"}else{""}),
      ("Acknowledgements",if named{"acknowledgements"}else{""}),
      ("Authors’ information",if named{"authors-information"}else{""}),
      ("Permissions",if named{"permissions"}else{""})
    )
    if fields.any(p=>p.at(1)!="" and (available(p.at(1)) or p.first() in na)){
      heading(numbering:none)[Declarations]
      for (h,k) in fields{if k!="" and (available(k) or h in na){heading(level:2,numbering:none,h);if available(k){s(k)}else{[Not applicable]};parbreak()}}
    }
  }
  let extra()={appendix();supplemental()}
  if mode=="cover"{title();ident();if named{sect("Cover letter","cover-letter")}}
  else if mode=="checklist"{title();sect("Reporting checklist","reporting-checklist")}
  else if mode=="supplement"{title();extra();refs()}
  else{
    title()
    if named{ident()}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    abstract()
    if available("contributions-to-literature"){
      heading(numbering:none)[Contributions to the literature]
      let b=s("contributions-to-literature")
      let has-list(x)=if x==none{false}else if x.func()==list or x.func()==list.item{true}else{x.at("children",default:()).any(has-list) or has-list(x.at("body",default:none))}
      if has-list(b){b}else{list(b)}
    }
    main-body()
    sect("Abbreviations","abbreviations")
    sect("Notes","notes")
    decls()
    refs()
    if mode=="complete"{extra();sect("Reporting checklist","reporting-checklist");if named{sect("Cover letter","cover-letter")}}
    else{
      if available("appendix") or available("supplement") or available("supplementary-caption"){block([Additional material is supplied separately.])}
      if available("reporting-checklist"){block([The reporting checklist is supplied separately.])}
      if named and available("cover-letter"){block([The cover letter accompanies the submission.])}
    }
  }
}
