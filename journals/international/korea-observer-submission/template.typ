#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=m("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","complete","cover")
  let authors=if named{meta.authors}else{()}
  set document(title:if has(meta.title){meta.title}else{"Untitled manuscript"},author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("I",n.pos().first())+"."}else{n.pos().slice(1).map(str).join(".")+"."})
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:16pt,below:14.3pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"normal",weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  set heading(outlined:true)
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(numbering:none)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure:set block(above:14.3pt,below:14.3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let title()={
    if has(meta.title){block(width:100%,sticky:true,below:14.3pt,strong(text(size:16pt,meta.title)))}
  }
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let pair(k,v)=if has(v){block([#strong[#k:] #v])}
  let ident(full:true)=if named{
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let aff=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if aff.len()>0{block(aff.join("; "))}
      if full{for (k,v) in (("Department",a.at("department",default:"")),("Location",a.at("location",default:"")),("Postal address",a.at("address",default:"")),("Present address",a.at("present_address",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Phone",a.at("phone",default:"")),("Author note",a.at("note",default:""))){pair(k,v)}
      if a.at("corresponding",default:false){block[Corresponding author]}}
    }
    if full{section("contact-details",[Mailing addresses]);section("biography",[Author biographies])}
    else if has(s("biography")) or has(s("contact-details")) or authors.any(a=>("department","location","address","present_address","email","orcid","phone","note").any(k=>has(a.at(k,default:"")))){block[Author biographical information and contact addresses are supplied on the separate title page.]}
  }
  let private()=if named{
    section("acknowledgements",[Acknowledgments])
    section("funding",[Funding])
    section("conflicts",[Conflicts of interest])
    section("ethics",[Ethics approval])
    section("author-contributions",[Author contributions])
    section("data-availability",[Data availability])
    section("ai-declaration",[AI disclosure])
    section("present-address",[Present addresses])
    section("author-note",[Author note])
  }
  let safe()={
    section("conflicts-blind",[Conflicts of interest])
    section("ethics-blind",[Ethics approval])
    section("data-availability-blind",[Data availability])
    section("ai-declaration-blind",[AI disclosure])
  }
  let abstract()={
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:14.3pt,entry-spacing:14.3pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){heading(numbering:none)[Appendix];s("appendix")}
  if mode=="title"{title();ident();private()}
  else if mode=="supplement"{title();section("supplement",[Supplementary material]);appendix()}
  else if mode=="cover"{title();ident();if named{section("cover-letter",[Cover letter])}}
  else{
    title()
    ident(full:mode=="complete")
    abstract()
    s("body")
    section("figures",[Figures])
    section("tables",[Tables])
    section("abbreviations",[Abbreviations])
    if mode=="complete"{private()}
    else if named and ("acknowledgements","funding","conflicts","ethics","author-contributions","data-availability","ai-declaration","present-address","author-note").any(k=>has(s(k))){block[Author declarations are supplied on the separate title page.]}
    safe()
    refs()
    appendix()
    section("figure-legends",[Figure legends])
    section("table-legends",[Table legends])
    if mode=="complete"{section("supplement",[Supplementary material])}
    else if has(s("supplement")){block[Supplementary material is supplied separately.]}
  }
}
