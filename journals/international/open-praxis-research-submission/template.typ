#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,[],[ ],"")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:70.9pt,numbering:none)
  set text(font:("Arial",)+latin-sans,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:1.5pt,spacing:6pt,justify:true,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(above:9pt,below:5pt,sticky:true)
  show heading:set par(justify:false)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:1):upper
  show heading.where(level:2):set text(weight:"regular")
  show heading.where(level:2):upper
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context block(width:100%,sticky:c.position==top,align(left,{set par(justify:false);strong([#if c.numbering!=none{[#lower(c.supplement) #c.counter.display(c.numbering). ]}#lower(c.body)])}))
  set figure(gap:6pt)
  set table(stroke:.4pt,inset:4pt,align:left+top)
  show table.cell:set par(justify:false,first-line-indent:0pt)
  let units(a)=a.at("affiliation_list",default:()).map(u=>{
    let n=if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}
    let country=u.at("country",default:"")
    (n,country).filter(has).join(", ")
  }).filter(has).dedup()
  let title()=if has(meta.title){block(width:100%,below:10pt,sticky:true,{set par(justify:false);align(center,text(size:14pt,weight:"bold",hyphenate:false,meta.title))})}
  let section(k,label,required:false)=if required or has(s(k)){heading(numbering:none,label);if has(s(k)){s(k);parbreak()}}
  let people()=if named{
    heading(numbering:none)[Author affiliations]
    for a in authors{
      let info=(a.name,units(a).join("; "),a.at("email",default:""),a.at("orcid",default:"")).filter(has)
      block(info.join("; "))
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
    }
  }
  let declarations()=if named{
    section("author-contributions",[Author’s contributions (CRediT)],required:true)
    section("sustainable-development-goals",[Sustainable Development Goals (SDGs)],required:true)
    section("author-note",[Authors’ notes])
    section("ai-declaration",[AI disclosure])
    section("data-availability",[Data accessibility statement],required:true)
    section("ethics",[Ethics and consent],required:true)
    section("funding",[Funding information],required:true)
    if not has(s("funding")) and g("no_funding",d:false){[Not applicable.];parbreak()}
    section("acknowledgements",[Acknowledgements],required:true)
    if not has(s("acknowledgements")) and g("no_acknowledgements",d:false){[Not applicable.];parbreak()}
    section("competing-interests",[Competing interests],required:true)
    if not has(s("competing-interests")) and g("no_competing_interests",d:false){[The authors declare no competing interests.];parbreak()}
    section("social-media",[Author social media])
  }
  let front()={
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{heading(numbering:none)[Keywords];block(meta.keywords_list.map(lower).join("; "))}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);context block(width:100%,sticky:true,[#strong[Appendix #counter(heading).display("A"). #h.body]])}
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(level:1)[Appendix]}
    c
  }
  let supplement()={set figure(numbering:"S1");section("supplementary",[Supplementary material]);section("supporting-information",[Supporting information])}
  if mode=="title-page"{
    block(width:100%,stroke:(bottom:.75pt),below:10pt,align(center,strong[Title Page]))
    block([#strong[Title of the manuscript:] #meta.title])
    if has(s("abstract")){block(strong[Abstract:]);s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.map(lower).join("; ")])}
    people();declarations();return
  }
  if mode=="supplement"{title();supplement();return}
  title()
  if named{people()}
  front()
  s("body")
  s("tables")
  s("figures")
  section("figure-legends",[Figure legends])
  declarations()
  refs()
  appendix()
  if mode=="complete"{if has(s("supplementary")) or has(s("supporting-information")){pagebreak(weak:true);supplement()}}
  else if has(s("supplementary")) or has(s("supporting-information")){block(emph([Supplementary material is supplied separately.]))}
}
