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
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:7pt,justify:false)
  show heading.where(level:1):h=>block(width:100%,above:25.6pt,below:15.6pt,sticky:true,align(left,upper(h.body)))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set figure(gap:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:(x:4pt,y:7.8pt),stroke:(top:.5pt,bottom:.5pt,left:none,right:none))
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  let notice(body)=block(width:100%,above:10pt,below:10pt,text(size:10pt,style:"italic",body))
  let title(note:none)=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,[#strong(meta.title)#note]))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let keys()=if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:12pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  let author-block()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
      for v in (a.at("email",default:""),a.at("address",default:""),a.at("orcid",default:"")){if has(v){block(v)}}
      if a.at("corresponding",default:false){block([Corresponding author])}
      if has(a.at("phone",default:"")){block([Telephone: #a.phone])}
      if has(a.at("fax",default:"")){block([Fax: #a.fax])}
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
    }
    if has(g("correspondence_fax")){block([Correspondence fax: #g("correspondence_fax")])}
    if has(g("correspondence_address")){block([Correspondence address: #g("correspondence_address")])}
    if has(g("correspondence_phone")){block([Correspondence phone: #g("correspondence_phone")])}
    sect("Present address details","present-address")
  }
  let private()=if named{
    sect("Acknowledgements","acknowledgements")
    for (t,k) in (("Author disciplines","author-discipline"),("Author biographies","author-biography"),("Author note","author-note"),("Contact details","contact-details"),("Correspondence","correspondence"),("Author contributions","author-contributions"),("Ethics approval","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Permissions","permissions"),("Credits","credits")){sect(t,k)}
    if available("ai-declaration"){sect("AI disclosure","ai-declaration")}else{sect("AI disclosure","anonymous-ai-declaration")}
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let data()={
    if not available("data-availability") and not available("data-availability-blind"){return}
    heading(numbering:none)[Data availability statement]
    if named and available("data-availability"){s("data-availability")}
    else if available("data-availability-blind"){s("data-availability-blind")}

  }
  let statements()={
    heading(numbering:none)[Funding]
    if named and available("funding"){s("funding")}else if available("funding-blind"){s("funding-blind")}else if g("funding_status")=="none"{[This research received no specific grant from any funding agency in the public, commercial, or not-for-profit sectors.]}else{[Funding statement not provided.]}
    heading(numbering:none)[Declaration of Conflicting Interests]
    if named and available("conflicts"){s("conflicts")}else if available("conflicts-blind"){s("conflicts-blind")}else if g("conflict_status")=="none"{[The authors declare that there is no conflict of interest.]}else{[Declaration of conflicting interests not provided.]}
  }
  let titlepage()={title();if has(g("short_title")){block([Running title: #g("short_title")])};if has(g("submission_date")){block([Submission date: #g("submission_date")])};author-block();private();if named{data();statements()}}
  let abs-keys=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-case","abstract-results","abstract-discussion","abstract-conclusions")
  let abs()={
    if abs-keys.any(available){
      heading(numbering:none)[Abstract]
      set par(first-line-indent:0pt)
      if available("abstract"){s("abstract");parbreak()}
      for (label,k) in (("Background and aims","abstract-background"),("Aims","abstract-objective"),("Methods","abstract-methods"),("Case presentation","abstract-case"),("Results","abstract-results"),("Discussion","abstract-discussion"),("Conclusions","abstract-conclusions")){if available(k){block([#strong[#label:] #s(k)])}}
    }
    keys()
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let flow(x)=if has(x){x}
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote.entry: _=>none
  show footnote:f=>[ (#f.body)]
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  let ethics-text()=if named{
    (s("ethics"),s("consent-participate")).filter(has).join(parbreak())
  }else{(s("ethics-blind"),s("consent-blind")).filter(has).join(parbreak())}
  let main-body()={
    s("introduction")
    let b=s("body")
    let et=ethics-text()
    if not has(et){flow(b)}
    else{
      let parts=if b==none{()}else if b.has("children"){b.children}else{(b,)}
      let e=parts.position(x=>x.func()==heading and lower(plain(x.body))=="ethics")
      let m=parts.position(x=>x.func()==heading and lower(plain(x.body)).contains("method"))
      let r=if m!=none{parts.slice(m+1).position(x=>x.func()==heading and x.depth==1)}else{none}
      let end=if m!=none and r!=none{m+1+r}else{parts.len()}
      if e!=none{
        parts.slice(0,e+1).join();et;parbreak();parts.slice(e+1).join()
      }else{
        parts.slice(0,end).join();heading(level:2,numbering:none)[Ethics];et;parbreak();parts.slice(end).join()
      }
    }
    let c=("conclusion","conclusions").map(s).filter(has)
    if c.len()>0{heading(numbering:none)[Conclusions];c.join(parbreak())}
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body, source-only:false, tables:true, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[Table #n about here.]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Fig. #n about here.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here — table appears after the references.\]]))}
      ])
      if source-only{
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind,break-first:true)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if break-first or i>0{pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if kind==table and r.n!=none{
        block(width:100%,above:0pt,below:8pt,sticky:true,strong([#r.supplement #r.n. #r.title]))
      }
      if kind==table{
        let note-counter=counter("jba-table-note")
        note-counter.update(0)
        {
          show footnote:f=>context{
            note-counter.step()
            context{let n=note-counter.get().first();[#metadata((table:i,index:n,body:f.body))<jba-table-note>#super(numbering("a",n))]}
          }
          r.body
        }
        context{for n in query(<jba-table-note>).map(x=>x.value).filter(n=>n.table==i){block(width:100%,[#super(numbering("a",n.index)) #n.body])}}
      }else{r.body}
      if kind==image and r.n!=none{block(width:100%,above:8pt,align(center,[#r.supplement #r.n. #r.title]))}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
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
  else if mode=="cover"{if named{title();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");sect("Supplementary material","supplementary");sect("Supplementary captions","supplementary-caption");if ("supplement","supplementary").any(available){refs()}}
  else{
    if named{titlepage();pagebreak(weak:true)}
    title();abs()
    if available("body"){pagebreak(weak:true)}
    capture({main-body();s("tables");s("figures")})
    if available("notes"){heading(numbering:none)[Notes];s("notes")}
    if not named{
      sect("AI disclosure","anonymous-ai-declaration")
      sect("AI disclosure","ai-declaration-blind")
      sect("Data availability","data-availability-blind")
      sect("Funding","funding-blind")
      sect("Conflicts of interest","conflicts-blind")
      sect("Competing interests","competing-interests-blind")
    }
    refs()
    deferred(image);sect("Additional figure legends","figure-legends");deferred(table)
    appendix()
    if mode=="complete"{
      if ("supplement","supplementary","supplementary-caption").any(available){pagebreak(weak:true);sect("Supplementary material","supplement");sect("Supplementary material","supplementary");sect("Supplementary captions","supplementary-caption")}
      if named{sect("Cover letter","cover-letter")}
    }else{
      if ("supplement","supplementary","supplementary-caption").any(available){notice([Supplementary material is submitted separately.])}
      if named and available("cover-letter"){notice([The cover letter is submitted separately.])}
    }
  }
}
