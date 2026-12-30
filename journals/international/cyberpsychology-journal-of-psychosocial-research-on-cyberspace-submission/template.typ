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
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:top+right)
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
    set par(first-line-indent:0pt,leading:1.8pt,spacing:7.8pt)
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for v in (a.at("email",default:""),a.at("address",default:""),a.at("orcid",default:"")){if has(v){block(v)}}
      if a.at("corresponding",default:false){block([Corresponding author])}
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
    }
    if has(g("correspondence_address")){block([Correspondence: #g("correspondence_address")])}
    s("contact-details");s("correspondence");s("present-address");s("author-note")
  }
  let form-section(n,t,value)={
    set par(first-line-indent:0pt,leading:1.8pt,spacing:7.8pt)
    block(width:100%,above:6pt,below:6pt,sticky:true,strong([#n. #t]))
    if has(value){value;parbreak()}
  }
  let paired(keys,safe)={
    let values=if named{keys.map(s).filter(has)}else{safe.map(s).filter(has)}
    if named and values.len()==0{values=safe.map(s).filter(has)}
    values.join(parbreak())
  }
  let coi()={
    let v=paired(("conflicts","conflict-of-interest","competing-interests"),("conflicts-blind","conflict-of-interest-blind","competing-interests-blind"))
    if has(v){v}else if g("conflict_status")=="none"{[The authors do not have any conflicts of interest to report.]}
  }
  let ai()={
    let v=paired(("ai-declaration",),("ai-declaration-blind","anonymous-ai-declaration"))
    if has(v){v}else if g("ai_status")=="none"{[The authors declare they have not used any AI services to generate or edit any part of the manuscript or data.]}
  }
  let ethics()={
    let v=paired(("ethics",),("ethics-blind",))
    if has(v){v}else if g("ethics_status")=="no-human-data"{[The study did not involve collection or analysis of new human participant data.]}
  }
  let data()=paired(("data-availability",),("data-availability-blind",))
  let titlepage()={
    set page(numbering:none)
    set par(first-line-indent:0pt,leading:1.8pt,spacing:7.8pt)
    form-section(1,[Manuscript title],meta.title)
    if named{
      form-section(2,[Author information],author-block())
      form-section(3,[Authors’ contributor roles],("author-contributions","credit").map(s).filter(has).join(parbreak()))
      form-section(4,[The disclosure of interests’ statement],coi())
      form-section(5,[Use of AI Services],ai())
      form-section(6,[Data availability statement],data())
      form-section(7,[Ethics],ethics())
      form-section(8,[Short biographical note for each author],("author-biography","author-discipline").map(s).filter(has).join(parbreak()))
      form-section(9,[Acknowledgments],("funding","acknowledgements","credits","permissions","consent-publication").map(s).filter(has).join(parbreak()))
    }
  }
  let mainfront()={
    set par(first-line-indent:0pt,leading:1.8pt,spacing:7.8pt)
    form-section(1,[Manuscript title],meta.title)
    form-section(2,[The disclosure of interests’ statements],coi())
    form-section(3,[Use of AI Services],ai())
    form-section(4,[Data availability statement],data())
    form-section(5,[Ethics],ethics())
    form-section(6,[Abstract],s("abstract"))
    form-section(7,[Keywords],meta.keywords_list.join(", "))
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  let endnote-counter=counter("submission-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<submission-endnote>).any(m=>m.value.origin==e.note.location()){e}}
  let endnotes()=context{
    let entries=query(<submission-endnote>).map(e=>e.value)
    if entries.len()>0 or available("notes"){
      pagebreak(weak:true)
      heading(numbering:none)[Notes]
      for e in entries {block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#super(str(e.index)) #e.body])}
      if available("notes"){s("notes")}
    }
  }
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  let methods-add()={
    let e=(ethics(),paired(("consent-participate",),("consent-blind",)),paired(("preregistration",),("preregistration-blind",))).filter(has)
    if e.len()>0{heading(level:2,numbering:none)[Ethical and preregistration information];e.join(parbreak())}
  }
  let body()={
    if available("introduction"){heading(numbering:none)[Introduction];flow(s("introduction"))}
    let b=s("body")
    let material=if b==none{()}else if b.has("children"){b.children}else{(b,)}
    let m=material.position(x=>x.func()==heading and x.depth==1 and lower(plain(x.body)).contains("method"))
    let n=if m!=none{material.slice(m+1).position(x=>x.func()==heading and x.depth==1)}else{none}
    let end=if m!=none and n!=none{m+1+n}else{material.len()}
    flow(material.slice(0,end).join())
    if available("methods"){heading(numbering:none)[Method];flow(s("methods"))}
    methods-add()
    flow(material.slice(end).join())
    for (t,k) in (("Results","results"),("Discussion","discussion"),("Conclusion","conclusion"),("Conclusions","conclusions")){if available(k){heading(numbering:none,t);flow(s(k))}}
    s("tables");s("figures")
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
  if mode=="title"{titlepage()}
  else if mode=="cover"{if named{title();author-block();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");sect("Supplementary material","supplementary");sect("Supplementary captions","supplementary-caption");if ("supplement","supplementary").any(available){refs()}}
  else{
    if named{titlepage();pagebreak(weak:true)}
    mainfront()
    pagebreak(weak:true)
    {
      show footnote:it=>context{
        endnote-counter.step()
        context{let i=endnote-counter.get().first();[#metadata((index:i,body:it.body,origin:it.location()))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]}
      }
      body()
    }
    sect("Additional figure legends","figure-legends")
    refs();endnotes();appendix()
    let url=if named and has(g("supplementary_url")){g("supplementary_url")}else{g("supplementary_url_blind")}
    if has(url){block([Supplementary materials: #link(url)])}
    if mode=="complete"{
      if ("supplement","supplementary","supplementary-caption").any(available){pagebreak(weak:true);sect("Supplementary material","supplement");sect("Supplementary material","supplementary");sect("Supplementary captions","supplementary-caption")}
      if named{sect("Cover letter","cover-letter")}
    }else{
      if ("supplement","supplementary","supplementary-caption").any(available){notice([Supplementary material is submitted separately.])}
      if named and available("cover-letter"){notice([The cover letter is submitted separately.])}
    }
  }
}
