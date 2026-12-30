#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:7pt,justify:false)
  show heading.where(level:1):h=>block(width:100%,above:25.6pt,below:15.6pt,sticky:true,align(center,strong(h.body)))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:4pt,stroke:(top:.5pt,bottom:.5pt,left:none,right:none))
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  let notice(body)=block(width:100%,above:10pt,below:10pt,text(size:10pt,style:"italic",body))
  let title(note:none)=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,[#strong(meta.title)#note]))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let keys()=if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:12pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  let author-block()=if named{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for v in (a.at("email",default:""),a.at("address",default:""),a.at("phone",default:""),a.at("fax",default:""),a.at("orcid",default:"")){if has(v){block(v)}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    if has(g("correspondence_address")){block([Correspondence: #g("correspondence_address")])}
    s("contact-details");s("correspondence");s("author-note")
  }
  let paired(keys,safe)={
    let vals=if named{keys.map(s).filter(has)}else{safe.map(s).filter(has)}
    if named and vals.len()==0{vals=safe.map(s).filter(has)}
    vals.join(parbreak())
  }
  let counts()=for (k,t) in (("word_count","Word count"),("table_count","Tables"),("figure_count","Figures"),("trial_registry","Trial registration")){
    if has(g(k)){block([#t: #g(k)])}
  }
  let titlepage()={
    title()
    if named{author-block();counts()}
  }
  let front()={
    let registry=if named and has(g("trial_registry")){g("trial_registry")}else{g("trial_registry_blind")}
    let ks=("abstract-background","abstract-methods","abstract-results","abstract-conclusions")
    if available("abstract") or ks.any(available) or has(registry){
      heading(numbering:none)[Abstract]
      if available("abstract"){s("abstract")}
      for (t,k) in (("Background",ks.at(0)),("Methods",ks.at(1)),("Results",ks.at(2)),("Conclusion",ks.at(3))){
        if available(k){block([#strong(t + ":") #s(k)])}
      }
      if has(registry){block([Trial registration: #registry])}
    }
    keys()
    let qs=(("Why is this an important issue?","community-why"),("What was the purpose of this study?","community-purpose"),("What did the researchers do?","community-methods"),("What were the results and conclusions of the study?","community-results"),("What is new or controversial about these findings?","community-novelty"),("What are potential weaknesses in the study?","community-weaknesses"),("How will these findings help autistic adults now or in the future?","community-benefit"))
    if available("community-brief") or qs.any(q=>available(q.at(1))){
      heading(numbering:none)[Community Brief]
      if available("community-brief"){s("community-brief")}
      for (q,k) in qs{if available(k){block(sticky:true,strong(q));s(k);parbreak()}}
    }
  }
  let statement(t,v)={
    heading(level:2,numbering:none,t)
    if has(v){v}else{[Not applicable]}
  }
  let flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  let methods-info()={
    let a=paired(("ai-methods",),("ai-methods-blind",))
    if has(a){heading(level:2,numbering:none)[AI use in methods];a}
    let pr=paired(("preregistration",),("preregistration-blind",))
    if has(pr){heading(level:2,numbering:none)[Preregistration];pr}
  }
  let body()={
    if available("introduction"){heading(numbering:none)[Background];flow(s("introduction"))}
    let b=s("body")
    let material=if b==none{()}else if b.has("children"){b.children}else{(b,)}
    let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
    let m=material.position(x=>x.func()==heading and x.depth==1 and lower(plain(x.body)).contains("method"))
    let n=if m!=none{material.slice(m+1).position(x=>x.func()==heading and x.depth==1)}else{none}
    let end=if m!=none and n!=none{m+1+n}else{material.len()}
    flow(material.slice(0,end).join())
    if available("methods"){heading(numbering:none)[Methods];flow(s("methods"))}
    methods-info()
    flow(material.slice(end).join())
    for (t,k) in (("Results","results"),("Discussion","discussion")){if available(k){heading(numbering:none,t);flow(s(k))}}
    let concl=("conclusion","conclusions").map(s).filter(has)
    if concl.len()>0{heading(numbering:none)[Conclusion];flow(concl.join(parbreak()))}
    s("tables");s("figures");sect("Figure legends","figure-legends")
  }
  let endmatter()={
    if named{
      sect("Acknowledgments","acknowledgements")
      sect("Acknowledgments","credits")
      let contrib=("author-contributions","credit").map(s).filter(has)
      if contrib.len()>0{heading(numbering:none)[Author Contributions];contrib.join(parbreak())}
    }
    heading(numbering:none)[Statements and Declarations]
    statement("Ethical considerations",paired(("ethics",),("ethics-blind",)))
    statement("Consent to participate",paired(("consent-participate",),("consent-blind",)))
    statement("Consent for publication",paired(("consent-publication",),("consent-publication-blind",)))
    let c=paired(("conflicts","competing-interests","conflict-of-interest"),("conflicts-blind","competing-interests-blind","conflict-of-interest-blind"))
    statement("Declaration of conflicting interest",if has(c){c}else if g("conflict_status")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]})
    statement("Funding statement",paired(("funding",),("funding-blind",)))
    statement("Data availability",paired(("data-availability",),("data-availability-blind",)))
    let a=paired(("ai-declaration",),("ai-declaration-blind","anonymous-ai-declaration"))
    if has(a){heading(level:2,numbering:none)[Use of AI];a}
    if named{
      sect("Permissions","permissions")
      sect("Author biographies","author-biography")
      sect("Author information","author-discipline")
      let addresses=authors.filter(a=>has(a.at("present_address",default:"")))
      if addresses.len()>0 or available("present-address"){
        heading(level:2,numbering:none)[Present addresses]
        for a in addresses{block([#a.name: #a.present_address])}
        if available("present-address"){block(width:100%,above:8pt,[#strong[Additional address details:] #s("present-address")])}
      }
    }
    sect("Notes","notes")
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let body=s("appendix")
    let pieces=if body.has("children"){body.children}else{(body,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        show heading.where(level:1):h=>{
          block(width:100%,above:24pt,below:15.6pt,sticky:true,align(center,strong([Appendix#[ #letter]#if has(h.body) and h.body!=[Appendix]{linebreak();h.body}])))
        }
        if cuts.len()==0{heading(level:1,[Appendix])}
        flow(pieces.slice(start,stop).join())
      }
    }
  }
  let supplementary()={
    sect("Supplementary material","supplement")
    sect("Supplementary material","supplementary")
    sect("Supplementary captions","supplementary-caption")
  }
  if mode=="title"{titlepage()}
  else if mode=="cover"{if named{titlepage();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{title();supplementary();if ("supplement","supplementary").any(available){refs()}}
  else{
    titlepage();front();body();endmatter();refs();appendix()
    let url=if named and has(g("supplementary_url")){g("supplementary_url")}else{g("supplementary_url_blind")}
    if has(url){block([Supplementary materials: #link(url)])}
    if mode=="complete"{
      if ("supplement","supplementary","supplementary-caption").any(available){pagebreak(weak:true);supplementary()}
      if named{sect("Cover letter","cover-letter")}
    }else{
      if ("supplement","supplementary","supplementary-caption").any(available){notice([Supplementary material is submitted separately.])}
      if named and available("cover-letter"){notice([The cover letter is submitted separately.])}
    }
  }
}
