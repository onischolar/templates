#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let mode=g("document_part",d:"main")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:0pt,justify:false,leading:8.7pt,spacing:11.7pt)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:15pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:3):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):h=>block(width:100%,above:7pt,below:4pt,sticky:true,text(weight:"regular",style:"italic",h.body))
  set table(align:left+top,inset:(x:4pt,y:3pt),stroke:.5pt)
  show table:set par.line(numbering:none)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set figure(gap:6pt)
  show figure:set par.line(numbering:none)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  set figure.caption(separator:[ ])
  show figure.caption:c=>context{let mark=if c.numbering==none{[]}else{strong[#c.supplement #c.counter.display(c.numbering).]};align(left,[#mark#if mark!=[]{[ ]}#c.body#if c.kind==table and not (".","?","!").any(e=>number-text(c.body).ends-with(e)){[.]}])}
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%)
  set math.equation(numbering:"(1)")
  let part(k,title,allow:true)=if allow and has(s(k)){
    heading(numbering:none,title)
    s(k);parbreak()
  }
  let safe(k,title)=part(if named{k}else{k+"-blind"},title)
  let title()=if has(meta.title){block(width:100%,below:15pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  let people()=if named{
    if authors.len()>0{
      block(width:100%,below:8pt,align(center,authors.map(a=>[
        #a.name#let ids=units(a).map(u=>str(orgs.position(v=>v==u)+1))
        #if ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}#if a.at("equal_contribution",default:false){super("†")}
      ]).join(", ")))
      for (i,u) in orgs.enumerate(){block(width:100%,below:3pt,align(center,[#super(str(i+1)) #u]))}
      for a in authors{
        if a.at("corresponding",default:false){block([*Correspondence:* #a.name#if has(a.at("email",default:"")){[, #a.email]}])}
        else if has(a.at("email",default:"")){block([#a.name: #a.email])}
        for (k,label) in (("orcid","ORCID"),("present_address","Present address"),("note","Author note")){
          if has(a.at(k,default:"")){block([#a.name — #label: #a.at(k)])}
        }
      }
      if authors.filter(a=>a.at("equal_contribution",default:false)).len()>1{block([† These authors contributed equally to this work.])}
    }
    if has(s("author-note")){s("author-note");parbreak()}
  }

  show figure.where(kind:table):f=>context{
    let start=here()
    counter("stress-table-note").update(0)
    {
      show footnote:n=>{
        counter("stress-table-note").step()
        context{
          let idx=counter("stress-table-note").get().first();let marks=("†","‡","§","¶");let mark=marks.at(calc.rem(idx - 1,marks.len())) * (calc.floor((idx - 1)/marks.len())+1)
          [#super(mark)#metadata((loc:n.location(),mark:mark,body:n.body))<stress-note>]
        }
      }
      f
    }
    context{
      let notes=query(selector(<stress-note>).after(start).before(here()))
      for x in notes{block(width:100%,above:4pt,[#super(x.value.mark) #x.value.body])}
      if notes.len()>0{counter(footnote).update(n=>calc.max(0,n - notes.len()))}
    }
  }
  set footnote.entry(separator:none)
  show footnote.entry:n=>context if not query(<stress-note>).any(x=>x.value.loc==n.note.location()) and not query(<stress-hidden-note>).any(x=>x.value==n.note.location()){n}

  let front()={
    block(text(weight:"bold",[Original Research]))
    title();people()
    if has(g("short_title")){block([*Running title:* #g("short_title")])}
    if named{
      if has(g("contact_phone")){block([Telephone: #g("contact_phone")])}
      if has(s("contact-details")){s("contact-details")}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:6pt,hanging-indent:1.5em)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
    s("appendix")
  }
  let abstract-content()={
    if has(s("abstract")){
      set heading(numbering:none)
      show heading:h=>[#strong(h.body): ]
      oni-run-in-headings(s("abstract"),levels:(1,2,3,4,5))
    }
    for (k,label) in (("abstract-background",[Background:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusion",[Conclusion:])) {
      if has(s(k)){block(width:100%,above:3pt,[#strong(label) #s(k)])}
    }
    safe("trial-registration",[Trial registration])
  }
  let supplement()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set figure(numbering:"S1")
    show figure.where(kind:image):set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    part("supplementary-information",[Supplementary Information])
    part("supporting-information",[Supporting Information])
    part("supplementary",[Supplementary material])
  }
  let research-body()={
    let body=s("body")
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    let wk=if named{"ai-writing"}else{"ai-writing-blind"}
    if not has(s(key)) and not has(s(wk)){body;return}
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let i=nodes.position(x=>x.func()==heading and {let title=lower(number-text(x.body));title.contains("method") or title.contains("experimental procedure") or title.contains("research design")})
    if i==none{body;part(key,[AI disclosure]);part(wk,[Disclosure of AI use in writing])}
    else{
      let depth=nodes.at(i).at("depth",default:1)
      let boundary=range(i+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:1)<=depth)
      let end=if boundary==none{nodes.len()}else{boundary}
      nodes.slice(0,end).join()
      if has(s(key)){heading(level:depth+1,numbering:none)[AI disclosure];s(key);parbreak()}
      if has(s(wk)){heading(level:depth+1,numbering:none)[Disclosure of AI use in writing];s(wk);parbreak()}
      nodes.slice(end).join()
    }
  }
  let art-source()={abstract-content();research-body();s("tables");s("figures")}
  let figures()=context{
    {
      set heading(outlined:false)
      show heading:set heading(outlined:false)
      show figure.where(kind:table):none
      show table:none
      show figure.where(kind:image):f=>context{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<stress-figure>])
      }
      show selector(text).or(heading,raw,quote,ref,math.equation,list,enum,parbreak,pagebreak):none
      show footnote:n=>context{pdf.artifact([#metadata(n.location())<stress-hidden-note>])}
      pdf.artifact(art-source())
    }
    for (i,r) in query(<stress-figure>).map(x=>x.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      align(center,r.body)
      if r.title!=none{block(width:100%,above:5pt,[*Fig. #r.n.* #r.title])}
      if has(r.note){r.note}
      if has(r.translated){r.translated}
      if has(r.footnotes){r.footnotes}
    }
  }

  let declarations()={
    if named{part("acknowledgements",[Acknowledgments]);part("author-contributions",[Author Contributions])}
    else{part("author-contributions-blind",[Author Contributions])}
    for (k,label) in (("funding",[Funding]),("data-availability",[Data Availability Statement]),("competing-interests",[Conflicts of Interest]),("permissions",[Permission to reproduce material]),("ethics-approval",[Ethics Statement]),("consent",[Patient Consent]),("preregistration-study",[Preregistration of studies]),("analysis-plan",[Preregistration of analysis plans]),("reporting-guidelines",[Reporting guidelines])){
      let key=if named{k}else{k+"-blind"}
      if has(s(key)){part(key,label)}
      else if named and k=="funding" and g("no_funding",d:false){heading(numbering:none,label);[No specific funding was received.]}
      else if named and k=="competing-interests" and g("no_conflict",d:false){heading(numbering:none,label);[The authors declare no conflicts of interest.]}
    }
  }
  if mode=="title-page"{front();declarations();return}
  if mode=="cover-letter"{title();if named{people();part("cover-letter",[Cover letter])};return}
  if mode=="figures"{figures();return}
  if mode=="supplement"{title();appendix();supplement();refs();return}
  front();declarations()
  if ("abstract","abstract-background","abstract-methods","abstract-results","abstract-conclusion","trial-registration","trial-registration-blind").any(k=>has(s(k))) or meta.keywords_list.len()>0{
    pagebreak(weak:true)
    heading(numbering:none)[Abstract]
    abstract-content()
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  research-body();s("tables");s("figures");part("figure-legends",[Figure legends])
  refs()
  part("supplementary-note",[Supplementary Material])
  let si=("appendix","supplementary-information","supporting-information","supplementary").any(k=>has(s(k)))
  if mode=="complete"{
    if si{pagebreak(weak:true);appendix();supplement()}
    if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
  }else{
    if si{block(width:100%,above:8pt)[Appendices and supplementary material are supplied separately.]}
    if named and has(s("cover-letter")){block(width:100%,above:8pt)[The cover letter is supplied separately.]}
  }
}
