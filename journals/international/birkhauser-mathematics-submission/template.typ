#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let mjm=g("target_journal",d:"aem")=="mjm"
  let venue=if mjm{[Milan Journal of Mathematics]}else{[Aequationes Mathematicae]}
  let short=g("short_title")
  let short-authors=if named and authors.len()>0{authors.map(a=>a.name).join(", ")}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:if mjm{193mm}else{155mm},height:if mjm{260mm}else{235mm},
    margin:if mjm{(x:34mm,y:37.5mm)}else{(x:19mm,y:21mm)},
    numbering:none,header:context{
      let n=counter(page).get().first()
      if n>1{
        set text(size:9pt)
        if calc.odd(n){align(right,[#short #h(1fr) #n])}
        else{align(left,[#n #h(1fr) #short-authors])}
      }
    })
  set text(font:("New Computer Modern",)+latin-serif,size:if mjm{11pt}else{10pt},lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:if mjm{2.65pt}else{2.25pt},spacing:if mjm{2.65pt}else{2.25pt},first-line-indent:8mm,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:12pt,below:5pt,sticky:true)
  show heading.where(level:2):set text(size:if mjm{11pt}else{10pt})
  show heading.where(level:3):set text(size:if mjm{11pt}else{10pt},style:"italic")
  set math.equation(numbering:"(1)")
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt)
  show table.cell:set par(first-line-indent:0pt,justify:false)
  let field(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let contacts()=if named{
    heading(numbering:none)[Author addresses]
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    for a in authors{
      a.name;parbreak()
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let other=("department","location","address","country").map(k=>a.at(k,default:"")).filter(has).dedup()
      for u in (units+other).dedup(){u;parbreak()}
      if has(a.at("email",default:"")){[e-mail: #link("mailto:"+a.email,a.email)];parbreak()}
      if has(a.at("orcid",default:"")){[ORCID: #a.orcid];parbreak()}
      if has(a.at("present_address",default:"")){[Present address: #a.present_address];parbreak()}
      v(4pt,weak:true)
    }
  }
  let front()={
    block(width:100%,above:0pt,below:14pt,sticky:true,text(size:if mjm{20pt}else{17.2pt},weight:"bold",meta.title))
    if named and authors.len()>0{block(width:100%,below:17pt,text(size:12pt,authors.map(a=>a.name).join(", ")))}
    if named and (has(s("acknowledgements")) or has(s("funding"))){footnote(numbering:n=>[])[#s("acknowledgements") #s("funding")]}
    {
      set text(size:9pt,lang:"en")
      set par(first-line-indent:0pt,justify:true,leading:2pt,spacing:6pt)
      pad(x:8mm,block(width:100%)[
        #if has(s("abstract")){[*Abstract.* #s("abstract")];parbreak()}
        #if has(g("msc")){[*Mathematics Subject Classification.* #g("msc")];parbreak()}
        #if meta.keywords_list.len()>0{[*Keywords.* #meta.keywords_list.join(", ")];parbreak()}
      ])
    }
    counter(footnote).update(0)
    v(16pt,weak:true)
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:4pt,hanging-indent:14pt)}else{s("bib_manual")}
  }
  let supp()={
    heading(numbering:none)[Supplementary material]
    meta.title;parbreak();venue;parbreak()
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    s("supplement")
  }
  let cover()=if named{heading(numbering:none)[Cover letter];meta.title;parbreak();venue;parbreak();s("cover-letter");contacts()}
  if mode=="cover"{cover()}
  else if mode=="supplement"{supp();refs();contacts()}
  else{
    v(25mm)
    front()
    s("body");s("figures");s("tables")
    if has(s("appendix")){heading(numbering:none)[Appendix];s("appendix")}
    field(if named{"ai-declaration"}else{"ai-declaration-blind"},[AI use declaration])
    field(if named{"data-availability"}else{"data-availability-blind"},[Data availability])
    refs();contacts()
    if mode=="complete"{
      if has(s("supplement")){pagebreak(weak:true);supp()}
      if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
    }
  }
}
