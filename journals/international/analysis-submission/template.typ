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
  set page(paper:"a4",margin:1in,numbering:if mode=="accepted"{none}else{"1"},number-align:bottom+center)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:meta.lang_code,region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:14.3pt,spacing:14.3pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set text(size:11pt,top-edge:1em,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,text(size:11pt,weight:"bold",meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let notice(x)=block(width:100%,above:6pt,below:6pt,text(style:"italic",x))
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
  let accepted-contact()=if named{
    for a in authors{
      let aff=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
      let info=(a.at("department",default:""),)+aff+(a.at("country",default:""),a.at("email",default:""))
      if info.any(has){block([#a.name: #info.filter(has).join(", ")])}
    }
    sect("Contact details","contact-details")
  }
  let abstract()={
    let keys=("abstract","abstract-objective","abstract-objectives","abstract-background","abstract-method","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions")
    if keys.any(available){heading(numbering:none)[ABSTRACT];set par(first-line-indent:0pt);keys.filter(available).map(s).join([ ]);parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:11pt,leading:14.3pt,entry-spacing:14.3pt,hanging-indent:.5in)}else{s("bib_manual")}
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
        if cuts.len()==0{heading(numbering:none)[Appendix #letter]}
        bits.slice(start,stop).join()
      }
    }
  }


  show footnote.entry:set text(size:11pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
  let image-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let kids=c.at("children",default:())
    if c.has("body"){kids.push(c.body)}
    kids.map(image-alt).flatten()
  }
  show footnote.entry:e=>context{if not query(<analysis-table-note>).any(x=>x.value.loc==e.note.location()){e}}
  let table-body(body,after:none)=context{
    let start=here()
    counter("analysis-table-note").update(0)
    {
      show footnote:f=>{
        counter("analysis-table-note").step()
        context{let mark=numbering("a",counter("analysis-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<analysis-table-note>]}
      }
      body
    }
    if after!=none{after}
    context for m in query(selector(<analysis-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
    if p.kind==image{
      let alts=image-alt(p.body).filter(has).filter(a=>a!=number-text(p.title))
      block(width:100%,above:3pt,[Alt text: #if alts.len()>0{alts.join("; ")}else{[Description not supplied.]}])
    }
  })
  let supplemental()=if available("supplement"){
    heading(numbering:none)[Supplementary material]
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    s("supplement")
    if available("supplementary-caption"){sect("Supplementary captions","supplementary-caption")}
  }else{sect("Supplementary captions","supplementary-caption")}
  let trailing-art(c)={
    if c.func() in (figure,table,image,math.equation){return true}
    if c.has("child"){return c.child.fields().len()==0 or trailing-art(c.child)}
    if c.has("body"){return trailing-art(c.body)}
    c.at("children",default:()).any(trailing-art)
  }
  let body()={
    let c=s("body")
    if named and mode=="accepted" and available("acknowledgements") and has(c){
      let bits=c.at("children",default:(c,))
      let n=bits.len()
      while n>0 and (bits.at(n - 1).func() in (parbreak,[ ].func()) or trailing-art(bits.at(n - 1))){n -= 1}
      if n==0{c;block([Acknowledgments#footnote(s("acknowledgements"))])}else{bits.slice(0,n).join();footnote(s("acknowledgements"));bits.slice(n).join()}
    }else{c}
  }
  let private-info()=if named{
    for (t,k) in (("Acknowledgments","acknowledgements"),("Disclosure statement","conflicts"),("Funding","funding"),("Ethics","ethics"),("Data availability","data-availability"),("Author contributions","author-contributions"),("Permissions","permissions")){if k!="acknowledgements" or mode!="accepted" or not available("body"){sect(t,k)}}
  }
  if mode=="title"{title();if named{ident();private-info();sect("AI use disclosure","ai-declaration")}}else if mode=="cover"{if named{title();ident();sect("Editorial correspondence","cover-letter")}}
  else{
    title()
    if named{if mode=="accepted"{block(width:100%,align(center,authors.map(a=>a.name).join(", ")))}else{ident()}}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    abstract()
    sect("AI use disclosure",if named{"ai-declaration"}else{"ai-declaration-blind"})
    counter(heading).update(0)
    body();s("tables");s("figures");sect("Additional figure captions","figure-legends")
    if named{private-info()}else{
      for (t,k) in (("Disclosure statement","conflicts-blind"),("Funding","funding-blind"),("Ethics","ethics-blind"),("Data availability","data-availability-blind")){sect(t,k)}
    }
    sect("Notes","notes")
    appendix()
    supplemental()
    if mode=="complete" and named{sect("Editorial correspondence","cover-letter")}
    if mode=="manuscript" and named and available("cover-letter"){notice([Editorial correspondence is supplied separately.])}
    refs()
    if mode=="accepted"{accepted-contact()}
  }
}
