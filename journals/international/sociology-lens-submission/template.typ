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
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"normal",weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  set heading(outlined:true)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure:set block(above:15.6pt,below:15.6pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>[]
  show footnote:f=>{
    counter("lens-endnotes").step()
    context{
      let n=counter("lens-endnotes").get().first()
      [#super(str(n))#metadata((number:n,body:f.body))<lens-endnote>]
    }
  }
  let notes()=context{
    let entries=query(<lens-endnote>)
    if entries.len()>0{
      heading(numbering:none)[Endnotes]
      set text(size:12pt)
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      for item in entries{
        block(width:100%)[#item.value.number. #item.value.body]
      }
    }
  }
  let title()={
    if has(meta.title){block(width:100%,sticky:true,below:15.6pt,strong(text(size:16pt,meta.title)))}
  }
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let pair(k,v)=if has(v){block([#strong[#k:] #v])}
  let ident()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let aff=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if aff.len()>0{block(aff.join("; "))}
      for (k,v) in (("Postal address",a.at("address",default:"")),("Present address",a.at("present_address",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Phone",a.at("phone",default:"")),("Author note",a.at("note",default:""))){pair(k,v)}
      if a.at("corresponding",default:false){block[Corresponding author]}
    }
    section("contact-details",[Correspondence])
  }
  let private()=if named{
    section("acknowledgements",[Acknowledgments])
    section("funding",[Funding])
    section("conflicts",[Conflicts of interest])
    section("ethics",[Ethics approval])
    section("author-contributions",[Author contributions])
    heading(numbering:none)[Data availability statement]
    if has(s("data-availability")){s("data-availability");parbreak()}
    section("ai-declaration",[AI disclosure])
    section("present-address",[Present addresses])
    section("author-note",[Author note])
    section("consent",[Patient consent statement])
    section("permission",[Permission to reproduce material])
    section("trial-registration",[Clinical trial registration])
  }
  let safe()={
    section("conflicts-blind",[Conflicts of interest])
    section("ethics-blind",[Ethics approval])
    if has(s("data-availability-blind")){section("data-availability-blind",[Data availability statement])}
    section("ai-declaration-blind",[AI disclosure])
  }
  let abstract()={
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){heading(numbering:none)[Appendix];s("appendix")}
  if mode=="title"{title();if named{ident();private()};notes()}
  else if mode=="supplement"{title();section("supplement",[Supplementary material]);appendix();notes()}
  else if mode=="cover"{title();ident();if named{section("cover-letter",[Cover letter])};notes()}
  else{
    title()
    ident()
    abstract()
    if has(m("word_count")){pair("Word count",m("word_count"))}
    s("body")
    section("figures",[Figures])
    section("tables",[Tables])
    section("abbreviations",[Abbreviations])
    private()
    safe()
    appendix()
    refs()
    section("figure-legends",[Figure legends])
    section("table-legends",[Table legends])
    if mode=="complete"{section("supplement",[Supplementary material])}
    else if has(s("supplement")){block[Supplementary material is supplied separately.]}
    notes()
  }
}
