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
  let small=g("body_size",d:"11")=="10"
  let body-size=if small{10pt}else{11pt}
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:15mm,y:18mm),numbering:"1",number-align:right+top)
  set text(font:latin-serif,size:body-size,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:body-size,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  set math.equation(numbering:"(1)")
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt)
  show table.cell:set par(first-line-indent:0pt,justify:false)
  let title()=block(width:100%,below:12pt,sticky:true,text(size:19pt,weight:"bold",meta.title))
  let identities()=if named{
    let marked=authors.filter(a=>a.at("corresponding",default:false))
    let fallback=authors.find(a=>has(a.at("email",default:"")))
    let contacts=if marked.len()==0 and fallback!=none{(fallback,)}else{marked}
    for a in authors{
      [#strong(a.name)#if a in contacts{super("*")}];parbreak()
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let other=("department","location","address","country").map(k=>a.at(k,default:"")).filter(has).dedup()
      for u in (units+other).dedup(){u;parbreak()}
      if has(a.at("email",default:"")){[e-mail: #link("mailto:"+a.email,a.email)];parbreak()}
      if has(a.at("orcid",default:"")){[ORCID: #a.orcid];parbreak()}
      v(4pt,weak:true)
    }
  }
  let abs()={
    if has(s("abstract")){block(width:100%,above:6pt,below:6pt)[*Abstract.* #s("abstract")]}
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
    if has(g("msc")){[*Mathematics Subject Classification:* #g("msc")];parbreak()}
  }
  let field(k,t,required:false)=if has(safe(k)) or named and required{
    heading(numbering:none,t)
    if has(safe(k)){safe(k)}
  }
  let declarations()={
    let items=(("author-contributions",[Author contributions],true),("author-approval",[Author approval],true),("funding",[Funding],true),("competing-interests",[Competing interests],true),("data-availability",[Data availability],true),("code-availability",[Code availability],false),("ethics",[Ethics approval],false),("consent",[Consent],false),("ai-disclosure",[AI disclosure],false),("related-work",[Related work and preprints],false),("permissions",[Permissions],false))
    if named or items.any(x=>has(safe(x.first()))){
      heading(numbering:none)[Declarations]
      for (k,t,required) in items{field(k,t,required:required)}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:3pt,entry-spacing:4pt,hanging-indent:14pt)}else{s("bib_manual")}
  }
  let supp()={
    heading(numbering:none)[Supplementary material]
    title();identities()
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(math.equation).update(0)
    s("supplement")
  }
  let cover()=if named{heading(numbering:none)[Cover letter];title();identities();s("cover-letter")}
  if mode=="title"{title();identities()}
  else if mode=="declarations"{title();identities();declarations()}
  else if mode=="cover"{cover()}
  else if mode=="supplement"{supp();refs()}
  else{
    title();identities();abs()
    s("body");s("figures");s("tables")
    if has(s("appendix")){let a=s("appendix");if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1){heading(numbering:none)[Appendix]};a}
    if named and has(s("acknowledgements")){heading(numbering:none)[Acknowledgements];s("acknowledgements")}
    declarations()
    refs()
    if mode=="complete"{
      if has(s("supplement")){pagebreak(weak:true);supp()}
      if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
    }
  }
}
