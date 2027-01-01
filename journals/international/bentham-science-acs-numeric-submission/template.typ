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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:6pt)
  set heading(numbering:(..ns)=>if ns.pos().len()==1{numbering("1.",ns.pos().first())}else{numbering("1.1",..ns.pos())})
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
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"(1)")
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
          let mark=numbering("a",counter("stress-table-note").get().first())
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
    block(text(weight:"bold",g("article_type",d:"Research Article")))
    title();people()
    if has(g("short_title")){block([*Running title:* #g("short_title")])}
    if named{
      if has(g("contact_phone")){block([Telephone: #g("contact_phone")])}
      if has(g("contact_fax")){block([Fax: #g("contact_fax")])}
      if has(s("contact-details")){s("contact-details")}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:4pt,entry-spacing:6pt,hanging-indent:1.5em)}else{s("bib_manual")}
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
    for (k,label) in (("abstract-background",[Background:]),("abstract-objective",[Objective:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-discussion",[Discussion:]),("abstract-conclusion",[Conclusion:])) {
      if has(s(k)){block(width:100%,above:3pt,[#strong(label) #s(k)])}
    }
    if has(g("review_registration")){block(width:100%,above:3pt,[*Registration:* #g("review_registration")])}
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
  let ga()={
    set figure(numbering:none)
    show figure.where(kind:image):set figure(numbering:none)
    block(width:100%,below:3pt,align(center,strong([Graphical Abstract])))
    s("graphical-abstract");s("graphical-abstract-text")
  }
  let research-body()={
    let body=s("body")
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    if not has(s(key)){body;return}
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let i=nodes.position(x=>x.func()==heading and {let title=lower(number-text(x.body));title.contains("method") or title.contains("experimental procedure") or title.contains("research design")})
    if i==none{body;part(key,[AI disclosure])}
    else{
      let depth=nodes.at(i).at("depth",default:1)
      let boundary=range(i+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:1)<=depth)
      let end=if boundary==none{nodes.len()}else{boundary}
      nodes.slice(0,end).join()
      block(width:100%,sticky:true,strong([AI disclosure]))
      s(key);parbreak()
      nodes.slice(end).join()
    }
  }
  let art-source()={abstract-content();research-body();s("tables");s("figures");s("chemical-structures");appendix()}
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
    part("abbreviations",[List of Abbreviations])
    safe("ethics-approval",[Ethics Approval and Consent to Participate])
    safe("human-and-animal-rights",[Human and Animal Rights])
    if has(s(if named{"consent"}else{"consent-blind"})){safe("consent",[Consent for Publication])}
    else if g("consent_not_applicable",d:false){heading(numbering:none)[Consent for Publication];[Not applicable.]}
    let dk=if named{"data-availability"}else{"data-availability-blind"}
    heading(numbering:none)[Availability of Data and Materials]
    if has(s(dk)){s(dk)}
    if named{
      if has(s("funding")){part("funding",[Funding])}
      else if g("no_funding",d:false){heading(numbering:none)[Funding];[No funding was received.]}
      part("author-contributions",[Authors' Contributions])
    }else{safe("funding",[Funding]);safe("author-contributions",[Authors' Contributions])}
    let ck=if named{"competing-interests"}else{"competing-interests-blind"}
    heading(numbering:none)[Conflict of Interest]
    if has(s(ck)){s(ck)}else if g("no_conflict",d:false){[The authors declare no conflicts of interest.]}
    part("acknowledgements",[Acknowledgements],allow:named)
  }
  if mode=="title-page"{front();return}
  if mode=="cover-letter"{title();if named{people();part("cover-letter",[Cover letter]);part("reviewer-suggestions",[Suggested reviewers])};return}
  if mode=="figures"{figures();return}
  if mode=="supplement"{title();supplement();refs();return}
  if mode=="graphical-abstract"{set page(width:17cm,height:5cm,margin:3mm,numbering:none);ga();return}
  front()
  if not (has(g("review_registration")) or ("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-discussion","abstract-conclusion","body","bibliography","bib_manual","tables","figures","appendix","supplementary-information","supporting-information","supplementary","graphical-abstract","graphical-abstract-text","competing-interests","competing-interests-blind").any(k=>has(s(k)))){return}
  if has(g("review_registration")) or ("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-discussion","abstract-conclusion").any(k=>has(s(k))) or meta.keywords_list.len()>0{
    pagebreak(weak:true)
    heading(numbering:none)[Abstract]
    abstract-content()
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  pagebreak(weak:true)
  counter(heading).update(0)
  research-body();s("tables");s("figures");s("chemical-structures")
  part("figure-legends",[Figure legends])
  declarations();refs();appendix()
  part("supplementary-note",[Supplementary Material])
  let si=("supplementary-information","supporting-information","supplementary").any(k=>has(s(k)))
  let ga-filled=has(s("graphical-abstract")) or has(s("graphical-abstract-text"))
  if mode=="complete"{
    if si{pagebreak(weak:true);supplement()}
    if ga-filled{pagebreak(weak:true);ga()}
    if named and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){pagebreak(weak:true);part("cover-letter",[Cover letter]);part("reviewer-suggestions",[Suggested reviewers])}
  }else{
    if si{block(width:100%,above:8pt)[Supplementary material is supplied separately.]}
    if ga-filled{block(width:100%,above:8pt)[The graphical abstract is supplied separately.]}
    if named and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){block(width:100%,above:8pt)[The cover letter and reviewer suggestions are supplied separately.]}
  }
}
