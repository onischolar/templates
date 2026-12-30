#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","cover","manuscript")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:5.5pt,spacing:5.5pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"regular")
  show heading.where(level:1):h=>block(width:100%,above:5.5pt,below:5.5pt,sticky:true,align(left,upper(h.body)))
  show heading.where(level:2):h=>block(width:100%,above:5.5pt,below:5.5pt,sticky:true,align(left,h.body))
  show heading.where(level:3):set text(style:"normal",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  let notice(body)=block(width:100%,above:10pt,below:10pt,text(size:10pt,style:"italic",body))
  let title()=if has(meta.title){block(width:100%,below:8pt,sticky:true,meta.title)}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let keys()=if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:12pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  let author-block()=if named{
    for a in authors{
      block(a.name)
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      if not a.at("corresponding",default:false){for (label,v) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:""))){if has(v){block([#label: #v])}}}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
    }
  }
  let declarations()=if named{
    sect("Author note","author-note")
    sect("Present address details","present-address")
    sect("Author contributions","author-contributions")
    sect("Author biography","author-biography")
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")){
      heading(level:2,numbering:none,label)
      if available(k){s(k)}else if k=="conflicts" and g("conflict_status")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}else{[Not applicable]}
      parbreak()
    }
    sect("Permissions","permissions")
    if available("ai-declaration"){sect("AI use disclosure","ai-declaration")}else{sect("AI use disclosure","ai-declaration-blind")}
  }
  let titlepage()={
    title()
    author-block()
    for (k,lab) in (("word_count","Word count"),("table_count","Tables"),("figure_count","Figures")) {if has(g(k)){block([#lab: #g(k)])}}
    if named{
      if authors.any(a=>a.at("corresponding",default:false)){block(width:100%,above:12pt,[Corresponding author])}
      for a in authors.filter(x=>x.at("corresponding",default:false)){
        block([#a.name #for (lab,v) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:""))){if has(v){[; #lab: #v]}}])
      }
      if has(g("correspondence_fax")){block([Fax: #g("correspondence_fax")])}
      if available("contact-details"){s("contact-details")}
      if mode!="complete"{for (lab,k) in (("Acknowledgments","acknowledgements"),("Credits","credits")){if available(k){block([#lab: #s(k)])}}}
    }
    declarations()

  }
  let abs-keys=("abstract",)
  let abs()={
    let registry=if named and has(g("trial_registration")){g("trial_registration")}else{g("trial_registration_blind")}
    if available("abstract") or has(registry){
      heading(numbering:none)[Abstract]
      set par(first-line-indent:0pt)
      s("abstract")
      if has(registry){block([Trial registration: #registry])}
    }
    keys()
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    set text(size:10pt)
    if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:5pt,entry-spacing:5pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let flow(x)=if has(x){x}
  let endnote-counter=counter("submission-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<submission-endnote>).any(m=>m.value.origin==e.note.location()) and not query(<cin-hidden-note>).any(m=>m.value==e.note.location()){e}}
  let endnotes()=context{
    let entries=query(<submission-endnote>).map(e=>e.value)
    if entries.len()>0 or available("notes") or (named and mode=="complete" and (available("acknowledgements") or available("credits"))){
      heading(numbering:none)[Notes]
      set text(size:10pt)
      set par(leading:5pt,spacing:5pt)
      if named and mode=="complete"{s("acknowledgements");s("credits");parbreak()}
      for e in entries {block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#str(e.index). #e.body])}
      if available("notes"){s("notes")}
    }
  }
  let remove-text-notes(x)=if has(x){if x.has("children"){x.children.filter(z=>z.func()!=footnote).join()}else if x.func()!=footnote{x}}
  let appendix(export:false)=if available("appendix"){
    let body=s("appendix")
    let pieces=if body.has("children"){body.children}else{(body,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if not export{pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        show heading.where(level:1):h=>if not export{
          block(width:100%,above:24pt,below:5.5pt,sticky:true,align(center,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{linebreak();h.body}])))
        }
        if cuts.len()==0 and not export{heading(level:1,[Appendix])}
        flow(if export{remove-text-notes(pieces.slice(start,stop).join())}else{pieces.slice(start,stop).join()})
      }
    }
  }
  let record-image(f,marker:false)=context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let body=if p==none{f.body}else{p.body}
    let caption=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
    pdf.artifact([#metadata((n:n,body:body,caption:caption,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<cin-figure>])
    if marker{
      block([Figure #n supplied separately.])
      if caption!=none{caption;parbreak()}
      if p!=none{p.translated;p.note;p.footnotes}
    }
  }
  let separate-art()={
    show selector(text).or(heading,math.equation,raw,line,quote,ref):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<cin-hidden-note>])}
    show figure.where(kind:image):record-image
    show figure.where(kind:table):none
    show table:none
    show list:none
    show enum:none
    show parbreak:none
    pdf.artifact({s("body");s("figures");s("tables");appendix(export:true)})
  }
  let art-pages()=context{
    for (i,x) in query(<cin-figure>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      if x.n!=none{block([Figure #x.n])}
      align(center,x.body)
      x.caption;x.translated;x.note;x.footnotes
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="cover"{if named{titlepage();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");if available("supplement"){refs()}}
  else if mode=="figures"{separate-art();art-pages()}
  else{
    if named{titlepage();if available("body") or abs-keys.any(available) or meta.keywords_list.len()>0{pagebreak(weak:true)}}
    title();abs()
    {
      show footnote:it=>context{
        endnote-counter.step()
        context{let i=endnote-counter.get().first();[#metadata((index:i,body:it.body,origin:it.location()))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]}
      }
      if mode=="manuscript"{
        show figure.where(kind:image):f=>record-image(f,marker:true)
        flow(s("body"));s("tables");s("figures");if available("appendix"){appendix()}
      }else{flow(s("body"));s("tables");s("figures");if available("appendix"){appendix()}}
    }
    if not named{
      for (lab,k) in (("AI use disclosure","ai-declaration-blind"),("Ethical considerations","ethics-blind"),("Consent to participate","consent-blind"),("Consent for publication","consent-publication-blind"),("Declaration of conflicting interest","conflicts-blind"),("Funding statement","funding-blind"),("Data availability","data-availability-blind")){sect(lab,k)}
    }
    endnotes()
    if available("figure-legends"){sect("Figure legends","figure-legends")}
    refs()
    if mode=="complete"{
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named and available("cover-letter"){pagebreak(weak:true);sect("Cover letter","cover-letter")}
    }else{
      if available("supplement"){notice([Supplementary material is supplied as a separate supporting file.])}
    }
  }
}
