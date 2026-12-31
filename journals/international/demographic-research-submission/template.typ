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
  set page(paper:"a4",margin:1in)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
    set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:left)
  set enum(numbering:"(1)")
  show: oni-figures
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,sticky:true,below:15.6pt,align(center,strong(meta.title)))}
  let author-info()=if named{
    set par(first-line-indent:0pt)
    for (i,a) in people.enumerate(){
      block(width:100%,sticky:true,strong(a.name))
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,v) in (("Academic degree",a.at("degree",default:"")),("Department",a.at("department",default:"")),("Location",a.at("location",default:"")),("Position",a.at("position",default:"")),("Homepage",a.at("homepage",default:"")),("Address",a.at("address",default:"")),("Present address",a.at("present_address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Author note",a.at("note",default:""))){if has(v){block([#lab: #v])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Correspondence details","contact-details")
    sect("Present address details","present-address")
    sect("Academic degrees and homepages","academic-degrees")
    sect("Author profile","author-biography")
    sect("Author contributions","author-contributions")
    sect("Author note","author-note")
    sect("Consent to participate","consent-participate")
    sect("Consent for publication","consent-publication")
    sect("Permissions","permissions")
    sect("Funding","funding")
    sect("Conflict of interest","conflicts")
    sect("Ethics approval","ethics")
    if has(g("correspondence_fax")){block([Fax: #g("correspondence_fax")])}
    if has(g("word_count")){block([Full word count: #g("word_count")])}
    if has(g("word_count_main")){block([Word count excluding notes and references: #g("word_count_main")])}
  }
  let abstract()={
    heading(numbering:none)[Abstract]
    if available("abstract"){s("abstract");parbreak()}
    for (lab,k) in (("BACKGROUND","abstract-background"),("OBJECTIVE","abstract-objective"),("METHODS","abstract-methods"),("RESULTS","abstract-results"),("CONCLUSIONS","abstract-conclusions"),("CONTRIBUTION","abstract-contribution")){
      if available(k) or k=="abstract-contribution"{block(width:100%,above:6pt,sticky:true,strong(lab));if available(k){s(k);parbreak()}}
    }
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()=context if available("appendix"){
    let main-headings=counter(heading).get()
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
    counter(heading).update(main-headings)
  }
  let data()={
    heading(numbering:none)[Data Availability Statement]
    let key=if named{"data-availability"}else{"data-availability-blind"}
    if available(key){s(key)}
  }
  let disclosure()=sect("Disclosure about the AI use",if named{"ai-declaration"}else{"ai-declaration-blind"})
  let body()={
    show link:l=>if type(l.dest)==str{
      let visible=number-text(l.body)
      if visible==l.dest{[Web resource#footnote(text(l.dest))]}
      else{[#l.body#footnote(text(l.dest))]}
    }else{l}
    s("body")
    s("figures");s("tables")
  }
  if mode=="title"{title();author-info();data()}
  else if mode=="cover"{title();if named{sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{title();sect("Supporting materials","supplement");sect("Supplementary captions","supplementary-caption")}
  else if mode=="readme"{title();sect("Replication README","replication-readme")}
  else{
    if named{title();author-info();if available("body") or available("abstract") or available("abstract-contribution"){pagebreak(weak:true)}}
    title()
    abstract()
    body()
    sect("Figure legends","figure-legends")
    if available("notes"){heading(numbering:none)[Endnotes];s("notes")}
    appendix()
    if not named{sect("Ethics approval","ethics-blind");sect("Conflict of interest","conflicts-blind")}
    data()
    disclosure()
    if named and available("acknowledgements"){heading[Acknowledgments];s("acknowledgements")}
    refs()
    if mode=="complete"{
      sect("Supporting materials","supplement");sect("Supplementary captions","supplementary-caption");sect("Replication README","replication-readme")
      if named and available("cover-letter"){pagebreak(weak:true);sect("Cover letter","cover-letter")}
    }else{
      if available("supplement") or available("supplementary-caption"){block(width:100%,text(style:"italic",[Supporting material is supplied separately.]))}
      if available("replication-readme"){block(width:100%,text(style:"italic",[Replication README is supplied separately.]))}
    }
  }
}
